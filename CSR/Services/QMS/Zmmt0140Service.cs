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
    public interface IZmmt0140Service
    {
        Task<PagedResult<Zmmt0140>> GetZmmt0140ListAsync(
            int page,
            int pageSize,
            string? mesDoc,
            DateTime? ifDateFrom,
            DateTime? ifDateTo,
            string? bwart,
            string? budat,
            string? lgort,
            string? matnr,
            string? umlgo);

        // 창고이동(BWART=311) 취소: 원본 행을 FROM/TO(LGORT/UMLGO)만 반대로 바꿔 새 전표로 INSERT한다.
        // 성공 시 새로 채번된 MES_DOC를, 원본 행을 찾지 못하면 null을 반환한다.
        Task<string?> CancelMoveAsync(
            string bukrs,
            string werks,
            string mesDoc,
            string ifDate,
            string ifTime,
            string bwart);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // IF12.ZMMT0140은 SAP로 인터페이스되는 창고간 이동/사급자재 재고이동 MES 수신 테이블.
    // IF_DATE/BUDAT 등은 실제 DATE 타입이 아니라 'yyyyMMdd' 형식의 VARCHAR2라 문자열로 그대로 다룬다.
    // 조회는 전부 읽기 전용이지만, CancelMoveAsync만은 창고이동 취소전표를 새로 만들기 위해
    // IF12.ZMMT0140에 INSERT를 수행한다 (원본 행은 그대로 두고 반대 방향 전표를 새로 추가).
    public class Zmmt0140Service : IZmmt0140Service
    {
        private readonly IDbConnection _dbConnection;

        public Zmmt0140Service([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<PagedResult<Zmmt0140>> GetZmmt0140ListAsync(
            int page,
            int pageSize,
            string? mesDoc,
            DateTime? ifDateFrom,
            DateTime? ifDateTo,
            string? bwart,
            string? budat,
            string? lgort,
            string? matnr,
            string? umlgo)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM IF12.ZMMT0140
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(mesDoc))
            {
                baseQuery.Append(" AND MES_DOC = :MesDoc");
                parameters.Add("MesDoc", mesDoc);
            }
            if (ifDateFrom.HasValue)
            {
                baseQuery.Append(" AND IF_DATE >= :IfDateFrom");
                parameters.Add("IfDateFrom", ifDateFrom.Value.ToString("yyyyMMdd"));
            }
            if (ifDateTo.HasValue)
            {
                baseQuery.Append(" AND IF_DATE <= :IfDateTo");
                parameters.Add("IfDateTo", ifDateTo.Value.ToString("yyyyMMdd"));
            }
            if (!string.IsNullOrEmpty(bwart))
            {
                baseQuery.Append(" AND BWART = :Bwart");
                parameters.Add("Bwart", bwart);
            }
            if (!string.IsNullOrEmpty(budat))
            {
                baseQuery.Append(" AND BUDAT = :Budat");
                parameters.Add("Budat", budat);
            }
            if (!string.IsNullOrEmpty(lgort))
            {
                baseQuery.Append(" AND LGORT = :Lgort");
                parameters.Add("Lgort", lgort);
            }
            if (!string.IsNullOrEmpty(matnr))
            {
                baseQuery.Append(" AND MATNR = :Matnr");
                parameters.Add("Matnr", matnr);
            }
            if (!string.IsNullOrEmpty(umlgo))
            {
                baseQuery.Append(" AND UMLGO = :Umlgo");
                parameters.Add("Umlgo", umlgo);
            }

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a2.*, ROWNUM rnum FROM (
                        SELECT
                            BUKRS, WERKS, MES_DOC, IF_DATE, IF_TIME, BWART, BUDAT, BKTXT,
                            KOSTL, LGORT, SOBKZ, MATNR, KDAUF, KDPOS, UMWRK, UMLGO, UMMAT,
                            MAT_KDAUF, MAT_KDPOS, LIFNR, MENGE, MEINS, MBLNR, ZEILE, MJAHR,
                            ZRSLT_SAP, ZMSG_SAP, ZDATE_SAP, ZTIME_SAP, ZDATE_PO,
                            ZRSLT_LEGACY, ZDATE_LEGACY, ZMSG_LEGACY
                        {baseQuery}
                        ORDER BY IF_DATE DESC, IF_TIME DESC
                    ) a2 WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<Zmmt0140>(dataSql, parameters)).ToList();

            return new PagedResult<Zmmt0140>(items, totalCount, page, pageSize);
        }

        public async Task<string?> CancelMoveAsync(
            string bukrs,
            string werks,
            string mesDoc,
            string ifDate,
            string ifTime,
            string bwart)
        {
            // MES_DOC 채번: MM4093 시퀀스의 다음 값을 먼저 조회한 뒤 그 값을 INSERT에 사용한다.
            var newMesDoc = await _dbConnection.ExecuteScalarAsync<string>("SELECT TO_CHAR(SEQ_MM4093.NEXTVAL) FROM DUAL");

            var insertSql = @"
                INSERT INTO IF12.ZMMT0140 (
                    BUKRS, WERKS, MES_DOC, IF_DATE, IF_TIME, BWART, BUDAT, BKTXT, KOSTL,
                    LGORT, SOBKZ, MATNR, KDAUF, KDPOS, UMWRK, UMLGO, UMMAT, MAT_KDAUF, MAT_KDPOS,
                    LIFNR, MENGE, MEINS, MBLNR, ZEILE, MJAHR,
                    ZRSLT_SAP, ZMSG_SAP, ZDATE_SAP, ZTIME_SAP, ZDATE_PO,
                    ZRSLT_LEGACY, ZDATE_LEGACY, ZMSG_LEGACY
                )
                SELECT
                    BUKRS, WERKS, :NewMesDoc, IF_DATE, IF_TIME, BWART, BUDAT, BKTXT, KOSTL,
                    UMLGO, SOBKZ, MATNR, KDAUF, KDPOS, UMWRK, LGORT, UMMAT, MAT_KDAUF, MAT_KDPOS,
                    LIFNR, MENGE, MEINS, MBLNR, ZEILE, MJAHR,
                    NULL, NULL, NULL, NULL, null, -- ZRSLT/ZMSG/ZDATE/ZTIME_SAP: 신규건으로 SAP 재처리되도록 NULL
                    null, null, null
                FROM IF12.ZMMT0140
                WHERE BUKRS = :Bukrs AND WERKS = :Werks AND MES_DOC = :MesDoc
                  AND IF_DATE = :IfDate AND IF_TIME = :IfTime AND BWART = :Bwart";

            var parameters = new DynamicParameters();
            parameters.Add("NewMesDoc", newMesDoc);
            parameters.Add("Bukrs", bukrs);
            parameters.Add("Werks", werks);
            parameters.Add("MesDoc", mesDoc);
            parameters.Add("IfDate", ifDate);
            parameters.Add("IfTime", ifTime);
            parameters.Add("Bwart", bwart);

            var affected = await _dbConnection.ExecuteAsync(insertSql, parameters);
            return affected > 0 ? newMesDoc : null;
        }
    }
}
