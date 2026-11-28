namespace CSR.Models
{
    // 회의 (TB_MEETINGS). 목록 조회 시 AgendaCount, 주관자명(OrganizerName)이 함께 채워진다.
    public class Meeting
    {
        public long MeetingId { get; set; }
        public string? Title { get; set; }
        public string? OrganizerId { get; set; }
        public string? OrganizerName { get; set; }  // TB_USER_INFO.USERNAME (조회 시 조인)
        public string? MeetingDate { get; set; }    // 'YYYY-MM-DD HH24:MI'
        public string? Location { get; set; }
        public int AgendaCount { get; set; }        // 목록 조회에서만 사용 (사용 중인 안건 수)
    }
}
