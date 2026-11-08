using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // IF12.ZMMT0140 (창고간 이동 및 사급자재 재고이동 MES 수신) 조회 결과.
    // SAP로 인터페이스되는 로그성 테이블. CSR에서는 조회 전용으로만 사용한다.
    public class Zmmt0140
    {
        [Display(Name = "회사코드")]
        public string? BUKRS { get; set; }

        [Display(Name = "플랜트")]
        public string? WERKS { get; set; }

        [Display(Name = "MES 자재문서번호")]
        public string? MES_DOC { get; set; }

        [Display(Name = "생성일자")]
        public string? IF_DATE { get; set; }

        [Display(Name = "생성시간")]
        public string? IF_TIME { get; set; }

        [Display(Name = "이동유형")]
        public string? BWART { get; set; }

        public static readonly IReadOnlyDictionary<string, string> BwartLabels = new Dictionary<string, string>
        {
            ["311"] = "창고이동",
            ["551"] = "폐기출고",
            ["552"] = "폐기출고취소",
            ["161"] = "업체반송",
            ["162"] = "업체반송취소"
        };

        public string? BwartName => !string.IsNullOrEmpty(BWART) && BwartLabels.TryGetValue(BWART, out var name)
            ? name
            : BWART;

        [Display(Name = "전기일")]
        public string? BUDAT { get; set; }

        [Display(Name = "헤더text")]
        public string? BKTXT { get; set; }

        [Display(Name = "코스트센터")]
        public string? KOSTL { get; set; }

        [Display(Name = "저장위치(FR)")]
        public string? LGORT { get; set; }

        [Display(Name = "특별재고지시자")]
        public string? SOBKZ { get; set; }

        [Display(Name = "자재코드(FR)")]
        public string? MATNR { get; set; }

        [Display(Name = "판매오더번호(FR)")]
        public string? KDAUF { get; set; }

        [Display(Name = "판매오더품목번호(FR)")]
        public string? KDPOS { get; set; }

        [Display(Name = "플랜트(TO)")]
        public string? UMWRK { get; set; }

        [Display(Name = "저장위치(TO)")]
        public string? UMLGO { get; set; }

        [Display(Name = "자재코드(TO)")]
        public string? UMMAT { get; set; }

        [Display(Name = "판매오더번호(TO)")]
        public string? MAT_KDAUF { get; set; }

        [Display(Name = "판매오더품목번호(TO)")]
        public string? MAT_KDPOS { get; set; }

        [Display(Name = "공급업체코드")]
        public string? LIFNR { get; set; }

        [Display(Name = "수량")]
        public decimal? MENGE { get; set; }

        [Display(Name = "기본단위")]
        public string? MEINS { get; set; }

        [Display(Name = "입고문서")]
        public string? MBLNR { get; set; }

        [Display(Name = "입고문서 항목")]
        public int? ZEILE { get; set; }

        [Display(Name = "입고문서 연도")]
        public int? MJAHR { get; set; }

        [Display(Name = "SAP 처리상태")]
        public string? ZRSLT_SAP { get; set; }

        public static readonly IReadOnlyDictionary<string, string> SapResultLabels = new Dictionary<string, string>
        {
            ["P"] = "진행(PO기준)",
            ["S"] = "정상처리",
            ["E"] = "오류"
        };

        public string SapResultName => !string.IsNullOrEmpty(ZRSLT_SAP) && SapResultLabels.TryGetValue(ZRSLT_SAP, out var name)
            ? name
            : "신규";

        [Display(Name = "SAP 처리 메시지")]
        public string? ZMSG_SAP { get; set; }

        [Display(Name = "SAP 처리일자")]
        public string? ZDATE_SAP { get; set; }

        [Display(Name = "SAP 처리시간")]
        public string? ZTIME_SAP { get; set; }

        [Display(Name = "PO 처리일자/시간")]
        public DateTime? ZDATE_PO { get; set; }

        [Display(Name = "Legacy 처리상태")]
        public string? ZRSLT_LEGACY { get; set; }

        [Display(Name = "Legacy 처리일자/시간")]
        public DateTime? ZDATE_LEGACY { get; set; }

        [Display(Name = "Legacy 처리 메시지")]
        public string? ZMSG_LEGACY { get; set; }
    }
}
