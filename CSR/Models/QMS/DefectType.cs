using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using Newtonsoft.Json;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) SYSADM.QS1060 - 불량유형(3뎁스 계층구조) 마스터.
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    public class DefectType
    {
        [Display(Name = "불량유형ID")]
        public long DEFECT_CLASS_ID { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "불량유형코드")]
        public string? DEFECT_CLASS_CD { get; set; }

        [Display(Name = "불량유형명")]
        public string? DEFECT_CLASS_NAME { get; set; }

        [Display(Name = "분류레벨")]
        public string? DEFECT_CLASS_LEVEL { get; set; }

        [Display(Name = "상위분류ID")]
        public long? PARENT_CLASS_ID { get; set; }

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

        // 트리 구성용 (PARENT_CLASS_ID 기준으로 서비스에서 조립)
        public int Depth { get; set; }
        [JsonIgnore]
        public List<DefectType>? Children { get; set; }
    }
}
