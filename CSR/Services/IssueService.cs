using Dapper;
using CSR.Models;
using System.Data;
using Microsoft.AspNetCore.Hosting;
using Microsoft.Extensions.Logging;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;
using System;

namespace CSR.Services
{
    public interface IIssueService
    {
        Task<PagedResult<IssueInfo>> GetIssueInfosAsync(
            int page,
            int pageSize,
            string? stageCd,
            string? issueTypeCd,
            string? procStatusCd,
            string? priorityCd,
            string? searchValue,
            string? corCd,
            string? deptCd,
            string? officeCd,
            string? teamCd,
            string? myDeptCd,
            string? sortColumn = "ISSUEID",
            string? sortOrder = "DESC");

        Task<IssueInfo?> GetIssueInfoByIdAsync(int id);
        Task<int> CreateIssueInfoAsync(IssueInfo issueInfo, List<string> deptCds, IEnumerable<IFormFile> files);
        Task<bool> UpdateIssueInfoAsync(IssueInfo issueInfo, IEnumerable<IFormFile> newFiles, List<int>? deletedFiles);
        Task<IssueDept?> GetIssueDeptByIdAsync(int issueDeptId);
        Task<bool> SubmitDeptAnswerAsync(IssueDept deptAnswer, IEnumerable<IFormFile> newFiles);
        Task<bool> CloseIssueAsync(int issueId, string closeUserId, string? closeRemark);
        Task<bool> DeleteIssueInfoAsync(int id, string userId);
        Task<IssueFile?> GetIssueFileByIdAsync(int fileId);
    }

    public class IssueService : IIssueService
    {
        // TB_COMM_CODE 최상위 그룹명 (CODEID가 아닌 CODE 문자열을 값으로 사용)
        private const string GROUP_STAGE = "공정문제점_단계";
        private const string GROUP_ISSUE_TYPE = "공정문제점_문제유형";
        private const string GROUP_PROC_STATUS = "공정문제점_진행상태";
        private const string GROUP_ANSWER_STATUS = "공정문제점_답변상태";

        // TB_ISSUE_INFO.PROC_STATUS / TB_ISSUE_DEPT.ANSWER_STATUS 값
        private const string STATUS_REG = "REG";
        private const string STATUS_ANSWERING = "ANSWERING";
        private const string STATUS_ALL_ANSWERED = "ALL_ANS";
        private const string STATUS_CLOSED = "CLOSED";
        private const string ANSWER_WAIT = "WAIT";
        private const string ANSWER_DONE = "DONE";

        private readonly IDbConnection _dbConnection;
        private readonly IWebHostEnvironment _hostingEnvironment;
        private readonly ILogger<IssueService> _logger;
        private readonly ICommCodeService _commCodeService;

        public IssueService(IDbConnection dbConnection, IWebHostEnvironment hostingEnvironment, ILogger<IssueService> logger, ICommCodeService commCodeService)
        {
            _dbConnection = dbConnection;
            _hostingEnvironment = hostingEnvironment;
            _logger = logger;
            _commCodeService = commCodeService;

            var uploadFolder = Path.Combine(_hostingEnvironment.WebRootPath, "uploads", "issue");
            if (!Directory.Exists(uploadFolder))
            {
                Directory.CreateDirectory(uploadFolder);
            }
        }

        // 공정문제점 코드그룹(CODE 값 -> 이름)을 한번에 읽어와 매핑 테이블로 구성.
        // CODEID를 값으로 쓰는 기존 방식과 달리 CODE 문자열을 키로 쓰기 때문에
        // 실 DB에 등록된 CODEID 순번을 몰라도 동작한다.
        private async Task<Dictionary<(string Group, string Code), string>> BuildCodeNameMapAsync()
        {
            var allCodes = await _commCodeService.GetAllCommCodesAsync();
            var groupNamesById = allCodes.Where(c => c.PARENTID == 0).ToDictionary(c => c.CODEID, c => c.CODENM);

            var map = new Dictionary<(string, string), string>();
            foreach (var code in allCodes.Where(c => c.PARENTID != 0 && !string.IsNullOrEmpty(c.CODE)))
            {
                if (groupNamesById.TryGetValue(code.PARENTID, out var groupName))
                {
                    map[(groupName, code.CODE!)] = code.CODENM;
                }
            }
            return map;
        }

        private static string? LookupName(Dictionary<(string Group, string Code), string> map, string group, string? code)
        {
            if (string.IsNullOrEmpty(code)) return null;
            return map.TryGetValue((group, code), out var name) ? name : null;
        }

        private (string Sql, DynamicParameters Parameters) BuildIssueInfoBaseQuery(
            string? stageCd,
            string? issueTypeCd,
            string? procStatusCd,
            string? priorityCd,
            string? searchValue,
            string? corCd,
            string? deptCd,
            string? officeCd,
            string? teamCd,
            string? myDeptCd)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM TB_ISSUE_INFO I
                LEFT JOIN TB_USER_INFO U_REQ ON I.REQUSERID = U_REQ.USERID
                LEFT JOIN TB_COMM_CODE PR ON I.PRIORITYCD = PR.CODEID AND PR.PARENTID = 1
                LEFT JOIN TB_COR_INFO CO ON I.CORCD = CO.CORCD
                LEFT JOIN TB_DEPT_INFO D ON I.DEPTCD = D.DEPTCD
                LEFT JOIN TB_DEPT_INFO OFI ON I.OFFICECD = OFI.DEPTCD
                LEFT JOIN TB_DEPT_INFO TM ON I.TEAMCD = TM.DEPTCD
                WHERE I.USEYN = 'Y'");

            var parameters = new DynamicParameters();

            if (!string.IsNullOrEmpty(stageCd))
            {
                baseQuery.Append(" AND I.STAGE_CD = :StageCd");
                parameters.Add("StageCd", stageCd);
            }
            if (!string.IsNullOrEmpty(issueTypeCd))
            {
                baseQuery.Append(" AND I.ISSUE_TYPE_CD = :IssueTypeCd");
                parameters.Add("IssueTypeCd", issueTypeCd);
            }
            if (!string.IsNullOrEmpty(procStatusCd))
            {
                baseQuery.Append(" AND I.PROC_STATUS = :ProcStatusCd");
                parameters.Add("ProcStatusCd", procStatusCd);
            }
            if (!string.IsNullOrEmpty(priorityCd))
            {
                baseQuery.Append(" AND I.PRIORITYCD = :PriorityCd");
                parameters.Add("PriorityCd", priorityCd);
            }
            if (!string.IsNullOrEmpty(searchValue))
            {
                baseQuery.Append(" AND I.TITLE LIKE :SearchValue");
                parameters.Add("SearchValue", "%" + searchValue + "%");
            }
            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND I.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(deptCd))
            {
                baseQuery.Append(" AND I.DEPTCD IN :DeptCd");
                parameters.Add("DeptCd", deptCd.Split(','));
            }
            if (!string.IsNullOrEmpty(officeCd))
            {
                baseQuery.Append(" AND I.OFFICECD IN :OfficeCd");
                parameters.Add("OfficeCd", officeCd.Split(','));
            }
            if (!string.IsNullOrEmpty(teamCd))
            {
                baseQuery.Append(" AND I.TEAMCD IN :TeamCd");
                parameters.Add("TeamCd", teamCd.Split(','));
            }
            // 담당부서 기준 조회 (내 부서가 답변해야 할 문제점). 세션의 법인/본부/사업장/팀 코드 중
            // 어느 레벨로 배정됐을지 몰라 여러 코드를 콤마로 받아 IN 조건으로 매칭한다.
            if (!string.IsNullOrEmpty(myDeptCd))
            {
                baseQuery.Append(@" AND EXISTS (
                    SELECT 1 FROM TB_ISSUE_DEPT ISD
                    WHERE ISD.ISSUEID = I.ISSUEID AND ISD.DEPTCD IN :MyDeptCd AND ISD.USEYN = 'Y'
                )");
                parameters.Add("MyDeptCd", myDeptCd.Split(','));
            }

            return (baseQuery.ToString(), parameters);
        }

        public async Task<PagedResult<IssueInfo>> GetIssueInfosAsync(
            int page,
            int pageSize,
            string? stageCd,
            string? issueTypeCd,
            string? procStatusCd,
            string? priorityCd,
            string? searchValue,
            string? corCd,
            string? deptCd,
            string? officeCd,
            string? teamCd,
            string? myDeptCd,
            string? sortColumn = "ISSUEID",
            string? sortOrder = "DESC")
        {
            var (baseQuery, parameters) = BuildIssueInfoBaseQuery(
                stageCd, issueTypeCd, procStatusCd, priorityCd, searchValue, corCd, deptCd, officeCd, teamCd, myDeptCd);

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var sortCol = sortColumn?.ToUpper() switch
            {
                "ISSUEID" => "I.ISSUEID",
                "TITLE" => "I.TITLE",
                "OCCURDATE" => "I.OCCUR_DATE",
                "DUEDATE" => "I.DUEDATE",
                "REQUSERNAME" => "U_REQ.USERNAME",
                _ => "I.ISSUEID"
            };
            var sOrder = sortOrder?.ToUpper() == "ASC" ? "ASC" : "DESC";

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a.*, ROWNUM rnum FROM (
                        SELECT
                            I.*,
                            U_REQ.USERNAME as ReqUserName,
                            PR.CODENM as PriorityName,
                            CO.CORNM as CorpName,
                            D.DEPTNAME as DeptName,
                            OFI.DEPTNAME as OfficeName,
                            TM.DEPTNAME as TeamName,
                            (SELECT COUNT(*) FROM TB_ISSUE_DEPT ISD1 WHERE ISD1.ISSUEID = I.ISSUEID AND ISD1.USEYN = 'Y') AS TotalDeptCount,
                            (SELECT COUNT(*) FROM TB_ISSUE_DEPT ISD2 WHERE ISD2.ISSUEID = I.ISSUEID AND ISD2.USEYN = 'Y' AND ISD2.ANSWER_STATUS = '{ANSWER_DONE}') AS AnsweredDeptCount
                        {baseQuery}
                        ORDER BY {sortCol} {sOrder}
                    ) a WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<IssueInfo>(dataSql, parameters)).ToList();

            var codeMap = await BuildCodeNameMapAsync();
            foreach (var item in items)
            {
                item.StageName = LookupName(codeMap, GROUP_STAGE, item.STAGE_CD);
                item.IssueTypeName = LookupName(codeMap, GROUP_ISSUE_TYPE, item.ISSUE_TYPE_CD);
                item.ProcStatusName = LookupName(codeMap, GROUP_PROC_STATUS, item.PROC_STATUS);
            }

            return new PagedResult<IssueInfo>(items, totalCount, page, pageSize);
        }

        public async Task<IssueInfo?> GetIssueInfoByIdAsync(int id)
        {
            var sql = @"
                SELECT
                    I.*,
                    U_REQ.USERNAME as ReqUserName,
                    U_CLOSE.USERNAME as CloseUserName,
                    PR.CODENM as PriorityName,
                    CO.CORNM as CorpName,
                    D.DEPTNAME as DeptName,
                    OFI.DEPTNAME as OfficeName,
                    TM.DEPTNAME as TeamName
                FROM TB_ISSUE_INFO I
                LEFT JOIN TB_USER_INFO U_REQ ON I.REQUSERID = U_REQ.USERID
                LEFT JOIN TB_USER_INFO U_CLOSE ON I.CLOSE_USERID = U_CLOSE.USERID
                LEFT JOIN TB_COMM_CODE PR ON I.PRIORITYCD = PR.CODEID AND PR.PARENTID = 1
                LEFT JOIN TB_COR_INFO CO ON I.CORCD = CO.CORCD
                LEFT JOIN TB_DEPT_INFO D ON I.DEPTCD = D.DEPTCD
                LEFT JOIN TB_DEPT_INFO OFI ON I.OFFICECD = OFI.DEPTCD
                LEFT JOIN TB_DEPT_INFO TM ON I.TEAMCD = TM.DEPTCD
                WHERE I.ISSUEID = :ID AND I.USEYN = 'Y'";

            var issueInfo = await _dbConnection.QueryFirstOrDefaultAsync<IssueInfo>(sql, new { ID = id });
            if (issueInfo == null)
            {
                return null;
            }

            var codeMap = await BuildCodeNameMapAsync();
            issueInfo.StageName = LookupName(codeMap, GROUP_STAGE, issueInfo.STAGE_CD);
            issueInfo.IssueTypeName = LookupName(codeMap, GROUP_ISSUE_TYPE, issueInfo.ISSUE_TYPE_CD);
            issueInfo.ProcStatusName = LookupName(codeMap, GROUP_PROC_STATUS, issueInfo.PROC_STATUS);

            var deptSql = @"
                SELECT
                    ISD.*,
                    D.DEPTNAME as DeptName,
                    U_RES.USERNAME as ResUserName,
                    U_ANS.USERNAME as AnswerUserName
                FROM TB_ISSUE_DEPT ISD
                LEFT JOIN TB_DEPT_INFO D ON ISD.DEPTCD = D.DEPTCD
                LEFT JOIN TB_USER_INFO U_RES ON ISD.RESUSERID = U_RES.USERID
                LEFT JOIN TB_USER_INFO U_ANS ON ISD.ANSWER_USERID = U_ANS.USERID
                WHERE ISD.ISSUEID = :ISSUEID AND ISD.USEYN = 'Y'
                ORDER BY ISD.ISSUE_DEPTID";
            var deptAnswers = (await _dbConnection.QueryAsync<IssueDept>(deptSql, new { ISSUEID = id })).ToList();
            foreach (var dept in deptAnswers)
            {
                dept.AnswerStatusName = LookupName(codeMap, GROUP_ANSWER_STATUS, dept.ANSWER_STATUS);
            }
            issueInfo.DeptAnswers = deptAnswers;
            issueInfo.TotalDeptCount = deptAnswers.Count;
            issueInfo.AnsweredDeptCount = deptAnswers.Count(d => d.ANSWER_STATUS == ANSWER_DONE);

            var fileSql = "SELECT * FROM TB_ISSUE_FILE WHERE ISSUEID = :ISSUEID AND USEYN = 'Y' ORDER BY FILEID";
            issueInfo.AttachFiles = (await _dbConnection.QueryAsync<IssueFile>(fileSql, new { ISSUEID = id })).ToList();

            var histSql = @"
                SELECT H.*, U.USERNAME as RegUserName
                FROM TB_ISSUE_HIST H
                LEFT JOIN TB_USER_INFO U ON H.REG_USERID = U.USERID
                WHERE H.ISSUEID = :ISSUEID AND H.USEYN = 'Y'
                ORDER BY H.HISTORYID DESC";
            issueInfo.History = (await _dbConnection.QueryAsync<IssueHist>(histSql, new { ISSUEID = id })).ToList();

            return issueInfo;
        }

        public async Task<int> CreateIssueInfoAsync(IssueInfo issueInfo, List<string> deptCds, IEnumerable<IFormFile> files)
        {
            if (deptCds == null || !deptCds.Any())
            {
                throw new ArgumentException("담당부서를 1개 이상 선택해야 합니다.", nameof(deptCds));
            }

            issueInfo.PROC_STATUS = STATUS_REG;

            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var sql = @"
                    INSERT INTO TB_ISSUE_INFO (
                        ISSUEID, TITLE, CONTENTS_HTML, CONTENTS_TEXT, STAGE_CD, ISSUE_TYPE_CD, PROCESS_NAME, EQUIPMENT_NAME,
                        OCCUR_DATE, DUEDATE, PRIORITYCD, PROC_STATUS, CORCD, DEPTCD, OFFICECD, TEAMCD, REQUSERID,
                        USEYN, REG_DATE, REG_USERID
                    ) VALUES (
                        SEQ_TB_ISSUE_INFO.NEXTVAL, :TITLE, :CONTENTS_HTML, :CONTENTS_TEXT, :STAGE_CD, :ISSUE_TYPE_CD, :PROCESS_NAME, :EQUIPMENT_NAME,
                        :OCCUR_DATE, :DUEDATE, :PRIORITYCD, :PROC_STATUS, :CORCD, :DEPTCD, :OFFICECD, :TEAMCD, :REQUSERID,
                        'Y', SYSDATE, :REG_USERID
                    ) RETURNING ISSUEID INTO :NewIssueId";

                var parameters = new DynamicParameters(issueInfo);
                parameters.Add("NewIssueId", dbType: DbType.Int32, direction: ParameterDirection.Output);

                await _dbConnection.ExecuteAsync(sql, parameters, transaction);
                var newIssueId = parameters.Get<int>("NewIssueId");
                issueInfo.ISSUEID = newIssueId;

                var deptSql = @"
                    INSERT INTO TB_ISSUE_DEPT (ISSUE_DEPTID, ISSUEID, DEPTCD, ANSWER_STATUS, USEYN, REG_DATE, REG_USERID)
                    VALUES (SEQ_TB_ISSUE_DEPT.NEXTVAL, :IssueId, :DeptCd, :AnswerStatus, 'Y', SYSDATE, :RegUserId)";
                foreach (var deptCd in deptCds.Where(d => !string.IsNullOrWhiteSpace(d)).Distinct())
                {
                    await _dbConnection.ExecuteAsync(deptSql,
                        new { IssueId = newIssueId, DeptCd = deptCd, AnswerStatus = ANSWER_WAIT, RegUserId = issueInfo.REG_USERID },
                        transaction);
                }

                await CreateIssueHistoryAsync(newIssueId, issueInfo.TITLE, issueInfo.CONTENTS_HTML, issueInfo.PROC_STATUS, "최초등록", issueInfo.REG_USERID, transaction);

                if (files != null && files.Any())
                {
                    await AddIssueFilesAsync(newIssueId, null, "REG", files, issueInfo.REG_USERID, transaction);
                }

                transaction.Commit();
                return newIssueId;
            }
            catch (Exception ex)
            {
                transaction.Rollback();
                _logger.LogError(ex, "Error creating issue.");
                throw;
            }
        }

        public async Task<bool> UpdateIssueInfoAsync(IssueInfo issueInfo, IEnumerable<IFormFile> newFiles, List<int>? deletedFiles)
        {
            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var sql = @"
                    UPDATE TB_ISSUE_INFO SET
                        TITLE = :TITLE,
                        CONTENTS_HTML = :CONTENTS_HTML,
                        CONTENTS_TEXT = :CONTENTS_TEXT,
                        STAGE_CD = :STAGE_CD,
                        ISSUE_TYPE_CD = :ISSUE_TYPE_CD,
                        PROCESS_NAME = :PROCESS_NAME,
                        EQUIPMENT_NAME = :EQUIPMENT_NAME,
                        OCCUR_DATE = :OCCUR_DATE,
                        DUEDATE = :DUEDATE,
                        PRIORITYCD = :PRIORITYCD,
                        UPDATE_DATE = SYSDATE,
                        UPDATE_USERID = :UPDATE_USERID
                    WHERE ISSUEID = :ISSUEID";

                await _dbConnection.ExecuteAsync(sql, issueInfo, transaction);

                await CreateIssueHistoryAsync(issueInfo.ISSUEID, issueInfo.TITLE, issueInfo.CONTENTS_HTML, issueInfo.PROC_STATUS, "수정", issueInfo.UPDATE_USERID ?? issueInfo.REG_USERID, transaction);

                if (newFiles != null && newFiles.Any())
                {
                    await AddIssueFilesAsync(issueInfo.ISSUEID, null, "REG", newFiles, issueInfo.UPDATE_USERID ?? issueInfo.REG_USERID, transaction);
                }
                if (deletedFiles != null && deletedFiles.Any())
                {
                    await DeleteIssueFilesAsync(deletedFiles, transaction);
                }

                transaction.Commit();
                return true;
            }
            catch (Exception ex)
            {
                transaction.Rollback();
                _logger.LogError(ex, "Error updating issue {IssueId}.", issueInfo.ISSUEID);
                throw;
            }
        }

        public async Task<IssueDept?> GetIssueDeptByIdAsync(int issueDeptId)
        {
            var sql = @"
                SELECT
                    ISD.*,
                    D.DEPTNAME as DeptName,
                    U_RES.USERNAME as ResUserName,
                    U_ANS.USERNAME as AnswerUserName
                FROM TB_ISSUE_DEPT ISD
                LEFT JOIN TB_DEPT_INFO D ON ISD.DEPTCD = D.DEPTCD
                LEFT JOIN TB_USER_INFO U_RES ON ISD.RESUSERID = U_RES.USERID
                LEFT JOIN TB_USER_INFO U_ANS ON ISD.ANSWER_USERID = U_ANS.USERID
                WHERE ISD.ISSUE_DEPTID = :ID";
            return await _dbConnection.QueryFirstOrDefaultAsync<IssueDept>(sql, new { ID = issueDeptId });
        }

        public async Task<bool> SubmitDeptAnswerAsync(IssueDept deptAnswer, IEnumerable<IFormFile> newFiles)
        {
            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var updateSql = @"
                    UPDATE TB_ISSUE_DEPT SET
                        ANSWER_HTML = :ANSWER_HTML,
                        ANSWER_TEXT = :ANSWER_TEXT,
                        ANSWER_STATUS = :AnswerStatus,
                        ANSWER_DATE = SYSDATE,
                        ANSWER_USERID = :ANSWER_USERID,
                        UPDATE_DATE = SYSDATE,
                        UPDATE_USERID = :ANSWER_USERID
                    WHERE ISSUE_DEPTID = :ISSUE_DEPTID";

                var updateParams = new DynamicParameters(deptAnswer);
                updateParams.Add("AnswerStatus", ANSWER_DONE);
                await _dbConnection.ExecuteAsync(updateSql, updateParams, transaction);

                var issueId = await _dbConnection.ExecuteScalarAsync<int>(
                    "SELECT ISSUEID FROM TB_ISSUE_DEPT WHERE ISSUE_DEPTID = :ID",
                    new { ID = deptAnswer.ISSUE_DEPTID }, transaction);

                if (newFiles != null && newFiles.Any())
                {
                    await AddIssueFilesAsync(issueId, deptAnswer.ISSUE_DEPTID, "ANSWER", newFiles, deptAnswer.ANSWER_USERID, transaction);
                }

                var pendingCount = await _dbConnection.ExecuteScalarAsync<int>(
                    $"SELECT COUNT(*) FROM TB_ISSUE_DEPT WHERE ISSUEID = :ISSUEID AND USEYN = 'Y' AND ANSWER_STATUS != '{ANSWER_DONE}'",
                    new { ISSUEID = issueId }, transaction);

                var issueRow = await _dbConnection.QueryFirstAsync(
                    "SELECT TITLE, CONTENTS_HTML, PROC_STATUS FROM TB_ISSUE_INFO WHERE ISSUEID = :ID",
                    new { ID = issueId }, transaction);

                string currentProcStatus = issueRow.PROC_STATUS;
                var newProcStatus = pendingCount == 0 ? STATUS_ALL_ANSWERED : STATUS_ANSWERING;

                if (currentProcStatus != STATUS_CLOSED && currentProcStatus != newProcStatus)
                {
                    await _dbConnection.ExecuteAsync(
                        "UPDATE TB_ISSUE_INFO SET PROC_STATUS = :ProcStatus, UPDATE_DATE = SYSDATE, UPDATE_USERID = :UserId WHERE ISSUEID = :IssueId",
                        new { ProcStatus = newProcStatus, UserId = deptAnswer.ANSWER_USERID, IssueId = issueId },
                        transaction);

                    await CreateIssueHistoryAsync(issueId, issueRow.TITLE, issueRow.CONTENTS_HTML, newProcStatus, "답변등록", deptAnswer.ANSWER_USERID, transaction);
                }

                transaction.Commit();
                return true;
            }
            catch (Exception ex)
            {
                transaction.Rollback();
                _logger.LogError(ex, "Error submitting dept answer for IssueDeptId {IssueDeptId}.", deptAnswer.ISSUE_DEPTID);
                throw;
            }
        }

        public async Task<bool> CloseIssueAsync(int issueId, string closeUserId, string? closeRemark)
        {
            using var transaction = _dbConnection.BeginTransaction();
            try
            {
                var issueRow = await _dbConnection.QueryFirstOrDefaultAsync(
                    "SELECT TITLE, CONTENTS_HTML, PROC_STATUS FROM TB_ISSUE_INFO WHERE ISSUEID = :ID AND USEYN = 'Y'",
                    new { ID = issueId }, transaction);

                if (issueRow == null)
                {
                    transaction.Rollback();
                    return false;
                }

                string currentProcStatus = issueRow.PROC_STATUS;
                if (currentProcStatus != STATUS_ALL_ANSWERED)
                {
                    // 모든 담당부서가 답변을 완료해야 종결 가능
                    transaction.Rollback();
                    return false;
                }

                await _dbConnection.ExecuteAsync(@"
                    UPDATE TB_ISSUE_INFO SET
                        PROC_STATUS = :ProcStatus,
                        CLOSE_DATE = SYSDATE,
                        CLOSE_USERID = :CloseUserId,
                        CLOSE_REMARK = :CloseRemark,
                        UPDATE_DATE = SYSDATE,
                        UPDATE_USERID = :CloseUserId
                    WHERE ISSUEID = :IssueId",
                    new { ProcStatus = STATUS_CLOSED, CloseUserId = closeUserId, CloseRemark = closeRemark, IssueId = issueId },
                    transaction);

                await CreateIssueHistoryAsync(issueId, issueRow.TITLE, issueRow.CONTENTS_HTML, STATUS_CLOSED, "종결처리", closeUserId, transaction);

                transaction.Commit();
                return true;
            }
            catch (Exception ex)
            {
                transaction.Rollback();
                _logger.LogError(ex, "Error closing issue {IssueId}.", issueId);
                throw;
            }
        }

        public async Task<bool> DeleteIssueInfoAsync(int id, string userId)
        {
            var sql = "UPDATE TB_ISSUE_INFO SET USEYN = 'N', UPDATE_DATE = SYSDATE, UPDATE_USERID = :UserId WHERE ISSUEID = :Id";
            var rows = await _dbConnection.ExecuteAsync(sql, new { UserId = userId, Id = id });
            return rows > 0;
        }

        public async Task<IssueFile?> GetIssueFileByIdAsync(int fileId)
        {
            var sql = "SELECT * FROM TB_ISSUE_FILE WHERE FILEID = :FILEID";
            return await _dbConnection.QueryFirstOrDefaultAsync<IssueFile>(sql, new { FILEID = fileId });
        }

        private async Task CreateIssueHistoryAsync(int issueId, string title, string? contentsHtml, string? procStatus, string historyReason, string userId, IDbTransaction transaction)
        {
            var sql = @"
                INSERT INTO TB_ISSUE_HIST (HISTORYID, ISSUEID, TITLE, CONTENTS_HTML, PROC_STATUS, HISTORY_REASON, USEYN, REG_DATE, REG_USERID)
                VALUES (SEQ_TB_ISSUE_HIST.NEXTVAL, :IssueId, :Title, :ContentsHtml, :ProcStatus, :HistoryReason, 'Y', SYSDATE, :RegUserId)";
            await _dbConnection.ExecuteAsync(sql, new
            {
                IssueId = issueId,
                Title = title,
                ContentsHtml = contentsHtml,
                ProcStatus = procStatus,
                HistoryReason = historyReason,
                RegUserId = userId
            }, transaction);
        }

        private async Task AddIssueFilesAsync(int issueId, int? issueDeptId, string fileType, IEnumerable<IFormFile> files, string userId, IDbTransaction transaction)
        {
            foreach (var file in files)
            {
                if (file.Length <= 0) continue;

                var fileExtension = Path.GetExtension(file.FileName);
                var uniqueFileName = $"{Guid.NewGuid()}{fileExtension}";
                var filePath = Path.Combine("uploads", "issue", uniqueFileName);
                var absolutePath = Path.Combine(_hostingEnvironment.WebRootPath, filePath);

                using (var stream = new FileStream(absolutePath, FileMode.Create))
                {
                    await file.CopyToAsync(stream);
                }

                var sql = @"
                    INSERT INTO TB_ISSUE_FILE (FILEID, ISSUEID, ISSUE_DEPTID, FILE_TYPE, UPLOAD_FILENAME, REAL_FILENAME, FILEPATH, USEYN, REG_DATE, REG_USERID)
                    VALUES (SEQ_TB_ISSUE_FILE.NEXTVAL, :IssueId, :IssueDeptId, :FileType, :UploadFileName, :RealFileName, :FilePath, 'Y', SYSDATE, :RegUserId)";

                await _dbConnection.ExecuteAsync(sql, new
                {
                    IssueId = issueId,
                    IssueDeptId = issueDeptId,
                    FileType = fileType,
                    UploadFileName = uniqueFileName,
                    RealFileName = file.FileName,
                    FilePath = filePath,
                    RegUserId = userId
                }, transaction);
            }
        }

        private async Task DeleteIssueFilesAsync(IEnumerable<int> fileIds, IDbTransaction transaction)
        {
            var sql = "UPDATE TB_ISSUE_FILE SET USEYN = 'N' WHERE FILEID = :FileId";
            foreach (var fileId in fileIds)
            {
                await _dbConnection.ExecuteAsync(sql, new { FileId = fileId }, transaction);
            }
        }
    }
}
