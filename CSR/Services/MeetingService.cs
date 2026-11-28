using CSR.Models;
using Dapper;
using System.Data;

namespace CSR.Services
{
    // 회의록 (TB_MEETINGS / TB_AGENDAS / TB_INSTRUCTIONS / TB_AGENDA_ATTACHMENTS)
    // 쿼리 원본: QMS_ORACLE_DB/Meeting/meetings.sql
    public class MeetingService
    {
        private readonly IDbConnection _connection;

        public MeetingService(IDbConnection connection)
        {
            _connection = connection;
        }

        // 회의 목록 (안건 수 포함, 회의일시 최신순) - meetings.sql 3번
        public async Task<IEnumerable<Meeting>> GetMeetingsAsync()
        {
            var sql = @"
                SELECT m.MEETING_ID                                  AS MeetingId,
                       m.TITLE                                       AS Title,
                       m.ORGANIZER_ID                                AS OrganizerId,
                       u.USERNAME                                    AS OrganizerName,
                       TO_CHAR(m.MEETING_DATE, 'YYYY-MM-DD HH24:MI') AS MeetingDate,
                       m.LOCATION                                    AS Location,
                       COUNT(a.AGENDA_ID)                            AS AgendaCount
                FROM   TB_MEETINGS m
                LEFT JOIN TB_USER_INFO u ON u.USERID = m.ORGANIZER_ID
                LEFT JOIN TB_AGENDAS a   ON a.MEETING_ID = m.MEETING_ID
                                        AND a.USEYN = 'Y'
                WHERE  m.USEYN = 'Y'
                GROUP BY m.MEETING_ID, m.TITLE, m.ORGANIZER_ID, u.USERNAME, m.MEETING_DATE, m.LOCATION
                ORDER BY m.MEETING_DATE DESC, m.MEETING_ID DESC";

            return await _connection.QueryAsync<Meeting>(sql);
        }

        // 회의 상세 - meetings.sql 4번
        public async Task<Meeting?> GetMeetingByIdAsync(long meetingId)
        {
            var sql = @"
                SELECT m.MEETING_ID                                  AS MeetingId,
                       m.TITLE                                       AS Title,
                       m.ORGANIZER_ID                                AS OrganizerId,
                       u.USERNAME                                    AS OrganizerName,
                       TO_CHAR(m.MEETING_DATE, 'YYYY-MM-DD HH24:MI') AS MeetingDate,
                       m.LOCATION                                    AS Location
                FROM   TB_MEETINGS m
                LEFT JOIN TB_USER_INFO u ON u.USERID = m.ORGANIZER_ID
                WHERE  m.MEETING_ID = :MeetingId
                AND    m.USEYN = 'Y'";

            return await _connection.QueryFirstOrDefaultAsync<Meeting>(sql, new { MeetingId = meetingId });
        }

        // 회의 개설 - meetings.sql 2번. 시퀀스 번호를 먼저 받아 INSERT 하고 생성된 MEETING_ID 를 돌려준다.
        // REG_DATE, USEYN 은 테이블 DEFAULT(SYSDATE, 'Y') 사용
        public async Task<long> CreateMeetingAsync(string title, string organizerId, DateTime meetingDate, string? location, string regUserId)
        {
            var meetingId = await _connection.ExecuteScalarAsync<long>("SELECT SEQ_MEETINGS.NEXTVAL FROM DUAL");

            var sql = @"
                INSERT INTO TB_MEETINGS (MEETING_ID, TITLE, ORGANIZER_ID, MEETING_DATE, LOCATION, REG_USERID)
                VALUES (:MeetingId, :Title, :OrganizerId, :MeetingDate, :Location, :RegUserId)";

            await _connection.ExecuteAsync(sql, new
            {
                MeetingId = meetingId,
                Title = title,
                OrganizerId = organizerId,
                MeetingDate = meetingDate,
                Location = location,
                RegUserId = regUserId
            });

            return meetingId;
        }
    }
}
