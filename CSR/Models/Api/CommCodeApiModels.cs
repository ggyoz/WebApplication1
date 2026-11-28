namespace CSR.Models.Api
{
    // 외부 API(CommCodeApi)의 응답 모델. Swagger 문서의 스키마로도 사용된다.

    /// <summary>공통코드 1건</summary>
    public class ApiCommCodeItem
    {
        /// <summary>코드 ID (SEQ_COMM_CODE 채번값. CODEID 를 저장하는 컬럼은 이 값을 사용)</summary>
        /// <example>55</example>
        public int CodeId { get; set; }

        /// <summary>부모 코드 ID (최상위 그룹은 0)</summary>
        /// <example>54</example>
        public int ParentId { get; set; }

        /// <summary>코드 문자열 (CODE 를 저장하는 컬럼은 이 값을 사용, 없으면 null)</summary>
        /// <example>01</example>
        public string? Code { get; set; }

        /// <summary>코드명</summary>
        /// <example>공지</example>
        public string? CodeName { get; set; }

        /// <summary>정렬 순서</summary>
        /// <example>1</example>
        public int? SortOrder { get; set; }

        /// <summary>설명</summary>
        public string? Note { get; set; }

        internal static ApiCommCodeItem From(CommCode c) => new()
        {
            CodeId = c.CODEID,
            ParentId = c.PARENTID,
            Code = c.CODE,
            CodeName = c.CODENM,
            SortOrder = c.SORTORDER,
            Note = c.NOTE
        };
    }
}
