using Dapper;
using CSR.Models;
using CSR.Models.QMS;
using System;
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
    public interface IDefectMailService
    {
        Task<PagedResult<DefectMail>> GetDefectMailsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            string? itemCd,
            long? defectClassId,
            string? useFlag);

        Task<DefectMail?> GetDefectMailByIdAsync(long defectMailId);

        Task<List<DefectMailAddr>> GetDefectMailAddrsAsync(long defectMailId);

        Task<List<DefectClassOption>> GetDefectClassOptionsAsync();

        Task<List<ItemOption>> GetItemOptionsAsync();

        Task<long> CreateDefectMailAsync(DefectMailCreateModel model, string userId);

        Task<bool> UpdateDefectMailAsync(DefectMailCreateModel model, string userId);

        // SYSADM.SP_SEND_EMAIL_ERM(수신자, 제목, 내용) 프로시저로 테스트 메일을 발송한다.
        // (한글 제목/본문이 안 깨지고 정상 전송되는 것을 확인한 프로시저로 SP_SEND_MAIL에서 교체됨)
        // itemCd/itemNm/defectClassPath는 실제 불량 발생 상황을 흉내내기 위해 메일 본문에 표시한다.
        Task SendTestMailAsync(string toEmail, string? itemCd, string? itemNm, string? defectClassPath);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // SYSADM.TB_DEFECT_MAIL(규칙)/TB_DEFECT_MAIL_ADDR(수신자)는 CSR에서 직접 관리하는 테이블이라
    // 다른 QMS 조회화면들과 달리 이 서비스는 조회 전용이 아니라 INSERT도 수행한다.
    // PK 채번은 TB_ISSUE_INFO 등 기존 커스텀 TB_ 테이블과 동일하게 시퀀스(SEQ_TB_DEFECT_MAIL,
    // SEQ_TB_DEFECT_MAIL_ADDR)를 쓴다고 가정한다 - 두 시퀀스가 SYSADM 스키마에 미리 만들어져 있어야 한다.
    public class DefectMailService : IDefectMailService
    {
        private readonly IDbConnection _dbConnection;

        public DefectMailService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        private const string ClassPathSubquery = @"
            SELECT DEFECT_CLASS_ID, SYS_CONNECT_BY_PATH(DEFECT_CLASS_NAME, ' > ') AS CLASS_PATH
            FROM SYSADM.QS1060
            START WITH PARENT_CLASS_ID IS NULL
            CONNECT BY PRIOR DEFECT_CLASS_ID = PARENT_CLASS_ID";

        private static string StripLeadingSeparator(string? path)
        {
            if (string.IsNullOrEmpty(path)) return path ?? string.Empty;
            return path.StartsWith(" > ") ? path.Substring(3) : path;
        }

        public async Task<PagedResult<DefectMail>> GetDefectMailsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            string? itemCd,
            long? defectClassId,
            string? useFlag)
        {
            var baseQuery = new System.Text.StringBuilder($@"
                FROM SYSADM.TB_DEFECT_MAIL M
                LEFT JOIN SYSADM.CD6000 I ON M.ITEMCD = I.ITEMCD
                LEFT JOIN ({ClassPathSubquery}) T ON M.DEFECT_CLASS_ID = T.DEFECT_CLASS_ID
                WHERE 1 = 1");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND M.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(bizCd))
            {
                baseQuery.Append(" AND M.BIZCD = :BizCd");
                parameters.Add("BizCd", bizCd);
            }
            if (!string.IsNullOrEmpty(itemCd))
            {
                baseQuery.Append(" AND M.ITEMCD = :ItemCd");
                parameters.Add("ItemCd", itemCd);
            }
            if (defectClassId.HasValue)
            {
                baseQuery.Append(" AND M.DEFECT_CLASS_ID = :DefectClassId");
                parameters.Add("DefectClassId", defectClassId.Value);
            }
            if (!string.IsNullOrEmpty(useFlag))
            {
                baseQuery.Append(" AND M.USE_FLAG = :UseFlag");
                parameters.Add("UseFlag", useFlag);
            }

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a.*, ROWNUM rnum FROM (
                        SELECT
                            M.DEFECT_MAIL_ID, M.CORCD, M.BIZCD, M.ITEMCD,
                            I.B_CLASS_NM as itemnm,
                            M.DEFECT_CLASS_ID,
                            T.CLASS_PATH as defectclasspath,
                            M.USE_FLAG, M.INPUT_USER_ID, M.INPUT_DATE, M.EDIT_USER_ID, M.EDIT_DATE,
                            (SELECT COUNT(*) FROM SYSADM.TB_DEFECT_MAIL_ADDR A
                                WHERE A.DEFECT_MAIL_ID = M.DEFECT_MAIL_ID AND A.USE_FLAG = 'Y') as recipientcount
                        {baseQuery}
                        ORDER BY M.DEFECT_MAIL_ID DESC
                    ) a WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<DefectMail>(dataSql, parameters)).ToList();

            foreach (var item in items)
            {
                item.DefectClassPath = StripLeadingSeparator(item.DefectClassPath);
            }

            return new PagedResult<DefectMail>(items, totalCount, page, pageSize);
        }

        public async Task<DefectMail?> GetDefectMailByIdAsync(long defectMailId)
        {
            var sql = $@"
                SELECT
                    M.DEFECT_MAIL_ID, M.CORCD, M.BIZCD, M.ITEMCD,
                    I.B_CLASS_NM as itemnm,
                    M.DEFECT_CLASS_ID,
                    T.CLASS_PATH as defectclasspath,
                    M.USE_FLAG, M.INPUT_USER_ID, M.INPUT_DATE, M.EDIT_USER_ID, M.EDIT_DATE,
                    (SELECT COUNT(*) FROM SYSADM.TB_DEFECT_MAIL_ADDR A
                        WHERE A.DEFECT_MAIL_ID = M.DEFECT_MAIL_ID AND A.USE_FLAG = 'Y') as recipientcount
                FROM SYSADM.TB_DEFECT_MAIL M
                LEFT JOIN SYSADM.CD6000 I ON M.ITEMCD = I.ITEMCD
                LEFT JOIN ({ClassPathSubquery}) T ON M.DEFECT_CLASS_ID = T.DEFECT_CLASS_ID
                WHERE M.DEFECT_MAIL_ID = :DefectMailId";

            var item = await _dbConnection.QueryFirstOrDefaultAsync<DefectMail>(sql, new { DefectMailId = defectMailId });
            if (item != null)
            {
                item.DefectClassPath = StripLeadingSeparator(item.DefectClassPath);
            }
            return item;
        }

        public async Task<List<DefectMailAddr>> GetDefectMailAddrsAsync(long defectMailId)
        {
            var sql = @"
                SELECT * FROM SYSADM.TB_DEFECT_MAIL_ADDR
                WHERE DEFECT_MAIL_ID = :DefectMailId AND USE_FLAG = 'Y'
                ORDER BY DEFECT_MAIL_ADDR_ID";

            var items = await _dbConnection.QueryAsync<DefectMailAddr>(sql, new { DefectMailId = defectMailId });
            return items.ToList();
        }

        public async Task<List<DefectClassOption>> GetDefectClassOptionsAsync()
        {
            // 불량메일발송 규칙은 대분류(DEFECT_CLASS_LEVEL = 1) 단위로만 사용하고,
            // 등록화면의 법인코드가 '1200'으로 고정되어 있어 여기서도 동일하게 필터링한다.
            var sql = $@"
                SELECT Q.DEFECT_CLASS_ID, Q.CORCD, T.CLASS_PATH
                FROM SYSADM.QS1060 Q
                JOIN ({ClassPathSubquery}) T ON Q.DEFECT_CLASS_ID = T.DEFECT_CLASS_ID
                WHERE Q.DEFECT_CLASS_LEVEL = '1'
                  AND Q.CORCD = '1200'
                ORDER BY Q.CORCD, T.CLASS_PATH";

            var items = (await _dbConnection.QueryAsync<DefectClassOption>(sql)).ToList();
            foreach (var item in items)
            {
                item.CLASS_PATH = StripLeadingSeparator(item.CLASS_PATH);
            }
            return items.Where(i => !string.IsNullOrEmpty(i.CLASS_PATH)).ToList();
        }

        public async Task<List<ItemOption>> GetItemOptionsAsync()
        {
            var sql = @"
                SELECT ITEMCD, B_CLASS_NM as itemnm
                FROM SYSADM.CD6000
                ORDER BY ITEMCD";

            var items = await _dbConnection.QueryAsync<ItemOption>(sql);
            return items.ToList();
        }

        public async Task<long> CreateDefectMailAsync(DefectMailCreateModel model, string userId)
        {
            var recipients = model.Recipients?
                .Where(r => !string.IsNullOrWhiteSpace(r.MailAddr))
                .ToList() ?? new List<DefectMailAddrInput>();

            if (recipients.Count == 0)
            {
                throw new ArgumentException("수신자를 1명 이상 입력해야 합니다.", nameof(model));
            }

            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var insertSql = @"
                    INSERT INTO SYSADM.TB_DEFECT_MAIL (
                        DEFECT_MAIL_ID, CORCD, BIZCD, ITEMCD, DEFECT_CLASS_ID, USE_FLAG,
                        INPUT_USER_ID, INPUT_DATE
                    ) VALUES (
                        SEQ_TB_DEFECT_MAIL.NEXTVAL, :CorCd, :BizCd, :ItemCd, :DefectClassId, :UseFlag,
                        :UserId, SYSDATE
                    ) RETURNING DEFECT_MAIL_ID INTO :NewId";

                var parameters = new DynamicParameters();
                parameters.Add("CorCd", model.CorCd);
                parameters.Add("BizCd", model.BizCd);
                parameters.Add("ItemCd", model.ItemCd);
                parameters.Add("DefectClassId", model.DefectClassId);
                parameters.Add("UseFlag", string.IsNullOrEmpty(model.UseFlag) ? "Y" : model.UseFlag);
                parameters.Add("UserId", userId);
                parameters.Add("NewId", dbType: DbType.Int64, direction: ParameterDirection.Output);

                await _dbConnection.ExecuteAsync(insertSql, parameters, transaction);
                var newId = parameters.Get<long>("NewId");

                await InsertRecipientsAsync(newId, recipients, userId, transaction);

                transaction.Commit();
                return newId;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        public async Task<bool> UpdateDefectMailAsync(DefectMailCreateModel model, string userId)
        {
            if (!model.DefectMailId.HasValue)
            {
                throw new ArgumentException("수정할 규칙의 ID가 없습니다.", nameof(model));
            }

            var recipients = model.Recipients?
                .Where(r => !string.IsNullOrWhiteSpace(r.MailAddr))
                .ToList() ?? new List<DefectMailAddrInput>();

            if (recipients.Count == 0)
            {
                throw new ArgumentException("수신자를 1명 이상 입력해야 합니다.", nameof(model));
            }

            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var updateSql = @"
                    UPDATE SYSADM.TB_DEFECT_MAIL SET
                        CORCD = :CorCd,
                        BIZCD = :BizCd,
                        ITEMCD = :ItemCd,
                        DEFECT_CLASS_ID = :DefectClassId,
                        USE_FLAG = :UseFlag,
                        EDIT_USER_ID = :UserId,
                        EDIT_DATE = SYSDATE
                    WHERE DEFECT_MAIL_ID = :DefectMailId";

                var rows = await _dbConnection.ExecuteAsync(updateSql, new
                {
                    model.CorCd,
                    model.BizCd,
                    model.ItemCd,
                    model.DefectClassId,
                    UseFlag = string.IsNullOrEmpty(model.UseFlag) ? "Y" : model.UseFlag,
                    UserId = userId,
                    DefectMailId = model.DefectMailId.Value
                }, transaction);

                if (rows == 0)
                {
                    transaction.Rollback();
                    return false;
                }

                // 기존 수신자는 전부 비활성화(소프트삭제)하고, 화면에서 제출된 목록을 새로 등록한다
                // (행 단위로 추가/삭제/유지를 구분해서 처리하는 대신, 전체를 교체하는 단순한 방식).
                await _dbConnection.ExecuteAsync(
                    "UPDATE SYSADM.TB_DEFECT_MAIL_ADDR SET USE_FLAG = 'N', EDIT_USER_ID = :UserId, EDIT_DATE = SYSDATE WHERE DEFECT_MAIL_ID = :DefectMailId AND USE_FLAG = 'Y'",
                    new { UserId = userId, DefectMailId = model.DefectMailId.Value },
                    transaction);

                await InsertRecipientsAsync(model.DefectMailId.Value, recipients, userId, transaction);

                transaction.Commit();
                return true;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        private async Task InsertRecipientsAsync(long defectMailId, List<DefectMailAddrInput> recipients, string userId, IDbTransaction transaction)
        {
            var addrSql = @"
                INSERT INTO SYSADM.TB_DEFECT_MAIL_ADDR (
                    DEFECT_MAIL_ADDR_ID, DEFECT_MAIL_ID, USER_ID, MAIL_ADDR, USE_FLAG,
                    INPUT_USER_ID, INPUT_DATE
                ) VALUES (
                    SEQ_TB_DEFECT_MAIL_ADDR.NEXTVAL, :DefectMailId, :UserId, :MailAddr, 'Y',
                    :RegUserId, SYSDATE
                )";

            foreach (var recipient in recipients)
            {
                await _dbConnection.ExecuteAsync(addrSql, new
                {
                    DefectMailId = defectMailId,
                    UserId = string.IsNullOrWhiteSpace(recipient.UserId) ? null : recipient.UserId,
                    MailAddr = recipient.MailAddr,
                    RegUserId = userId
                }, transaction);
            }
        }

        public async Task SendTestMailAsync(string toEmail, string? itemCd, string? itemNm, string? defectClassPath)
        {
            var itemDisplay = string.IsNullOrEmpty(itemCd) ? "-" : $"{itemCd} {itemNm}".Trim();
            var defectDisplay = string.IsNullOrEmpty(defectClassPath) ? "-" : defectClassPath;

            var subject = $"[QMS 불량알림] {itemDisplay} - {defectDisplay} 불량 발생";
            var contents = $@"
                <p>안녕하세요</p>
                <p>등록된 규칙에 해당하는 불량이 발생하여 안내드립니다.</p>
                <table style=""width: 40%; border-collapse: collapse; border: 1px solid #dee2e6; margin: 20px auto; table-layout: fixed;"">
                    <tr>
                        <th style=""border: 1px solid #dee2e6; background-color: #f8f9fa; padding: 12px; width: 30%; font-weight: 600; text-align: center;"">발생일시</th>
                        <td style=""border: 1px solid #dee2e6; padding: 12px; text-align: left;"">{DateTime.Now:yyyy-MM-dd HH:mm:ss}</td>
                    </tr>
                    <tr>
                        <th style=""border: 1px solid #dee2e6; background-color: #f8f9fa; padding: 12px; font-weight: 600; text-align: center;"">품목</th>
                        <td style=""border: 1px solid #dee2e6; padding: 12px; text-align: left;"">{itemDisplay}</td>
                    </tr>
                    <tr>
                        <th style=""border: 1px solid #dee2e6; background-color: #f8f9fa; padding: 12px; font-weight: 600; text-align: center;"">불량유형</th>
                        <td style=""border: 1px solid #dee2e6; padding: 12px; text-align: left; font-weight: bold; color: #333;"">{defectDisplay}</td>
                    </tr>
                </table>
                <p style=""text-align: center; color: #dc3545;"">본 메일은 테스트 발송이며, 실제 불량이 아닙니다.</p>";

            var sql = "BEGIN SYSADM.SP_SEND_EMAIL_ERM(:ToEmail, :Subject, :Contents); END;";
            await _dbConnection.ExecuteAsync(sql, new { ToEmail = toEmail, Subject = subject, Contents = contents });
        }
    }
}
