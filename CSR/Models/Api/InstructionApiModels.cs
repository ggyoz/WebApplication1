using System.ComponentModel.DataAnnotations;

namespace CSR.Models.Api
{
    // 외부 API(InstructionApi)의 요청/응답 모델. Swagger 문서의 스키마로도 사용된다.

    /// <summary>지시사항 1건</summary>
    public class ApiInstructionItem
    {
        /// <summary>지시사항 ID</summary>
        /// <example>1</example>
        public long InstructionId { get; set; }

        /// <summary>안건 ID (안건과 무관한 지시사항이면 null)</summary>
        /// <example>3</example>
        public long? AgendaId { get; set; }

        /// <summary>지시내용(제목)</summary>
        /// <example>불량률 개선안 보고</example>
        public string? Title { get; set; }

        /// <summary>상세내용</summary>
        public string? Detail { get; set; }

        /// <summary>지시날짜 (YYYY-MM-DD)</summary>
        /// <example>2026-11-17</example>
        public string? OrderedDate { get; set; }

        /// <summary>담당부서</summary>
        /// <example>품질팀</example>
        public string? Department { get; set; }

        /// <summary>담당자 ID</summary>
        public string? AssigneeId { get; set; }

        /// <summary>담당자명 (사용자 정보가 없으면 null)</summary>
        public string? AssigneeName { get; set; }

        /// <summary>보고상태 코드 (INST01 대기 / INST02 진행중 / INST03 보고완료 / INST04 종결 / INST05 보류)</summary>
        /// <example>INST01</example>
        public string? ReportStatus { get; set; }

        /// <summary>보고상태명 (공통코드 '지시사항 상태코드')</summary>
        /// <example>대기</example>
        public string? ReportStatusName { get; set; }

        /// <summary>최종 보고일시 (YYYY-MM-DD HH24:MI, 없으면 null)</summary>
        public string? ReportedDate { get; set; }

        /// <summary>종결일시 (YYYY-MM-DD HH24:MI, 없으면 null)</summary>
        public string? ClosedDate { get; set; }

        /// <summary>보안등급 (1~5, 1이 최상위)</summary>
        /// <example>3</example>
        public int SecurityLevel { get; set; }

        /// <summary>등록일 (YYYY-MM-DD)</summary>
        /// <example>2026-11-17</example>
        public string? RegDate { get; set; }

        /// <summary>등록자(지시자) ID</summary>
        public string? RegUserId { get; set; }

        /// <summary>등록자(지시자)명</summary>
        public string? RegUserName { get; set; }

        internal static ApiInstructionItem From(Instruction i) => new()
        {
            InstructionId = i.InstructionId,
            AgendaId = i.AgendaId,
            Title = i.Title,
            Detail = i.Detail,
            OrderedDate = i.OrderedDate,
            Department = i.Department,
            AssigneeId = i.AssigneeId,
            AssigneeName = i.AssigneeName,
            ReportStatus = i.ReportStatus,
            ReportStatusName = i.ReportStatusName,
            ReportedDate = i.ReportedDate,
            ClosedDate = i.ClosedDate,
            SecurityLevel = i.SecurityLevel,
            RegDate = i.RegDate,
            RegUserId = i.RegUserId,
            RegUserName = i.RegUserName
        };
    }

    /// <summary>지시사항 등록 요청 (보고상태는 INST01 대기로 시작)</summary>
    public class ApiInstructionCreateRequest
    {
        /// <summary>안건 ID (선택). 비우면 안건과 무관한 지시사항이 된다.</summary>
        /// <example>3</example>
        public long? AgendaId { get; set; }

        /// <summary>지시내용(제목) (최대 200byte, 한글 약 66자)</summary>
        /// <example>불량률 개선안 보고</example>
        [Required(ErrorMessage = "지시내용을 입력해주세요.")]
        public string? Title { get; set; }

        /// <summary>상세내용 (선택, 길이 제한 없음)</summary>
        public string? Detail { get; set; }

        /// <summary>지시날짜 (선택, 예: 2026-11-17)</summary>
        /// <example>2026-11-17</example>
        public DateTime? OrderedDate { get; set; }

        /// <summary>담당부서 (선택, 최대 100byte)</summary>
        /// <example>품질팀</example>
        public string? Department { get; set; }

        /// <summary>담당자 ID (선택). 지정하면 사용 중인 사용자여야 한다.</summary>
        public string? AssigneeId { get; set; }

        /// <summary>보안등급 (1~5, 1이 최상위)</summary>
        /// <example>3</example>
        [Required(ErrorMessage = "보안등급을 입력해주세요.")]
        [Range(1, 5, ErrorMessage = "보안등급은 1~5 사이여야 합니다.")]
        public int? SecurityLevel { get; set; }
    }

    /// <summary>
    /// 지시사항 수정 요청 (보낸 값으로 통째로 바뀐다. 선택 항목을 null 로 보내면 지워진다).
    /// 안건 ID와 보고상태는 바뀌지 않는다.
    /// </summary>
    public class ApiInstructionUpdateRequest
    {
        /// <summary>지시내용(제목) (최대 200byte, 한글 약 66자)</summary>
        /// <example>불량률 개선안 보고</example>
        [Required(ErrorMessage = "지시내용을 입력해주세요.")]
        public string? Title { get; set; }

        /// <summary>상세내용 (길이 제한 없음)</summary>
        public string? Detail { get; set; }

        /// <summary>지시날짜 (예: 2026-11-17)</summary>
        /// <example>2026-11-17</example>
        public DateTime? OrderedDate { get; set; }

        /// <summary>담당부서 (최대 100byte)</summary>
        /// <example>품질팀</example>
        public string? Department { get; set; }

        /// <summary>담당자 ID. 지정하면 사용 중인 사용자여야 한다.</summary>
        public string? AssigneeId { get; set; }

        /// <summary>보안등급 (1~5, 1이 최상위)</summary>
        /// <example>3</example>
        [Required(ErrorMessage = "보안등급을 입력해주세요.")]
        [Range(1, 5, ErrorMessage = "보안등급은 1~5 사이여야 합니다.")]
        public int? SecurityLevel { get; set; }
    }
}
