namespace CSR.Models
{
    // 안건 (TB_AGENDAS). 회의 1 : 안건 N
    public class Agenda
    {
        public long AgendaId { get; set; }
        public long MeetingId { get; set; }
        public string? AuthorId { get; set; }    // 안건을 올린 참석자 ID
        public string? AuthorName { get; set; }  // TB_USER_INFO.USERNAME (조회 시 조인)
        public string? Content { get; set; }     // 안건 내용 (VARCHAR2(1000))
        public string? Discussion { get; set; }  // 논의내용 (CLOB)
        public string? Result { get; set; }      // 결과 (CLOB)
        public string? RegDate { get; set; }     // 'YYYY-MM-DD'
        public string? RegUserId { get; set; }
    }
}
