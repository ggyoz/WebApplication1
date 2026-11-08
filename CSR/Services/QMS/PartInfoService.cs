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
    public interface IPartInfoService
    {
        Task<PagedResult<PartInfo>> GetPartInfosAsync(
            int page,
            int pageSize,
            string? corCd,
            string? partNo,
            string? ePartNo,
            string? searchName,
            string? useYn);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 조회 전용: SYSADM.CD0010 / SYSADM.CD0020 어느 쪽에도 쓰기 작업을 하지 않는다.
    // CD0010(품번-기술품번 매핑) : CD0020(기술품번 정보) = N:1, 연결키는 CORCD + EPARTNO.
    public class PartInfoService : IPartInfoService
    {
        private readonly IDbConnection _dbConnection;

        public PartInfoService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<PagedResult<PartInfo>> GetPartInfosAsync(
            int page,
            int pageSize,
            string? corCd,
            string? partNo,
            string? ePartNo,
            string? searchName,
            string? useYn)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.CD0010 A
                LEFT JOIN SYSADM.CD0020 B ON A.CORCD = B.CORCD AND A.EPARTNO = B.EPARTNO
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND A.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(partNo))
            {
                baseQuery.Append(" AND A.PARTNO LIKE :PartNo");
                parameters.Add("PartNo", "%" + partNo + "%");
            }
            if (!string.IsNullOrEmpty(ePartNo))
            {
                baseQuery.Append(" AND A.EPARTNO LIKE :EPartNo");
                parameters.Add("EPartNo", "%" + ePartNo + "%");
            }
            if (!string.IsNullOrEmpty(searchName))
            {
                baseQuery.Append(" AND (B.ITEMNM LIKE :SearchName OR B.VINNM LIKE :SearchName)");
                parameters.Add("SearchName", "%" + searchName + "%");
            }
            if (!string.IsNullOrEmpty(useYn))
            {
                baseQuery.Append(" AND A.USE_YN = :UseYn");
                parameters.Add("UseYn", useYn);
            }

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a2.*, ROWNUM rnum FROM (
                        SELECT
                            A.CORCD, A.PARTNO, A.EPARTNO, A.PARTNO_DIV, A.YARD_DIV, A.STRG_DIV, A.STK_SLOC,
                            A.FIFO_EXP, A.REMARK, A.USE_YN, A.FIFO_YN, A.SAL_DIV, A.VINCD, A.ITEMCD,
                            B.REV, B.BIZCD, B.VINNM, B.ITEMNM, B.MANAGE_DIV, B.PRDT_DIV, B.STOCK_DIV, B.MIPV_DIV,
                            B.BUYBACK_YN, B.INSTALL_POS, B.TYPECD, B.STANDARD, B.WEIGHT, B.UNIT, B.PART_SIZE,
                            B.NOTE AS DETAIL_NOTE, B.END_YN, B.MATERIAL, B.SURFACE, B.COLOR
                        {baseQuery}
                        ORDER BY A.CORCD, A.PARTNO
                    ) a2 WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<PartInfo>(dataSql, parameters)).ToList();

            return new PagedResult<PartInfo>(items, totalCount, page, pageSize);
        }
    }
}
