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
    public interface IQcItemService
    {
        Task<PagedResult<QcItem>> GetQcItemsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            string? qcItemCd,
            string? qcItemName,
            string? qcProcType,
            string? qcItemType,
            string? qcBaseDiv,
            string? useFlag);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 조회 전용: SYSADM.QS1030 테이블에 어떠한 쓰기 작업도 하지 않는다.
    // 검색 조건/조인은 기존 QMS 프로시저 INQUERY_ITEM_LIST(검사기준항목.sql)를 그대로 따른다.
    public class QcItemService : IQcItemService
    {
        private readonly IDbConnection _dbConnection;

        public QcItemService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<PagedResult<QcItem>> GetQcItemsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            string? qcItemCd,
            string? qcItemName,
            string? qcProcType,
            string? qcItemType,
            string? qcBaseDiv,
            string? useFlag)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.QS1030 A
                LEFT JOIN SYSADM.QS1050 B ON A.GAGE_ID = B.GAGE_ID
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND A.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(bizCd))
            {
                baseQuery.Append(" AND A.BIZCD = :BizCd");
                parameters.Add("BizCd", bizCd);
            }
            // 원본 프로시저와 동일하게 코드/명은 앞부분 일치(prefix) 검색
            if (!string.IsNullOrEmpty(qcItemCd))
            {
                baseQuery.Append(" AND A.QC_ITEM_CD LIKE :QcItemCd");
                parameters.Add("QcItemCd", qcItemCd + "%");
            }
            if (!string.IsNullOrEmpty(qcItemName))
            {
                baseQuery.Append(" AND A.QC_ITEM_NAME LIKE :QcItemName");
                parameters.Add("QcItemName", qcItemName + "%");
            }
            if (!string.IsNullOrEmpty(qcProcType))
            {
                baseQuery.Append(" AND A.QC_PROC_TYPE = :QcProcType");
                parameters.Add("QcProcType", qcProcType);
            }
            if (!string.IsNullOrEmpty(qcItemType))
            {
                baseQuery.Append(" AND A.QC_ITEM_TYPE = :QcItemType");
                parameters.Add("QcItemType", qcItemType);
            }
            if (!string.IsNullOrEmpty(qcBaseDiv))
            {
                baseQuery.Append(" AND A.QC_BASE_DIV = :QcBaseDiv");
                parameters.Add("QcBaseDiv", qcBaseDiv);
            }
            if (!string.IsNullOrEmpty(useFlag))
            {
                baseQuery.Append(" AND A.USE_FLAG = :UseFlag");
                parameters.Add("UseFlag", useFlag);
            }

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a2.*, ROWNUM rnum FROM (
                        SELECT
                            A.*,
                            B.GAGE_CD as GageCd,
                            B.GAGE_NAME as GageName
                        {baseQuery}
                        ORDER BY A.CORCD, A.BIZCD, A.QC_ITEM_ORDER ASC
                    ) a2 WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<QcItem>(dataSql, parameters)).ToList();

            return new PagedResult<QcItem>(items, totalCount, page, pageSize);
        }
    }
}
