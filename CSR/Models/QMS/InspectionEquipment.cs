using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) SYSADM.QS1050 - 검사장비(Gage) 마스터.
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    public class InspectionEquipment
    {
        [Display(Name = "장비ID")]
        public long GAGE_ID { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "장비코드")]
        public string? GAGE_CD { get; set; }

        [Display(Name = "장비명")]
        public string? GAGE_NAME { get; set; }

        [Display(Name = "장비설명")]
        public string? GAGE_DESC { get; set; }

        [Display(Name = "장비유형")]
        public string? GAGE_TYPE { get; set; }

        [Display(Name = "사용시작일")]
        public DateTime? START_DATE { get; set; }

        [Display(Name = "사용종료일")]
        public DateTime? END_DATE { get; set; }

        [Display(Name = "사용여부")]
        public string? USE_FLAG { get; set; }

        [Display(Name = "등록자")]
        public string? INPUT_USER_ID { get; set; }

        [Display(Name = "등록일")]
        public DateTime? INPUT_DATE { get; set; }

        [Display(Name = "수정자")]
        public string? EDIT_USER_ID { get; set; }

        [Display(Name = "수정일")]
        public DateTime? EDIT_DATE { get; set; }
    }
}
