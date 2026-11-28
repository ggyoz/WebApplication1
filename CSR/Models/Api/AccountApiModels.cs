using System.ComponentModel.DataAnnotations;

namespace CSR.Models.Api
{
    // 외부 API(AccountApi)의 요청/응답 모델. Swagger 문서의 스키마로도 사용된다.

    /// <summary>로그인 요청</summary>
    public class LoginRequest
    {
        /// <summary>사용자 ID</summary>
        /// <example>user01</example>
        [Required(ErrorMessage = "사용자 ID를 입력해주세요.")]
        public string? UserId { get; set; }

        /// <summary>비밀번호</summary>
        /// <example>password</example>
        [Required(ErrorMessage = "비밀번호를 입력해주세요.")]
        public string? Password { get; set; }
    }

    /// <summary>로그인 성공 응답</summary>
    public class LoginResponse
    {
        /// <summary>항상 true</summary>
        public bool Success { get; set; } = true;

        /// <summary>JWT 액세스 토큰. 이후 요청의 Authorization: Bearer {token} 헤더에 사용</summary>
        public string Token { get; set; } = string.Empty;

        /// <summary>토큰 만료 시각 (UTC)</summary>
        public DateTime ExpiresAt { get; set; }

        /// <summary>로그인한 사용자 정보</summary>
        public ApiUserInfo User { get; set; } = new();
    }

    /// <summary>사용자 정보</summary>
    public class ApiUserInfo
    {
        /// <summary>사용자 ID</summary>
        public string? UserId { get; set; }

        /// <summary>사용자명</summary>
        public string? UserName { get; set; }

        /// <summary>사용자 권한 (R1: 일반, R2: 팀장, R3: 관리자, R4: 슈퍼관리자)</summary>
        public string? UserDiv { get; set; }

        /// <summary>법인코드</summary>
        public string? CorCd { get; set; }

        /// <summary>부서코드</summary>
        public string? DeptCd { get; set; }

        /// <summary>사무실코드</summary>
        public string? OfficeCd { get; set; }

        /// <summary>팀코드</summary>
        public string? TeamCd { get; set; }
    }

    /// <summary>실패 응답</summary>
    public class ApiErrorResponse
    {
        /// <summary>항상 false</summary>
        public bool Success { get; set; }

        /// <summary>오류 메시지</summary>
        public string Message { get; set; } = string.Empty;
    }
}
