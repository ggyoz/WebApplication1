using CSR.Models;
using Dapper;
using Dapper.Oracle;
using System.Data;

namespace CSR.Services
{
    // 안건 (TB_AGENDAS). 쿼리 원본: QMS_ORACLE_DB/Meeting/meetings.sql
    // DISCUSSION / RESULT 는 CLOB 이라 4000byte 를 넘는 값도 들어가도록 OracleMappingType.Clob 으로 바인딩한다.
    public class AgendaService
    {
        private readonly IDbConnection _connection;
        private readonly bool _cascadeDeleteInstructions;

        public AgendaService(IDbConnection connection, IConfiguration configuration)
        {
            _connection = connection;
            // 설정이 없으면 true (안건 삭제 시 하위 지시사항도 삭제)
            _cascadeDeleteInstructions = configuration.GetValue("Meeting:CascadeDeleteInstructions", true);
        }

        // 참석자명은 TB_USER_INFO 조인으로 붙인다 (사용자 정보가 없으면 null)
        private const string SelectFrom = @"
                SELECT a.AGENDA_ID                       AS AgendaId,
                       a.MEETING_ID                      AS MeetingId,
                       a.AUTHOR_ID                       AS AuthorId,
                       u.USERNAME                        AS AuthorName,
                       a.CONTENT                         AS Content,
                       a.DISCUSSION                      AS Discussion,
                       a.RESULT                          AS Result,
                       TO_CHAR(a.REG_DATE, 'YYYY-MM-DD') AS RegDate,
                       a.REG_USERID                      AS RegUserId
                FROM   TB_AGENDAS a
                LEFT JOIN TB_USER_INFO u ON u.USERID = a.AUTHOR_ID";

        // 특정 회의의 안건 목록 - meetings.sql 5번
        public async Task<IEnumerable<Agenda>> GetAgendasByMeetingIdAsync(long meetingId)
        {
            var sql = $@"
                {SelectFrom}
                WHERE  a.MEETING_ID = :MeetingId
                AND    a.USEYN = 'Y'
                ORDER BY a.AGENDA_ID";

            return await _connection.QueryAsync<Agenda>(sql, new { MeetingId = meetingId });
        }

        // 안건 1건 (등록/수정 후 응답용)
        public async Task<Agenda?> GetAgendaByIdAsync(long agendaId)
        {
            var sql = $@"
                {SelectFrom}
                WHERE  a.AGENDA_ID = :AgendaId
                AND    a.USEYN = 'Y'";

            return await _connection.QueryFirstOrDefaultAsync<Agenda>(sql, new { AgendaId = agendaId });
        }

        // 안건 추가 - meetings.sql 6번 (첨부파일은 별도 API에서 처리)
        // RETURNING INTO 대신 시퀀스 번호를 먼저 받아 INSERT 한다.
        public async Task<long> CreateAgendaAsync(long meetingId, string authorId, string content, string regUserId)
        {
            var agendaId = await _connection.ExecuteScalarAsync<long>("SELECT SEQ_AGENDAS.NEXTVAL FROM DUAL");

            var sql = @"
                INSERT INTO TB_AGENDAS (AGENDA_ID, MEETING_ID, AUTHOR_ID, CONTENT, REG_USERID)
                VALUES (:AgendaId, :MeetingId, :AuthorId, :Content, :RegUserId)";

            await _connection.ExecuteAsync(sql, new
            {
                AgendaId = agendaId,
                MeetingId = meetingId,
                AuthorId = authorId,
                Content = content,
                RegUserId = regUserId
            });

            return agendaId;
        }

        // 안건 내용 + 논의내용/결과 수정 - meetings.sql 7번에 CONTENT 추가, 삭제된 안건은 제외
        // 반환: 수정된 행 수 (0 이면 없거나 삭제된 안건)
        public async Task<int> UpdateAgendaAsync(long agendaId, string content, string? discussion, string? result, string updateUserId)
        {
            var sql = @"
                UPDATE TB_AGENDAS
                SET    CONTENT       = :Content,
                       DISCUSSION    = :Discussion,
                       RESULT        = :Result,
                       UPDATE_DATE   = SYSDATE,
                       UPDATE_USERID = :UpdateUserId
                WHERE  AGENDA_ID = :AgendaId
                AND    USEYN = 'Y'";

            var parameters = new OracleDynamicParameters();
            parameters.Add("Content", content);
            parameters.Add("Discussion", discussion, OracleMappingType.Clob);
            parameters.Add("Result", result, OracleMappingType.Clob);
            parameters.Add("UpdateUserId", updateUserId);
            parameters.Add("AgendaId", agendaId);

            return await _connection.ExecuteAsync(sql, parameters);
        }

        // 안건 삭제 (논리삭제)
        //   하위 지시사항도 같이 USEYN = 'N' 처리할지는 appsettings 의 Meeting:CascadeDeleteInstructions 로 정한다 (기본 true).
        //   하위 처리 규칙을 바꿀 때는 DeleteChildrenAsync 만 고치면 된다. 첨부파일은 현재 건드리지 않는다.
        // 반환: 삭제된 안건 행 수 (0 이면 없거나 이미 삭제된 안건 → 하위 처리도 하지 않음)
        public async Task<int> DeleteAgendaAsync(long agendaId, string updateUserId)
        {
            var sql = @"
                UPDATE TB_AGENDAS
                SET    USEYN         = 'N',
                       UPDATE_DATE   = SYSDATE,
                       UPDATE_USERID = :UpdateUserId
                WHERE  AGENDA_ID = :AgendaId
                AND    USEYN = 'Y'";

            using var transaction = _connection.BeginTransaction();
            try
            {
                var affected = await _connection.ExecuteAsync(sql, new { AgendaId = agendaId, UpdateUserId = updateUserId }, transaction);
                if (affected > 0)
                {
                    await DeleteChildrenAsync(agendaId, updateUserId, transaction);
                }

                transaction.Commit();
                return affected;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        // 안건 삭제 시 하위 데이터 처리 (안건 UPDATE 와 같은 트랜잭션)
        private async Task DeleteChildrenAsync(long agendaId, string updateUserId, IDbTransaction transaction)
        {
            // 하위 지시사항 논리삭제 (보고상태와 상관없이 전부, 종결 건 포함)
            if (_cascadeDeleteInstructions)
            {
                var sql = @"
                    UPDATE TB_INSTRUCTIONS
                    SET    USEYN         = 'N',
                           UPDATE_DATE   = SYSDATE,
                           UPDATE_USERID = :UpdateUserId
                    WHERE  AGENDA_ID = :AgendaId
                    AND    USEYN = 'Y'";

                await _connection.ExecuteAsync(sql, new { AgendaId = agendaId, UpdateUserId = updateUserId }, transaction);
            }
        }
    }
}
