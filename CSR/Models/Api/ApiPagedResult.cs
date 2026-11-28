namespace CSR.Models.Api
{
    // 외부 API 공통 페이징 응답. Swagger 문서의 스키마로도 사용된다.

    /// <summary>페이징 결과</summary>
    public class ApiPagedResult<T>
    {
        /// <summary>현재 페이지 항목</summary>
        public List<T> Items { get; set; } = new();

        /// <summary>검색 조건에 맞는 전체 건수</summary>
        /// <example>57</example>
        public int TotalCount { get; set; }

        /// <summary>현재 페이지 번호 (1부터)</summary>
        /// <example>1</example>
        public int PageNumber { get; set; }

        /// <summary>페이지 크기</summary>
        /// <example>20</example>
        public int PageSize { get; set; }

        /// <summary>전체 페이지 수</summary>
        /// <example>3</example>
        public int TotalPages => PageSize <= 0 ? 0 : (int)Math.Ceiling(TotalCount / (double)PageSize);

        internal static ApiPagedResult<T> From<TSource>(PagedResult<TSource> source, Func<TSource, T> map) => new()
        {
            Items = source.Items.Select(map).ToList(),
            TotalCount = source.TotalCount,
            PageNumber = source.PageNumber,
            PageSize = source.PageSize
        };
    }
}
