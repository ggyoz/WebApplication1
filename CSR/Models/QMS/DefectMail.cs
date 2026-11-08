using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // SYSADM.TB_DEFECT_MAIL (불량메일발송 규칙) 조회 결과.
    // 품목(ITEMCD)과 불량유형(DEFECT_CLASS_ID)이 둘 다 정확히 일치해야 메일이 발송된다 (와일드카드 없음, 둘 다 필수 입력).
    public class DefectMail
    {
        public long DEFECT_MAIL_ID { get; set; }

        [Display(Name = "법인코드")]
        public string CORCD { get; set; } = string.Empty;

        [Display(Name = "사업장코드")]
        public string BIZCD { get; set; } = string.Empty;

        [Display(Name = "품목코드")]
        public string ITEMCD { get; set; } = string.Empty;

        [Display(Name = "품목명")]
        public string? ITEMNM { get; set; }

        [Display(Name = "불량유형ID")]
        public long DEFECT_CLASS_ID { get; set; }

        [Display(Name = "불량유형")]
        public string? DefectClassPath { get; set; }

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

        [Display(Name = "수신자수")]
        public int RECIPIENTCOUNT { get; set; }
    }

    // SYSADM.QS1060(불량유형) 중 하나를 고를 때 쓰는 콤보박스용 옵션.
    public class DefectClassOption
    {
        public long DEFECT_CLASS_ID { get; set; }
        public string? CORCD { get; set; }
        public string? CLASS_PATH { get; set; }
    }

    // SYSADM.CD6000(품목정보) 중 하나를 고를 때 쓰는 콤보박스용 옵션.
    public class ItemOption
    {
        public string ITEMCD { get; set; } = string.Empty;
        public string? ITEMNM { get; set; }
    }
}
