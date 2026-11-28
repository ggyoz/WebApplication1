namespace CSR.Models
{
    // 안건 첨부파일 (TB_AGENDA_ATTACHMENTS). 안건 1 : 첨부파일 N
    // SaveName / FilePath 는 서버 내부 저장 정보이므로 외부 API 응답에 넣지 않는다.
    public class AgendaAttachment
    {
        public long AttachmentId { get; set; }
        public long AgendaId { get; set; }
        public string? FileName { get; set; }     // 원본 파일명
        public string? SaveName { get; set; }     // 저장 파일명 ({Guid}.{확장자})
        public string? FilePath { get; set; }     // 저장 루트(EamsFileRoot) 기준 상대경로 (agendas\yyyy\MM\{Guid}.{확장자})
        public string? FileExt { get; set; }      // 소문자, 점 없이 (pdf)
        public long? FileSize { get; set; }       // byte
        public string? ContentType { get; set; }
        public string? RegDate { get; set; }      // 'YYYY-MM-DD'
        public string? RegUserId { get; set; }
    }
}
