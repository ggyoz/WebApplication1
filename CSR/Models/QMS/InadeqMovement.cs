using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) 부적합이동현황 조회 결과.
    // 원본: QMS_ORACLE_DB/procedure/부적합이동현황.sql (MM4090_H/D/L + QS5070/QS5060 조인)
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    public class InadeqMovement
    {
        [Display(Name = "이동지시번호")]
        public string? IN_OUT_ORDER_NO { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "사업장코드")]
        public string? BIZCD { get; set; }

        [Display(Name = "부적합코드")]
        public string? INADEQ_CD { get; set; }

        [Display(Name = "부적합라인코드")]
        public string? INADEQ_LINE_CD { get; set; }

        [Display(Name = "측정유형")]
        public string? MEASURE_TYPE { get; set; }

        [Display(Name = "이동일자")]
        public DateTime? TRANS_DATE { get; set; }

        [Display(Name = "판정일")]
        public DateTime? MEASURE_DATE { get; set; }

        [Display(Name = "입출고유형")]
        public string? IN_OUT_TYPE { get; set; }

        [Display(Name = "귀책부서")]
        public string? IMPUTATION_DEPT { get; set; }

        [Display(Name = "품번")]
        public string? PARTNO { get; set; }

        [Display(Name = "PNO")]
        public string? PNO { get; set; }

        [Display(Name = "품명")]
        public string? PARTNAME { get; set; }

        [Display(Name = "차종")]
        public string? VINCD { get; set; }

        [Display(Name = "품목명")]
        public string? ITEMNM { get; set; }

        [Display(Name = "출발야드코드")]
        public string? ST_YARDNO { get; set; }

        [Display(Name = "출발야드")]
        public string? ST_YARDNM { get; set; }

        [Display(Name = "도착야드코드")]
        public string? ED_YARDNO { get; set; }

        [Display(Name = "도착야드")]
        public string? ED_YARDNM { get; set; }

        [Display(Name = "위치코드")]
        public string? LOCCD { get; set; }

        [Display(Name = "LOT번호")]
        public string? LOT_NO { get; set; }

        [Display(Name = "파렛트번호")]
        public string? PALLET_NO { get; set; }

        [Display(Name = "박스번호")]
        public string? BOX_NO { get; set; }

        [Display(Name = "요청수량")]
        public decimal? REQ_QTY { get; set; }

        [Display(Name = "실적수량")]
        public decimal? RESULT_QTY { get; set; }

        [Display(Name = "작업유형")]
        public string? JOB_TYPE { get; set; }

        [Display(Name = "부적합라인ID")]
        public long? INADEQ_LINE_ID { get; set; }

        [Display(Name = "품목유형")]
        public string? ITEM_TYPE { get; set; }

        [Display(Name = "공정코드")]
        public string? PROCCD { get; set; }

        [Display(Name = "업체코드")]
        public string? VENDCD { get; set; }

        [Display(Name = "업체명")]
        public string? VENDNM { get; set; }

        // 부적합 발생 출처 ID (수입검사/자재품질판정의뢰/공정자재불량/생산품질판정의뢰/최종검사 중 하나만 값이 있음)
        [Display(Name = "수입검사ID")]
        public long? IQC_LINE_ID { get; set; }

        [Display(Name = "자재품질판정의뢰라인ID")]
        public long? QC_ITEMREQ_LINE_ID { get; set; }

        [Display(Name = "공정자재불량ID")]
        public long? WIP_DEFECT_ID { get; set; }

        [Display(Name = "생산품질판정의뢰라인ID")]
        public long? PM_QC_REQ_LINE_ID { get; set; }

        [Display(Name = "최종검사ID")]
        public long? QC_FINAL_ID { get; set; }

        [Display(Name = "사용유무")]
        public string? USE_FLAG { get; set; }

        [Display(Name = "MES인터페이스여부")]
        public string? MES_IF_FLAG { get; set; }

        [Display(Name = "품의번호")]
        public string? PROPOSAL_NO { get; set; }

        [Display(Name = "귀책구분")]
        public string? IMPUTATION_TYPE { get; set; }

        [Display(Name = "승인자")]
        public string? APPR_EMPNO { get; set; }

        [Display(Name = "승인자명")]
        public string? APPR_EMPNM { get; set; }

        [Display(Name = "검사자")]
        public string? INSPECTOR_ID { get; set; }

        [Display(Name = "검사자명")]
        public string? INSPECTOR_NM { get; set; }
    }
}
