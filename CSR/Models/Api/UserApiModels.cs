namespace CSR.Models.Api
{
    // 외부 API(UserApi)의 응답 모델. Swagger 문서의 스키마로도 사용된다.
    // User 모델을 그대로 내보내면 UserPwd 등 내부 필드까지 직렬화되므로 필요한 항목만 둔다.

    /// <summary>사용자 검색 결과 1건</summary>
    public class ApiUserSearchItem
    {
        /// <summary>사용자 ID</summary>
        public string? UserId { get; set; }

        /// <summary>사용자명</summary>
        public string? UserName { get; set; }

        /// <summary>사번</summary>
        public string? EmpNo { get; set; }

        /// <summary>사용자 권한 (R1: 일반, R2: 팀장, R3: 관리자, R4: 슈퍼관리자)</summary>
        public string? UserDiv { get; set; }

        /// <summary>법인코드</summary>
        public string? CorCd { get; set; }

        /// <summary>법인명</summary>
        public string? CorpName { get; set; }

        /// <summary>부서코드</summary>
        public string? DeptCd { get; set; }

        /// <summary>부서명</summary>
        public string? DeptName { get; set; }

        /// <summary>사무실코드</summary>
        public string? OfficeCd { get; set; }

        /// <summary>사무실명</summary>
        public string? OfficeName { get; set; }

        /// <summary>팀코드</summary>
        public string? TeamCd { get; set; }

        /// <summary>팀명</summary>
        public string? TeamName { get; set; }

        /// <summary>휴대폰번호</summary>
        public string? MobPhoneNo { get; set; }

        /// <summary>이메일</summary>
        public string? EmailAddr { get; set; }
    }
}
