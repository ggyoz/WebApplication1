using Dapper;
using CSR.Models.QMS;
using System.Data;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;

// 폴더는 Services/QMS 이지만, 이 프로젝트의 서비스 자동등록(Program.cs)이
// 네임스페이스를 "CSR.Services"로 정확히 일치시켜 스캔하기 때문에
// 네임스페이스는 그대로 CSR.Services를 사용한다.
namespace CSR.Services
{
    public interface IDefectTypeService
    {
        // 불량유형(3뎁스: 대분류/중분류/소분류)을 트리 구조로 반환한다.
        Task<List<DefectType>> GetDefectTypeTreeAsync(string? corCd, string? searchValue);

        Task<DefectType?> GetDefectTypeByIdAsync(long defectClassId);

        Task<long> CreateDefectTypeAsync(DefectType model, string userId);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 원래는 조회 전용이었으나, SYSADM.QS1060(불량유형 마스터, CSR이 만든 테이블이 아니라 기존 QMS
    // 시스템이 쓰는 공용 마스터 테이블)에 대한 등록 기능이 추가되어 INSERT도 수행한다.
    // DEFECT_CLASS_ID는 QS1070/불량코드 등록 때와 동일하게 전용/기존 시퀀스가 확인되지 않아
    // MAX(DEFECT_CLASS_ID)+1 방식으로 채번한다 (동시 등록 시 충돌 가능성 있음).
    public class DefectTypeService : IDefectTypeService
    {
        private readonly IDbConnection _dbConnection;

        public DefectTypeService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<List<DefectType>> GetDefectTypeTreeAsync(string? corCd, string? searchValue)
        {
            var sql = new System.Text.StringBuilder(@"
                SELECT Q.*
                FROM SYSADM.QS1060 Q
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                sql.Append(" AND Q.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }

            // 검색어가 있으면 매칭된 노드 + 그 상위(대/중분류) 경로만 남기기 위해
            // 일단 전체를 가져온 뒤 C#에서 필터링한다 (계층 특성상 SQL만으로 상위경로를 함께 뽑기 까다로움).

            sql.Append(" ORDER BY Q.CORCD, Q.DEFECT_CLASS_LEVEL, Q.DEFECT_CLASS_CD");

            var allItems = (await _dbConnection.QueryAsync<DefectType>(sql.ToString(), parameters)).ToList();

            if (!string.IsNullOrEmpty(searchValue))
            {
                var matched = allItems.Where(i =>
                    (i.DEFECT_CLASS_CD != null && i.DEFECT_CLASS_CD.Contains(searchValue, System.StringComparison.OrdinalIgnoreCase)) ||
                    (i.DEFECT_CLASS_NAME != null && i.DEFECT_CLASS_NAME.Contains(searchValue, System.StringComparison.OrdinalIgnoreCase)))
                    .ToList();

                var keepIds = new HashSet<long>();
                var byId = allItems.ToDictionary(i => i.DEFECT_CLASS_ID);
                foreach (var m in matched)
                {
                    var cur = m;
                    while (true)
                    {
                        keepIds.Add(cur.DEFECT_CLASS_ID);
                        if (cur.PARENT_CLASS_ID.HasValue && byId.TryGetValue(cur.PARENT_CLASS_ID.Value, out var parent))
                        {
                            cur = parent;
                        }
                        else
                        {
                            break;
                        }
                    }
                }

                allItems = allItems.Where(i => keepIds.Contains(i.DEFECT_CLASS_ID)).ToList();
            }

            return BuildTree(allItems);
        }

        public async Task<DefectType?> GetDefectTypeByIdAsync(long defectClassId)
        {
            var sql = "SELECT * FROM SYSADM.QS1060 WHERE DEFECT_CLASS_ID = :DefectClassId";
            return await _dbConnection.QueryFirstOrDefaultAsync<DefectType>(sql, new { DefectClassId = defectClassId });
        }

        public async Task<long> CreateDefectTypeAsync(DefectType model, string userId)
        {
            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var newId = await _dbConnection.ExecuteScalarAsync<long>(
                    "SELECT NVL(MAX(DEFECT_CLASS_ID),0)+1 FROM SYSADM.QS1060", transaction: transaction);

                var insertSql = @"
                    INSERT INTO SYSADM.QS1060 (
                        DEFECT_CLASS_ID, CORCD, DEFECT_CLASS_CD, DEFECT_CLASS_NAME, DEFECT_CLASS_LEVEL,
                        PARENT_CLASS_ID, START_DATE, END_DATE, USE_FLAG, INPUT_USER_ID, INPUT_DATE
                    ) VALUES (
                        :DefectClassId, :CorCd, :DefectClassCd, :DefectClassName, :DefectClassLevel,
                        :ParentClassId, :StartDate, :EndDate, :UseFlag, :UserId, SYSDATE
                    )";

                await _dbConnection.ExecuteAsync(insertSql, new
                {
                    DefectClassId = newId,
                    CorCd = model.CORCD,
                    DefectClassCd = model.DEFECT_CLASS_CD,
                    DefectClassName = model.DEFECT_CLASS_NAME,
                    DefectClassLevel = model.DEFECT_CLASS_LEVEL,
                    ParentClassId = model.PARENT_CLASS_ID,
                    StartDate = model.START_DATE,
                    EndDate = model.END_DATE,
                    UseFlag = string.IsNullOrEmpty(model.USE_FLAG) ? "Y" : model.USE_FLAG,
                    UserId = userId
                }, transaction);

                transaction.Commit();
                return newId;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        private static List<DefectType> BuildTree(List<DefectType> allItems)
        {
            var byId = allItems.ToDictionary(i => i.DEFECT_CLASS_ID);
            var roots = new List<DefectType>();

            foreach (var item in allItems)
            {
                if (item.PARENT_CLASS_ID.HasValue && byId.TryGetValue(item.PARENT_CLASS_ID.Value, out var parent))
                {
                    parent.Children ??= new List<DefectType>();
                    parent.Children.Add(item);
                }
                else
                {
                    roots.Add(item);
                }
            }

            void SetDepth(DefectType node, int depth)
            {
                node.Depth = depth;
                if (node.Children != null)
                {
                    foreach (var child in node.Children)
                    {
                        SetDepth(child, depth + 1);
                    }
                }
            }

            foreach (var root in roots)
            {
                SetDepth(root, 1);
            }

            return roots;
        }
    }
}
