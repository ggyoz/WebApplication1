using System.ComponentModel.DataAnnotations;

namespace CSR.Models.Api
{
    // 외부 API(MeetingApi)의 요청/응답 모델. Swagger 문서의 스키마로도 사용된다.

    /// <summary>회의 개설 요청</summary>
    public class ApiMeetingCreateRequest
    {
        /// <summary>회의명 (최대 200byte, 한글 약 66자)</summary>
        /// <example>11월 정기 임원 회의</example>
        [Required(ErrorMessage = "회의명을 입력해주세요.")]
        public string? Title { get; set; }

        /// <summary>회의일시 (예: 2026-11-12T10:00:00)</summary>
        /// <example>2026-11-12T10:00:00</example>
        [Required(ErrorMessage = "회의일시를 입력해주세요.")]
        public DateTime? MeetingDate { get; set; }

        /// <summary>장소 (선택, 최대 200byte)</summary>
        /// <example>본사 3층 대회의실</example>
        public string? Location { get; set; }

        /// <summary>주관자 ID (선택). 비우면 로그인한 사용자(토큰)가 주관자가 된다.</summary>
        public string? OrganizerId { get; set; }
    }

    /// <summary>회의 목록 1건</summary>
    public class ApiMeetingListItem
    {
        /// <summary>회의 ID</summary>
        /// <example>1</example>
        public long MeetingId { get; set; }

        /// <summary>회의명</summary>
        /// <example>11월 정기 임원 회의</example>
        public string? Title { get; set; }

        /// <summary>주관자 ID</summary>
        public string? OrganizerId { get; set; }

        /// <summary>주관자명 (사용자 정보가 없으면 null)</summary>
        public string? OrganizerName { get; set; }

        /// <summary>회의일시 (YYYY-MM-DD HH24:MI)</summary>
        /// <example>2026-11-12 10:00</example>
        public string? MeetingDate { get; set; }

        /// <summary>장소</summary>
        /// <example>본사 3층 대회의실</example>
        public string? Location { get; set; }

        /// <summary>안건 수 (사용 중인 안건만)</summary>
        /// <example>3</example>
        public int AgendaCount { get; set; }
    }

    /// <summary>회의 상세</summary>
    public class ApiMeetingDetail
    {
        /// <summary>회의 ID</summary>
        /// <example>1</example>
        public long MeetingId { get; set; }

        /// <summary>회의명</summary>
        /// <example>11월 정기 임원 회의</example>
        public string? Title { get; set; }

        /// <summary>주관자 ID</summary>
        public string? OrganizerId { get; set; }

        /// <summary>주관자명 (사용자 정보가 없으면 null)</summary>
        public string? OrganizerName { get; set; }

        /// <summary>회의일시 (YYYY-MM-DD HH24:MI)</summary>
        /// <example>2026-11-12 10:00</example>
        public string? MeetingDate { get; set; }

        /// <summary>장소</summary>
        /// <example>본사 3층 대회의실</example>
        public string? Location { get; set; }
    }
}
