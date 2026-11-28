namespace CSR.Models
{
    // 지시사항 (TB_INSTRUCTIONS). 안건 1 : 지시사항 N (안건과 무관한 지시사항은 AgendaId = null)
    public class Instruction
    {
        public long InstructionId { get; set; }
        public long? AgendaId { get; set; }
        public string? Title { get; set; }
        public string? Detail { get; set; }            // CLOB
        public string? OrderedDate { get; set; }       // 'YYYY-MM-DD'
        public string? Department { get; set; }
        public string? AssigneeId { get; set; }
        public string? AssigneeName { get; set; }      // TB_USER_INFO 조인
        public string? ReportStatus { get; set; }      // 공통코드 '지시사항 상태코드'(PARENTID 222)의 CODE (INST01~INST05)
        public string? ReportStatusName { get; set; }  // TB_COMM_CODE 조인
        public string? ReportedDate { get; set; }      // 'YYYY-MM-DD HH24:MI'
        public string? ClosedDate { get; set; }        // 'YYYY-MM-DD HH24:MI'
        public int SecurityLevel { get; set; }         // 1~5, 1이 최상위
        public string? RegDate { get; set; }           // 'YYYY-MM-DD'
        public string? RegUserId { get; set; }         // 지시자 (종결 권한자)
        public string? RegUserName { get; set; }       // TB_USER_INFO 조인
    }
}
