using System.ComponentModel.DataAnnotations;

namespace CSR.Models.Api
{
    // 외부 API(AgendaApi)의 요청/응답 모델. Swagger 문서의 스키마로도 사용된다.

    /// <summary>안건 1건</summary>
    public class ApiAgendaItem
    {
        /// <summary>안건 ID</summary>
        /// <example>1</example>
        public long AgendaId { get; set; }

        /// <summary>회의 ID</summary>
        /// <example>1</example>
        public long MeetingId { get; set; }

        /// <summary>안건을 올린 참석자 ID</summary>
        public string? AuthorId { get; set; }

        /// <summary>참석자명 (사용자 정보가 없으면 null)</summary>
        public string? AuthorName { get; set; }

        /// <summary>안건 내용</summary>
        /// <example>4분기 품질 목표 점검</example>
        public string? Content { get; set; }

        /// <summary>논의내용 (기록 전이면 null)</summary>
        public string? Discussion { get; set; }

        /// <summary>결과 (기록 전이면 null)</summary>
        public string? Result { get; set; }

        /// <summary>등록일 (YYYY-MM-DD)</summary>
        /// <example>2026-11-12</example>
        public string? RegDate { get; set; }

        /// <summary>등록자 ID</summary>
        public string? RegUserId { get; set; }

        /// <summary>첨부파일 목록 (사용 중인 것만, 없으면 빈 배열)</summary>
        public List<ApiAttachmentItem> Attachments { get; set; } = new();

        /// <summary>지시사항 목록 (사용 중인 것만 등록순, 없으면 빈 배열)</summary>
        public List<ApiInstructionItem> Instructions { get; set; } = new();
    }

    /// <summary>안건 추가 요청</summary>
    public class ApiAgendaCreateRequest
    {
        /// <summary>회의 ID</summary>
        /// <example>1</example>
        [Required(ErrorMessage = "회의 ID를 입력해주세요.")]
        public long? MeetingId { get; set; }

        /// <summary>안건을 올린 참석자 ID (선택). 비우면 로그인한 사용자(토큰)가 참석자가 된다. 지정하면 사용 중인 사용자여야 한다.</summary>
        public string? AuthorId { get; set; }

        /// <summary>안건 내용 (최대 1000byte, 한글 약 333자)</summary>
        /// <example>4분기 품질 목표 점검</example>
        [Required(ErrorMessage = "안건 내용을 입력해주세요.")]
        public string? Content { get; set; }
    }

    /// <summary>안건 수정 요청 (보낸 값으로 통째로 바뀐다. 논의내용/결과를 null 또는 빈 값으로 보내면 지워진다)</summary>
    public class ApiAgendaUpdateRequest
    {
        /// <summary>안건 내용 (최대 1000byte, 한글 약 333자)</summary>
        /// <example>4분기 품질 목표 점검</example>
        [Required(ErrorMessage = "안건 내용을 입력해주세요.")]
        public string? Content { get; set; }

        /// <summary>논의내용 (길이 제한 없음)</summary>
        /// <example>불량률 목표 대비 0.3%p 초과</example>
        public string? Discussion { get; set; }

        /// <summary>결과 (길이 제한 없음)</summary>
        /// <example>12월까지 개선안 보고</example>
        public string? Result { get; set; }
    }
}
