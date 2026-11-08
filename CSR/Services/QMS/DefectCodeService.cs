using Dapper;
using CSR.Models;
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
    public interface IDefectCodeService
    {
        Task<PagedResult<DefectCode>> GetDefectCodesAsync(
            int page,
            int pageSize,
            string? corCd,
            string? searchValue,
            string? defectClassPath,
            string? inspectType,
            string? useFlag);

        Task<List<DefectClassOption>> GetDefectClassOptionsAsync();

        Task<long> CreateDefectCodeAsync(DefectCode model, string userId);

        // 목록화면과 동일한 검색조건의 전체 결과 (엑셀 다운로드용, 페이징 없음)
        Task<List<DefectCode>> GetDefectCodesForExportAsync(
            string? corCd,
            string? searchValue,
            string? defectClassPath,
            string? inspectType,
            string? useFlag);

        // 각 행의 ErrorMessage, DEFECT_CLASS_ID를 채운다 (DB 저장 없음)
        Task ValidateUploadRowsAsync(List<DefectCodeUploadRow> rows);

        // 저장 직전에 다시 검증해서 정상 행만 등록하고 등록 건수를 반환한다.
        Task<int> CreateDefectCodesAsync(List<DefectCodeUploadRow> rows, string userId);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 원래는 조회 전용이었으나, SYSADM.QS1070(불량코드 마스터, CSR이 만든 테이블이 아니라 기존 QMS
    // 시스템이 쓰는 공용 마스터 테이블)에 대한 등록 기능이 추가되어 INSERT도 수행한다.
    // DEFECT_ID는 QS1070에 CSR 전용/기존 시퀀스가 확인되지 않아 MAX(DEFECT_ID)+1 방식으로 채번한다
    // (동시 등록 시 충돌 가능성이 있음 - 사용자가 이 방식으로 진행하기로 확인함).
    public class DefectCodeService : IDefectCodeService
    {
        private readonly IDbConnection _dbConnection;

        public DefectCodeService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        private static (System.Text.StringBuilder baseQuery, DynamicParameters parameters) BuildBaseQuery(
            string? corCd,
            string? searchValue,
            string? defectClassPath,
            string? inspectType,
            string? useFlag)
        {
            // SYSADM.QS1060(불량유형, 3뎁스)을 CONNECT BY로 타고 올라가
            // "대분류 > 중분류 > 소분류" 경로 문자열을 만들어 불량코드에 매칭한다.
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.QS1070 D
                LEFT JOIN (
                    SELECT DEFECT_CLASS_ID, DEFECT_CLASS_CD, SYS_CONNECT_BY_PATH(DEFECT_CLASS_NAME, ' > ') AS CLASS_PATH
                    FROM SYSADM.QS1060
                    START WITH PARENT_CLASS_ID IS NULL
                    CONNECT BY PRIOR DEFECT_CLASS_ID = PARENT_CLASS_ID
                ) T ON D.DEFECT_CLASS_ID = T.DEFECT_CLASS_ID
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND D.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(searchValue))
            {
                baseQuery.Append(" AND (D.DEFECT_CD LIKE :SearchValue OR D.DEFECT_NAME LIKE :SearchValue)");
                parameters.Add("SearchValue", "%" + searchValue + "%");
            }
            if (!string.IsNullOrEmpty(defectClassPath))
            {
                baseQuery.Append(" AND T.CLASS_PATH LIKE :DefectClassPath");
                parameters.Add("DefectClassPath", "%" + defectClassPath + "%");
            }
            if (!string.IsNullOrEmpty(inspectType))
            {
                baseQuery.Append(" AND D.INSPECT_TYPE = :InspectType");
                parameters.Add("InspectType", inspectType);
            }
            if (!string.IsNullOrEmpty(useFlag))
            {
                baseQuery.Append(" AND D.USE_FLAG = :UseFlag");
                parameters.Add("UseFlag", useFlag);
            }

            return (baseQuery, parameters);
        }

        public async Task<PagedResult<DefectCode>> GetDefectCodesAsync(
            int page,
            int pageSize,
            string? corCd,
            string? searchValue,
            string? defectClassPath,
            string? inspectType,
            string? useFlag)
        {
            var (baseQuery, parameters) = BuildBaseQuery(corCd, searchValue, defectClassPath, inspectType, useFlag);

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a.*, ROWNUM rnum FROM (
                        SELECT
                            D.*,
                            T.CLASS_PATH as DefectClassPath
                        {baseQuery}
                        ORDER BY D.CORCD, D.DEFECT_CD
                    ) a WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<DefectCode>(dataSql, parameters)).ToList();

            // SYS_CONNECT_BY_PATH는 구분자가 맨 앞에 붙어서 나온다 (" > 대분류 > 중분류 > 소분류")
            foreach (var item in items)
            {
                if (!string.IsNullOrEmpty(item.DefectClassPath) && item.DefectClassPath.StartsWith(" > "))
                {
                    item.DefectClassPath = item.DefectClassPath.Substring(3);
                }
            }

            return new PagedResult<DefectCode>(items, totalCount, page, pageSize);
        }

        public async Task<List<DefectCode>> GetDefectCodesForExportAsync(
            string? corCd,
            string? searchValue,
            string? defectClassPath,
            string? inspectType,
            string? useFlag)
        {
            var (baseQuery, parameters) = BuildBaseQuery(corCd, searchValue, defectClassPath, inspectType, useFlag);

            var dataSql = $@"
                SELECT
                    D.*,
                    T.DEFECT_CLASS_CD,
                    T.CLASS_PATH as DefectClassPath
                {baseQuery}
                ORDER BY D.CORCD, D.DEFECT_CD";

            var items = (await _dbConnection.QueryAsync<DefectCode>(dataSql, parameters)).ToList();

            foreach (var item in items)
            {
                if (!string.IsNullOrEmpty(item.DefectClassPath) && item.DefectClassPath.StartsWith(" > "))
                {
                    item.DefectClassPath = item.DefectClassPath.Substring(3);
                }
            }

            return items;
        }

        public async Task ValidateUploadRowsAsync(List<DefectCodeUploadRow> rows)
        {
            // QS1070_INSERT.sql과 같이 소분류(LEVEL=3)만 법인코드+불량유형코드로 매칭한다.
            var classIds = (await _dbConnection.QueryAsync<DefectCode>(@"
                    SELECT CORCD, DEFECT_CLASS_CD, DEFECT_CLASS_ID
                    FROM SYSADM.QS1060
                    WHERE DEFECT_CLASS_LEVEL = '3'"))
                .ToDictionary(c => (c.CORCD, c.DEFECT_CLASS_CD), c => c.DEFECT_CLASS_ID);

            // QS1070에는 (CORCD, DEFECT_CD) 유니크 제약이 없어서 중복은 여기서 걸러야 한다.
            var usedCodes = (await _dbConnection.QueryAsync<DefectCode>("SELECT CORCD, DEFECT_CD FROM SYSADM.QS1070"))
                .Select(c => (c.CORCD, c.DEFECT_CD))
                .ToHashSet();
            var codesInFile = new HashSet<(string?, string?)>();

            foreach (var row in rows)
            {
                var errors = new List<string>();

                CheckText(errors, "법인코드", row.CORCD, 5, required: true);
                CheckText(errors, "불량코드", row.DEFECT_CD, 10, required: true);
                CheckText(errors, "불량명", row.DEFECT_NAME, 100, required: true);
                CheckText(errors, "RESERVE01", row.RESERVE01, 250, required: false);

                row.DEFECT_CLASS_ID = null;
                if (string.IsNullOrEmpty(row.DEFECT_CLASS_CD))
                {
                    errors.Add("불량유형코드 없음");
                }
                else if (classIds.TryGetValue((row.CORCD, row.DEFECT_CLASS_CD), out var classId))
                {
                    row.DEFECT_CLASS_ID = classId;
                }
                else
                {
                    errors.Add("소분류 불량유형코드를 찾을 수 없음");
                }

                if (string.IsNullOrEmpty(row.INSPECT_TYPE) || !DefectCode.InspectTypeLabels.ContainsKey(row.INSPECT_TYPE))
                {
                    errors.Add("검사유형코드는 " + string.Join("/", DefectCode.InspectTypeLabels.Keys) + " 중 하나");
                }

                if (!string.IsNullOrEmpty(row.CORCD) && !string.IsNullOrEmpty(row.DEFECT_CD))
                {
                    if (usedCodes.Contains((row.CORCD, row.DEFECT_CD)))
                    {
                        errors.Add("이미 등록된 불량코드");
                    }
                    else if (!codesInFile.Add((row.CORCD, row.DEFECT_CD)))
                    {
                        errors.Add("파일 내 중복 불량코드");
                    }
                }

                row.ErrorMessage = errors.Count > 0 ? string.Join(", ", errors) : null;
            }
        }

        private static void CheckText(List<string> errors, string label, string? value, int maxBytes, bool required)
        {
            if (string.IsNullOrEmpty(value))
            {
                if (required)
                {
                    errors.Add(label + " 없음");
                }
            }
            else if (System.Text.Encoding.UTF8.GetByteCount(value) > maxBytes)
            {
                errors.Add($"{label} 길이 초과(최대 {maxBytes}byte)");
            }
        }

        public async Task<int> CreateDefectCodesAsync(List<DefectCodeUploadRow> rows, string userId)
        {
            await ValidateUploadRowsAsync(rows);
            var validRows = rows.Where(r => r.IsValid).ToList();
            if (validRows.Count == 0)
            {
                return 0;
            }

            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var nextId = await _dbConnection.ExecuteScalarAsync<long>(
                    "SELECT NVL(MAX(DEFECT_ID),0)+1 FROM SYSADM.QS1070", transaction: transaction);

                var insertSql = @"
                    INSERT INTO SYSADM.QS1070 (
                        DEFECT_ID, CORCD, DEFECT_CD, DEFECT_NAME, DEFECT_CLASS_ID, INSPECT_TYPE,
                        RESERVE01, START_DATE, USE_FLAG, INPUT_USER_ID, INPUT_DATE
                    ) VALUES (
                        :DefectId, :CorCd, :DefectCd, :DefectName, :DefectClassId, :InspectType,
                        :Reserve01, SYSDATE, 'Y', :UserId, SYSDATE
                    )";

                foreach (var row in validRows)
                {
                    await _dbConnection.ExecuteAsync(insertSql, new
                    {
                        DefectId = nextId++,
                        CorCd = row.CORCD,
                        DefectCd = row.DEFECT_CD,
                        DefectName = row.DEFECT_NAME,
                        DefectClassId = row.DEFECT_CLASS_ID,
                        InspectType = row.INSPECT_TYPE,
                        Reserve01 = row.RESERVE01,
                        UserId = userId
                    }, transaction);
                }

                transaction.Commit();
                return validRows.Count;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        public async Task<List<DefectClassOption>> GetDefectClassOptionsAsync()
        {
            var sql = @"
                SELECT DEFECT_CLASS_ID, CORCD, SYS_CONNECT_BY_PATH(DEFECT_CLASS_NAME, ' > ') AS CLASS_PATH
                FROM SYSADM.QS1060
                START WITH PARENT_CLASS_ID IS NULL
                CONNECT BY PRIOR DEFECT_CLASS_ID = PARENT_CLASS_ID
                ORDER BY CORCD, CLASS_PATH";

            var items = (await _dbConnection.QueryAsync<DefectClassOption>(sql)).ToList();
            foreach (var item in items)
            {
                if (!string.IsNullOrEmpty(item.CLASS_PATH) && item.CLASS_PATH.StartsWith(" > "))
                {
                    item.CLASS_PATH = item.CLASS_PATH.Substring(3);
                }
            }
            return items;
        }

        public async Task<long> CreateDefectCodeAsync(DefectCode model, string userId)
        {
            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var newId = await _dbConnection.ExecuteScalarAsync<long>(
                    "SELECT NVL(MAX(DEFECT_ID),0)+1 FROM SYSADM.QS1070", transaction: transaction);

                var insertSql = @"
                    INSERT INTO SYSADM.QS1070 (
                        DEFECT_ID, CORCD, DEFECT_CD, DEFECT_NAME, DEFECT_CLASS_ID, INSPECT_TYPE,
                        SECTOR_DIV, C_CLASS, START_DATE, END_DATE, USE_FLAG, INPUT_USER_ID, INPUT_DATE
                    ) VALUES (
                        :DefectId, :CorCd, :DefectCd, :DefectName, :DefectClassId, :InspectType,
                        :SectorDiv, :CClass, :StartDate, :EndDate, :UseFlag, :UserId, SYSDATE
                    )";

                await _dbConnection.ExecuteAsync(insertSql, new
                {
                    DefectId = newId,
                    CorCd = model.CORCD,
                    DefectCd = model.DEFECT_CD,
                    DefectName = model.DEFECT_NAME,
                    DefectClassId = model.DEFECT_CLASS_ID,
                    InspectType = model.INSPECT_TYPE,
                    SectorDiv = model.SECTOR_DIV,
                    CClass = model.C_CLASS,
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
    }
}
