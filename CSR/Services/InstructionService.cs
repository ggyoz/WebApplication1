using CSR.Models;
using Dapper;
using Dapper.Oracle;
using System.Data;

namespace CSR.Services
{
    // 지시사항 (TB_INSTRUCTIONS). 쿼리 원본: QMS_ORACLE_DB/Meeting/meetings.sql
    // REPORT_STATUS 에는 공통코드 '지시사항 상태코드'(TB_COMM_CODE.PARENTID = 222)의 CODE 값을 저장한다.
    // DETAIL 은 CLOB 이라 4000byte 를 넘는 값도 들어가도록 OracleMappingType.Clob 으로 바인딩한다.
    public class InstructionService
    {
        public const string StatusWaiting = "INST01";  // 대기
        public const string StatusClosed = "INST04";   // 종결

        private readonly IDbConnection _connection;

        public InstructionService(IDbConnection connection)
        {
            _connection = connection;
        }

        // 상태명(공통코드), 담당자명/지시자명(사용자) 조인
        private const string SelectFrom = @"
                SELECT i.INSTRUCTION_ID                            AS InstructionId,
                       i.AGENDA_ID                                 AS AgendaId,
                       i.TITLE                                     AS Title,
                       i.DETAIL                                    AS Detail,
                       TO_CHAR(i.ORDERED_DATE, 'YYYY-MM-DD')       AS OrderedDate,
                       i.DEPARTMENT                                AS Department,
                       i.ASSIGNEE_ID                               AS AssigneeId,
                       ua.USERNAME                                 AS AssigneeName,
                       i.REPORT_STATUS                             AS ReportStatus,
                       cc.CODENM                                   AS ReportStatusName,
                       TO_CHAR(i.REPORTED_DATE, 'YYYY-MM-DD HH24:MI') AS ReportedDate,
                       TO_CHAR(i.CLOSED_DATE, 'YYYY-MM-DD HH24:MI')   AS ClosedDate,
                       i.SECURITY_LEVEL                            AS SecurityLevel,
                       TO_CHAR(i.REG_DATE, 'YYYY-MM-DD')           AS RegDate,
                       i.REG_USERID                                AS RegUserId,
                       ur.USERNAME                                 AS RegUserName
                FROM   TB_INSTRUCTIONS i
                LEFT JOIN TB_COMM_CODE cc ON cc.PARENTID = 222
                                         AND cc.CODE = i.REPORT_STATUS
                LEFT JOIN TB_USER_INFO ua ON ua.USERID = i.ASSIGNEE_ID
                LEFT JOIN TB_USER_INFO ur ON ur.USERID = i.REG_USERID";

        // 안건 1건의 지시사항 목록
        public async Task<IEnumerable<Instruction>> GetByAgendaIdAsync(long agendaId)
        {
            var sql = $@"
                {SelectFrom}
                WHERE  i.AGENDA_ID = :AgendaId
                AND    i.USEYN = 'Y'
                ORDER BY i.INSTRUCTION_ID";

            return await _connection.QueryAsync<Instruction>(sql, new { AgendaId = agendaId });
        }

        // 여러 안건의 지시사항을 한 번에 (안건 목록 응답용, N+1 방지)
        // Oracle IN 목록은 1000개 제한이 있으므로 나눠서 조회한다.
        public async Task<List<Instruction>> GetByAgendaIdsAsync(IEnumerable<long> agendaIds)
        {
            var result = new List<Instruction>();
            foreach (var chunk in agendaIds.Distinct().Chunk(1000))
            {
                var sql = $@"
                    {SelectFrom}
                    WHERE  i.AGENDA_ID IN :AgendaIds
                    AND    i.USEYN = 'Y'
                    ORDER BY i.INSTRUCTION_ID";

                result.AddRange(await _connection.QueryAsync<Instruction>(sql, new { AgendaIds = chunk }));
            }
            return result;
        }

        // 지시사항 전체 조회 (검색 + 페이징). 11g 이므로 FETCH FIRST 대신 ROWNUM 으로 자른다. 최신 등록순.
        //   title       : 지시내용 부분일치 (대소문자 무시)
        //   assigneeName: 담당자명(TB_USER_INFO.USERNAME) 부분일치
        //   reportStatus: 보고상태 코드 일치 (INST01~INST05)
        //   securityLevel: 보안등급 일치
        public async Task<PagedResult<Instruction>> SearchAsync(string? title, string? assigneeName, string? reportStatus,
            int? securityLevel, int pageNumber, int pageSize)
        {
            var where = new List<string> { "i.USEYN = 'Y'" };
            var parameters = new DynamicParameters();

            if (!string.IsNullOrWhiteSpace(title))
            {
                where.Add("UPPER(i.TITLE) LIKE '%' || UPPER(:Title) || '%'");
                parameters.Add("Title", title.Trim());
            }
            if (!string.IsNullOrWhiteSpace(assigneeName))
            {
                where.Add("ua.USERNAME LIKE '%' || :AssigneeName || '%'");
                parameters.Add("AssigneeName", assigneeName.Trim());
            }
            if (!string.IsNullOrWhiteSpace(reportStatus))
            {
                where.Add("i.REPORT_STATUS = :ReportStatus");
                parameters.Add("ReportStatus", reportStatus.Trim().ToUpperInvariant());
            }
            if (securityLevel != null)
            {
                where.Add("i.SECURITY_LEVEL = :SecurityLevel");
                parameters.Add("SecurityLevel", securityLevel.Value);
            }

            var whereSql = "WHERE " + string.Join(" AND ", where);

            // 담당자명 조건 때문에 건수 조회에도 TB_USER_INFO 조인이 필요하다
            var countSql = $@"
                SELECT COUNT(*)
                FROM   TB_INSTRUCTIONS i
                LEFT JOIN TB_USER_INFO ua ON ua.USERID = i.ASSIGNEE_ID
                {whereSql}";

            var pageSql = $@"
                SELECT *
                FROM  (SELECT t.*, ROWNUM AS RN
                       FROM  ({SelectFrom}
                              {whereSql}
                              ORDER BY i.INSTRUCTION_ID DESC) t
                       WHERE  ROWNUM <= :EndRow)
                WHERE  RN > :StartRow";

            parameters.Add("StartRow", (pageNumber - 1) * pageSize);
            parameters.Add("EndRow", pageNumber * pageSize);

            var totalCount = await _connection.ExecuteScalarAsync<int>(countSql, parameters);
            var items = totalCount == 0
                ? new List<Instruction>()
                : (await _connection.QueryAsync<Instruction>(pageSql, parameters)).ToList();

            return new PagedResult<Instruction>(items, totalCount, pageNumber, pageSize);
        }

        // 지시사항 1건
        public async Task<Instruction?> GetByIdAsync(long instructionId)
        {
            var sql = $@"
                {SelectFrom}
                WHERE  i.INSTRUCTION_ID = :InstructionId
                AND    i.USEYN = 'Y'";

            return await _connection.QueryFirstOrDefaultAsync<Instruction>(sql, new { InstructionId = instructionId });
        }

        // 지시사항 등록 - meetings.sql 8번. 보고상태는 INST01(대기)로 시작한다.
        public async Task<long> CreateAsync(long? agendaId, string title, string? detail, DateTime? orderedDate,
            string? department, string? assigneeId, int securityLevel, string regUserId)
        {
            var instructionId = await _connection.ExecuteScalarAsync<long>("SELECT SEQ_INSTRUCTIONS.NEXTVAL FROM DUAL");

            var sql = @"
                INSERT INTO TB_INSTRUCTIONS
                  (INSTRUCTION_ID, AGENDA_ID, TITLE, DETAIL, ORDERED_DATE, DEPARTMENT, ASSIGNEE_ID,
                   REPORT_STATUS, SECURITY_LEVEL, REG_USERID)
                VALUES
                  (:InstructionId, :AgendaId, :Title, :Detail, :OrderedDate, :Department, :AssigneeId,
                   :ReportStatus, :SecurityLevel, :RegUserId)";

            var parameters = new OracleDynamicParameters();
            parameters.Add("InstructionId", instructionId);
            parameters.Add("AgendaId", agendaId);
            parameters.Add("Title", title);
            parameters.Add("Detail", detail, OracleMappingType.Clob);
            parameters.Add("OrderedDate", orderedDate, OracleMappingType.Date);
            parameters.Add("Department", department);
            parameters.Add("AssigneeId", assigneeId);
            parameters.Add("ReportStatus", StatusWaiting);
            parameters.Add("SecurityLevel", securityLevel);
            parameters.Add("RegUserId", regUserId);

            await _connection.ExecuteAsync(sql, parameters);
            return instructionId;
        }

        // 지시사항 수정. 종결(INST04)된 건은 WHERE 조건으로 막는다.
        // 반환: 수정된 행 수 (0 이면 없음/삭제됨 또는 종결됨 → 호출 측에서 구분)
        public async Task<int> UpdateAsync(long instructionId, string title, string? detail, DateTime? orderedDate,
            string? department, string? assigneeId, int securityLevel, string updateUserId)
        {
            var sql = @"
                UPDATE TB_INSTRUCTIONS
                SET    TITLE          = :Title,
                       DETAIL         = :Detail,
                       ORDERED_DATE   = :OrderedDate,
                       DEPARTMENT     = :Department,
                       ASSIGNEE_ID    = :AssigneeId,
                       SECURITY_LEVEL = :SecurityLevel,
                       UPDATE_DATE    = SYSDATE,
                       UPDATE_USERID  = :UpdateUserId
                WHERE  INSTRUCTION_ID = :InstructionId
                AND    USEYN = 'Y'
                AND    REPORT_STATUS <> 'INST04'";

            var parameters = new OracleDynamicParameters();
            parameters.Add("Title", title);
            parameters.Add("Detail", detail, OracleMappingType.Clob);
            parameters.Add("OrderedDate", orderedDate, OracleMappingType.Date);
            parameters.Add("Department", department);
            parameters.Add("AssigneeId", assigneeId);
            parameters.Add("SecurityLevel", securityLevel);
            parameters.Add("UpdateUserId", updateUserId);
            parameters.Add("InstructionId", instructionId);

            return await _connection.ExecuteAsync(sql, parameters);
        }

        // 지시사항 삭제 (논리삭제). 반환: 삭제된 행 수 (0 이면 없거나 이미 삭제됨)
        public async Task<int> DeleteAsync(long instructionId, string updateUserId)
        {
            var sql = @"
                UPDATE TB_INSTRUCTIONS
                SET    USEYN         = 'N',
                       UPDATE_DATE   = SYSDATE,
                       UPDATE_USERID = :UpdateUserId
                WHERE  INSTRUCTION_ID = :InstructionId
                AND    USEYN = 'Y'";

            return await _connection.ExecuteAsync(sql, new { InstructionId = instructionId, UpdateUserId = updateUserId });
        }

        // 사용 중인 지시사항의 현재 보고상태 (없거나 삭제됐으면 null) - 수정 실패 원인 구분용
        public async Task<string?> GetStatusAsync(long instructionId)
        {
            var sql = @"
                SELECT REPORT_STATUS
                FROM   TB_INSTRUCTIONS
                WHERE  INSTRUCTION_ID = :InstructionId
                AND    USEYN = 'Y'";

            return await _connection.QueryFirstOrDefaultAsync<string>(sql, new { InstructionId = instructionId });
        }
    }
}
