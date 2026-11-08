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
    public interface IInspectionEquipmentService
    {
        Task<PagedResult<InspectionEquipment>> GetInspectionEquipmentsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? searchValue,
            string? gageType,
            string? useFlag);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 조회 전용: SYSADM.QS1050 테이블에 어떠한 쓰기 작업도 하지 않는다.
    public class InspectionEquipmentService : IInspectionEquipmentService
    {
        private readonly IDbConnection _dbConnection;

        public InspectionEquipmentService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<PagedResult<InspectionEquipment>> GetInspectionEquipmentsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? searchValue,
            string? gageType,
            string? useFlag)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.QS1050 Q
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND Q.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(searchValue))
            {
                baseQuery.Append(" AND (Q.GAGE_CD LIKE :SearchValue OR Q.GAGE_NAME LIKE :SearchValue)");
                parameters.Add("SearchValue", "%" + searchValue + "%");
            }
            if (!string.IsNullOrEmpty(gageType))
            {
                baseQuery.Append(" AND Q.GAGE_TYPE = :GageType");
                parameters.Add("GageType", gageType);
            }
            if (!string.IsNullOrEmpty(useFlag))
            {
                baseQuery.Append(" AND Q.USE_FLAG = :UseFlag");
                parameters.Add("UseFlag", useFlag);
            }

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a.*, ROWNUM rnum FROM (
                        SELECT Q.*
                        {baseQuery}
                        ORDER BY Q.CORCD, Q.GAGE_CD
                    ) a WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<InspectionEquipment>(dataSql, parameters)).ToList();

            return new PagedResult<InspectionEquipment>(items, totalCount, page, pageSize);
        }
    }
}
