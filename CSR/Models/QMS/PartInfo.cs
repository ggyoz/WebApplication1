using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) SYSADM.CD0010(품번-기술품번 매핑) + SYSADM.CD0020(기술품번 정보) 조인 결과.
    // 연결키: CORCD + EPARTNO. CD0010:CD0020 = N:1 (기술품번 하나에 영업품번 여러 개가 매핑될 수 있음).
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    public class PartInfo
    {
        // ---- CD0010 (품번-기술품번 매핑) ----
        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "품번")]
        public string? PARTNO { get; set; }

        [Display(Name = "기술품번")]
        public string? EPARTNO { get; set; }

        [Display(Name = "영업품번구분")]
        public string? PARTNO_DIV { get; set; }

        [Display(Name = "창고구분")]
        public string? YARD_DIV { get; set; }

        [Display(Name = "창고번호")]
        public string? STRG_DIV { get; set; }

        [Display(Name = "저장위치")]
        public string? STK_SLOC { get; set; }

        [Display(Name = "선입선출제외일수")]
        public int? FIFO_EXP { get; set; }

        [Display(Name = "비고")]
        public string? REMARK { get; set; }

        [Display(Name = "사용여부")]
        public string? USE_YN { get; set; }

        [Display(Name = "선입선출대상여부")]
        public string? FIFO_YN { get; set; }

        [Display(Name = "매출구분")]
        public string? SAL_DIV { get; set; }

        [Display(Name = "모델코드(차종)")]
        public string? VINCD { get; set; }

        [Display(Name = "품목코드")]
        public string? ITEMCD { get; set; }

        // ---- CD0020 (기술품번 정보, 조인) ----
        [Display(Name = "리비전")]
        public string? REV { get; set; }

        [Display(Name = "사업장")]
        public string? BIZCD { get; set; }

        [Display(Name = "표시차종")]
        public string? VINNM { get; set; }

        [Display(Name = "표시품명")]
        public string? ITEMNM { get; set; }

        [Display(Name = "관리구분")]
        public string? MANAGE_DIV { get; set; }

        [Display(Name = "제품구분")]
        public string? PRDT_DIV { get; set; }

        [Display(Name = "재고구분")]
        public string? STOCK_DIV { get; set; }

        [Display(Name = "내외작구분")]
        public string? MIPV_DIV { get; set; }

        [Display(Name = "바이백유무")]
        public string? BUYBACK_YN { get; set; }

        [Display(Name = "위치")]
        public string? INSTALL_POS { get; set; }

        [Display(Name = "타입")]
        public string? TYPECD { get; set; }

        [Display(Name = "규격")]
        public string? STANDARD { get; set; }

        [Display(Name = "중량")]
        public decimal? WEIGHT { get; set; }

        [Display(Name = "단위")]
        public string? UNIT { get; set; }

        [Display(Name = "부품사이즈")]
        public string? PART_SIZE { get; set; }

        [Display(Name = "상세비고")]
        public string? DETAIL_NOTE { get; set; }

        [Display(Name = "폐기유무")]
        public string? END_YN { get; set; }

        [Display(Name = "재질")]
        public string? MATERIAL { get; set; }

        [Display(Name = "표면처리")]
        public string? SURFACE { get; set; }

        [Display(Name = "색상")]
        public string? COLOR { get; set; }
    }
}
