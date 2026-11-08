using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) SYSADM.QS4160(자재공정불량) 조회 결과.
    // 원본은 QMS 레거시 프로시저(공정불량목록.sql / INQUERY_ITEM_LIST류)를 기반으로,
    // CSR에서 쓰지 않는 컬럼/조인(품질판정 상세, 반장정보, 대중소분류명, 차종/공정명 표시 등)을 정리한 버전.
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    public class ProcessDefect
    {
        [Display(Name = "자재공정불량ID")]
        public long WIP_DEFECT_ID { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "사업장코드")]
        public string? BIZCD { get; set; }

        [Display(Name = "불량발생일자")]
        public DateTime? DEFECT_DATE { get; set; }

        [Display(Name = "불량발생번호")]
        public string? DEFECT_NO { get; set; }

        [Display(Name = "불량품번")]
        public string? DEFECT_PARTNO { get; set; }

        [Display(Name = "불량품명")]
        public string? DEFECT_PARTNAME { get; set; }

        [Display(Name = "품목명")]
        public string? ITEMNM { get; set; }

        [Display(Name = "라인코드")]
        public string? LINECD { get; set; }

        [Display(Name = "라인명")]
        public string? LINENM { get; set; }

        [Display(Name = "불량수량")]
        public decimal? DEFECT_QTY { get; set; }

        [Display(Name = "업체코드")]
        public string? VENDCD { get; set; }

        [Display(Name = "업체명")]
        public string? VENDNM { get; set; }

        [Display(Name = "생산품번")]
        public string? PARTNO { get; set; }

        [Display(Name = "생산품명")]
        public string? PARTNAME { get; set; }

        [Display(Name = "작업지시번호")]
        public string? WORKORDER { get; set; }

        [Display(Name = "검사구분")]
        public string? INSPECT_TYPE { get; set; }

        // QS1070(불량코드)의 INSPECT_TYPE과 동일한 코드 체계(A/B/C/D)를 재사용
        public string? InspectTypeName => !string.IsNullOrEmpty(INSPECT_TYPE) && DefectCode.InspectTypeLabels.TryGetValue(INSPECT_TYPE, out var name)
            ? name
            : INSPECT_TYPE;

        [Display(Name = "귀책구분")]
        public string? IMPUTATION_TYPE { get; set; }

        [Display(Name = "수령부서코드")]
        public string? RCV_DEPT { get; set; }

        [Display(Name = "수령부서명")]
        public string? DEFECT_DEPTNM { get; set; }

        [Display(Name = "불량코드")]
        public string? DEFECT_CODE { get; set; }

        [Display(Name = "불량명")]
        public string? DEFECT_NAME { get; set; }

        [Display(Name = "비고")]
        public string? REMARK { get; set; }

        [Display(Name = "검사자명")]
        public string? INSPECT_EMPNM { get; set; }

        [Display(Name = "검사구분(예비)")]
        public string? INSPECT_DIV { get; set; }
    }
}
