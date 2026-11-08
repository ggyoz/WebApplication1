using Dapper;
using CSR.Models;
using CSR.Models.QMS;
using System;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;

// 폴더는 Services/QMS 이지만, 이 프로젝트의 서비스 자동등록(Program.cs)이
// 네임스페이스를 "CSR.Services"로 정확히 일치시켜 스캔하기 때문에
// 네임스페이스는 그대로 CSR.Services를 사용한다.
namespace CSR.Services
{
    public interface IWarrantyClaimService
    {
        Task<PagedResult<WarrantyClaim>> GetWarrantyClaimsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            string? csrsDiv,
            string? vinno,
            string? partNo,
            string? badType,
            string? repPartLoc,
            string? baseYm);

        // 엑셀 업로드로 파싱된 보증클레임 목록을 일괄 등록한다.
        // CSRS_ID는 엑셀에 있는 값(단순 행번호로 확인됨)을 무시하고 MAX(CSRS_ID)+1부터 새로 채번한다.
        // 재업로드 시 기존 행과의 중복 체크/업데이트 없이 항상 새 행으로 INSERT한다.
        Task<int> CreateWarrantyClaimsAsync(System.Collections.Generic.List<WarrantyClaim> items, string userId);

        // 엑셀 다운로드용: 목록화면과 동일한 검색조건으로 페이징 없이 전체 결과를 가져온다.
        Task<System.Collections.Generic.List<WarrantyClaim>> GetWarrantyClaimsForExportAsync(
            string? corCd,
            string? bizCd,
            string? csrsDiv,
            string? vinno,
            string? partNo,
            string? badType,
            string? repPartLoc,
            string? baseYm);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 조회는 전부 읽기 전용이지만, CreateWarrantyClaimsAsync(엑셀 업로드)만은 SYSADM.QS9340에 INSERT를 수행한다.
    public class WarrantyClaimService : IWarrantyClaimService
    {
        private readonly IDbConnection _dbConnection;

        public WarrantyClaimService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        private static (System.Text.StringBuilder BaseQuery, DynamicParameters Parameters) BuildBaseQuery(
            string? corCd,
            string? bizCd,
            string? csrsDiv,
            string? vinno,
            string? partNo,
            string? badType,
            string? repPartLoc,
            string? baseYm)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.QS9340
                WHERE USE_FLAG = 'Y'");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(bizCd))
            {
                baseQuery.Append(" AND BIZCD = :BizCd");
                parameters.Add("BizCd", bizCd);
            }
            if (!string.IsNullOrEmpty(csrsDiv))
            {
                baseQuery.Append(" AND CSRS_DIV = :CsrsDiv");
                parameters.Add("CsrsDiv", csrsDiv);
            }
            if (!string.IsNullOrEmpty(vinno))
            {
                baseQuery.Append(" AND VINNO LIKE :Vinno");
                parameters.Add("Vinno", "%" + vinno + "%");
            }
            if (!string.IsNullOrEmpty(partNo))
            {
                baseQuery.Append(" AND PARTNO = :PartNo");
                parameters.Add("PartNo", partNo);
            }
            if (!string.IsNullOrEmpty(badType))
            {
                baseQuery.Append(" AND BAD_TYPE = :BadType");
                parameters.Add("BadType", badType);
            }
            if (!string.IsNullOrEmpty(repPartLoc))
            {
                baseQuery.Append(" AND REP_PART_LOC = :RepPartLoc");
                parameters.Add("RepPartLoc", repPartLoc);
            }
            if (!string.IsNullOrEmpty(baseYm))
            {
                baseQuery.Append(" AND BASE_YM = :BaseYm");
                parameters.Add("BaseYm", baseYm);
            }

            return (baseQuery, parameters);
        }

        public async Task<PagedResult<WarrantyClaim>> GetWarrantyClaimsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            string? csrsDiv,
            string? vinno,
            string? partNo,
            string? badType,
            string? repPartLoc,
            string? baseYm)
        {
            var (baseQuery, parameters) = BuildBaseQuery(corCd, bizCd, csrsDiv, vinno, partNo, badType, repPartLoc, baseYm);

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a.*, ROWNUM rnum FROM (
                        SELECT
                            CSRS_ID, CORCD, BIZCD, CSRS_DIV, TYPE, VINNO, PROJECT_NAME,
                            PARTNO, RPARTNO, PARTNM, SYSTEM, BAD_TYPE, RO_DESC, NOTE,
                            DTC01, DTC02, DTC03, PROD_DATE, SAL_DATE, REPAIR_DATE, REG_DATE,
                            USE_MON, USAGE_DAYS, MILE_KM, RONO, RONO_CODE, REP_PART_LOC, PROD_CORP,
                            RESERVE09, RESERVE10, RESERVE03, BASE_YM, USE_FLAG,
                            INPUT_USERID, INPUT_DATE, EDIT_USERID, EDIT_DATE
                        {baseQuery}
                        ORDER BY REPAIR_DATE DESC, CSRS_ID DESC
                    ) a WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<WarrantyClaim>(dataSql, parameters)).ToList();

            return new PagedResult<WarrantyClaim>(items, totalCount, page, pageSize);
        }

        public async Task<int> CreateWarrantyClaimsAsync(System.Collections.Generic.List<WarrantyClaim> items, string userId)
        {
            if (items == null || items.Count == 0)
            {
                return 0;
            }

            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var nextId = await _dbConnection.ExecuteScalarAsync<long>(
                    "SELECT NVL(MAX(CSRS_ID),0)+1 FROM SYSADM.QS9340", transaction: transaction);

                var insertSql = @"
                    INSERT INTO SYSADM.QS9340 (
                        CSRS_ID, CORCD, BIZCD, CSRS_DIV, TYPE, VINNO, PROJECT_NAME,
                        PARTNO, RPARTNO, PARTNM, SYSTEM, BAD_TYPE, RO_DESC, NOTE,
                        DTC01, DTC02, DTC03, PROD_DATE, SAL_DATE, REPAIR_DATE, REG_DATE,
                        USE_MON, USAGE_DAYS, MILE_KM, RONO, RONO_CODE, REP_PART_LOC, PROD_CORP,
                        RESERVE09, RESERVE10, RESERVE03, BASE_YM, USE_FLAG, INPUT_USERID, INPUT_DATE
                    ) VALUES (
                        :CSRS_ID, :CORCD, :BIZCD, :CSRS_DIV, :TYPE, :VINNO, :PROJECT_NAME,
                        :PARTNO, :RPARTNO, :PARTNM, :SYSTEM, :BAD_TYPE, :RO_DESC, :NOTE,
                        :DTC01, :DTC02, :DTC03, :PROD_DATE, :SAL_DATE, :REPAIR_DATE, :REG_DATE,
                        :USE_MON, :USAGE_DAYS, :MILE_KM, :RONO, :RONO_CODE, :REP_PART_LOC, :PROD_CORP,
                        :RESERVE09, :RESERVE10, :RESERVE03, :BASE_YM, 'Y', :UserId, SYSDATE
                    )";

                foreach (var item in items)
                {
                    item.CSRS_ID = nextId++;
                    var parameters = new DynamicParameters(item);
                    parameters.Add("UserId", userId);
                    await _dbConnection.ExecuteAsync(insertSql, parameters, transaction);
                }

                transaction.Commit();
                return items.Count;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        public async Task<System.Collections.Generic.List<WarrantyClaim>> GetWarrantyClaimsForExportAsync(
            string? corCd,
            string? bizCd,
            string? csrsDiv,
            string? vinno,
            string? partNo,
            string? badType,
            string? repPartLoc,
            string? baseYm)
        {
            var (baseQuery, parameters) = BuildBaseQuery(corCd, bizCd, csrsDiv, vinno, partNo, badType, repPartLoc, baseYm);

            var dataSql = $@"
                SELECT
                    CSRS_ID, CORCD, BIZCD, CSRS_DIV, TYPE, VINNO, PROJECT_NAME,
                    PARTNO, RPARTNO, PARTNM, SYSTEM, BAD_TYPE, RO_DESC, NOTE,
                    DTC01, DTC02, DTC03, PROD_DATE, SAL_DATE, REPAIR_DATE, REG_DATE,
                    USE_MON, USAGE_DAYS, MILE_KM, RONO, RONO_CODE, REP_PART_LOC, PROD_CORP,
                    RESERVE09, RESERVE10, RESERVE03, BASE_YM, USE_FLAG,
                    INPUT_USERID, INPUT_DATE, EDIT_USERID, EDIT_DATE
                {baseQuery}
                ORDER BY REPAIR_DATE DESC, CSRS_ID DESC";

            var items = await _dbConnection.QueryAsync<WarrantyClaim>(dataSql, parameters);
            return items.ToList();
        }
    }
}
