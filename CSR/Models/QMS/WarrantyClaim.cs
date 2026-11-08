using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) SYSADM.QS9340 - 12/36 보증클레임(현장불량/AS 이력).
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    // VINNO는 컬럼명과 달리 실제 차대번호가 아니라 "(모델코드) 차종명 [바디타입]" 형태의 차종 설명 텍스트가 들어있음(샘플데이터로 확인).
    // RESERVE09/RESERVE10은 DDL 코멘트와 실제 데이터가 반대였음(샘플데이터 기준: RESERVE09=품명간소화, RESERVE10=차종간소화).
    // SAL_COUNTRY/REP_PART/SYNAME은 이번 업로드 방식에서 사용하지 않는 컬럼이라 모델에서 제외함.
    public class WarrantyClaim
    {
        [Display(Name = "클레임ID")]
        public long CSRS_ID { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "사업장코드")]
        public string? BIZCD { get; set; }

        [Display(Name = "보증구분")]
        public string? CSRS_DIV { get; set; }

        [Display(Name = "클레임구분")]
        public string? TYPE { get; set; }

        [Display(Name = "차종")]
        public string? VINNO { get; set; }

        [Display(Name = "프로젝트명")]
        public string? PROJECT_NAME { get; set; }

        [Display(Name = "품번")]
        public string? PARTNO { get; set; }

        [Display(Name = "대표품번")]
        public string? RPARTNO { get; set; }

        [Display(Name = "품명")]
        public string? PARTNM { get; set; }

        [Display(Name = "시스템")]
        public string? SYSTEM { get; set; }

        [Display(Name = "현상코드")]
        public string? BAD_TYPE { get; set; }

        [Display(Name = "현상명")]
        public string? RO_DESC { get; set; }

        [Display(Name = "특이사항")]
        public string? NOTE { get; set; }

        [Display(Name = "DTC1")]
        public string? DTC01 { get; set; }

        [Display(Name = "DTC2")]
        public string? DTC02 { get; set; }

        [Display(Name = "DTC3")]
        public string? DTC03 { get; set; }

        [Display(Name = "생산일")]
        public DateTime? PROD_DATE { get; set; }

        [Display(Name = "판매일")]
        public DateTime? SAL_DATE { get; set; }

        [Display(Name = "수리일")]
        public DateTime? REPAIR_DATE { get; set; }

        [Display(Name = "확정일")]
        public DateTime? REG_DATE { get; set; }

        [Display(Name = "재고일수")]
        public long? USE_MON { get; set; }

        [Display(Name = "사용일수")]
        public long? USAGE_DAYS { get; set; }

        [Display(Name = "주행거리(km)")]
        public long? MILE_KM { get; set; }

        [Display(Name = "RO No")]
        public string? RONO { get; set; }

        [Display(Name = "RO No(압축)")]
        public string? RONO_CODE { get; set; }

        [Display(Name = "판매국가")]
        public string? REP_PART_LOC { get; set; }

        [Display(Name = "생산법인")]
        public string? PROD_CORP { get; set; }

        [Display(Name = "품명간소화")]
        public string? RESERVE09 { get; set; }

        [Display(Name = "차종간소화")]
        public string? RESERVE10 { get; set; }

        [Display(Name = "현상분류")]
        public string? RESERVE03 { get; set; }

        [Display(Name = "기준년월")]
        public string? BASE_YM { get; set; }

        [Display(Name = "사용여부")]
        public string? USE_FLAG { get; set; }

        [Display(Name = "등록자")]
        public string? INPUT_USERID { get; set; }

        [Display(Name = "등록일")]
        public DateTime? INPUT_DATE { get; set; }

        [Display(Name = "수정자")]
        public string? EDIT_USERID { get; set; }

        [Display(Name = "수정일")]
        public DateTime? EDIT_DATE { get; set; }
    }
}
