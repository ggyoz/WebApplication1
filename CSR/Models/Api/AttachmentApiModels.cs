namespace CSR.Models.Api
{
    // 외부 API(안건 첨부파일)의 응답 모델. Swagger 문서의 스키마로도 사용된다.
    // 서버 저장 경로가 드러나지 않도록 SAVE_NAME, FILE_PATH 는 넣지 않는다.

    /// <summary>첨부파일 1건</summary>
    public class ApiAttachmentItem
    {
        /// <summary>첨부파일 ID (다운로드/삭제 API에 사용)</summary>
        /// <example>1</example>
        public long AttachmentId { get; set; }

        /// <summary>안건 ID</summary>
        /// <example>3</example>
        public long AgendaId { get; set; }

        /// <summary>원본 파일명</summary>
        /// <example>회의자료.pdf</example>
        public string? FileName { get; set; }

        /// <summary>확장자 (소문자, 점 없이)</summary>
        /// <example>pdf</example>
        public string? FileExt { get; set; }

        /// <summary>파일 크기 (byte)</summary>
        /// <example>102400</example>
        public long? FileSize { get; set; }

        /// <summary>Content-Type</summary>
        /// <example>application/pdf</example>
        public string? ContentType { get; set; }

        /// <summary>등록일 (YYYY-MM-DD)</summary>
        /// <example>2026-11-14</example>
        public string? RegDate { get; set; }

        /// <summary>등록자 ID (삭제는 등록자 본인만 가능)</summary>
        /// <example>admin</example>
        public string? RegUserId { get; set; }

        internal static ApiAttachmentItem From(AgendaAttachment a) => new()
        {
            AttachmentId = a.AttachmentId,
            AgendaId = a.AgendaId,
            FileName = a.FileName,
            FileExt = a.FileExt,
            FileSize = a.FileSize,
            ContentType = a.ContentType,
            RegDate = a.RegDate,
            RegUserId = a.RegUserId
        };
    }
}
