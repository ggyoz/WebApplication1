using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // 수신자 목록 모달(_RecipientsPartial)에 규칙의 품목/불량유형 정보를 같이 내려주기 위한 뷰모델.
    // 테스트발송 메일 내용에 실제 불량발생 상황을 흉내내어 불량유형/품목을 표시하는 데 사용한다.
    public class DefectMailRecipientsViewModel
    {
        public string? ItemCd { get; set; }
        public string? ItemNm { get; set; }
        public string? DefectClassPath { get; set; }
        public List<DefectMailAddr> Recipients { get; set; } = new();
    }


    // SYSADM.TB_DEFECT_MAIL_ADDR (불량메일발송 수신자) 조회 결과.
    public class DefectMailAddr
    {
        public long DEFECT_MAIL_ADDR_ID { get; set; }
        public long DEFECT_MAIL_ID { get; set; }

        [Display(Name = "사내담당자ID")]
        public string? USER_ID { get; set; }

        [Display(Name = "메일주소")]
        public string MAIL_ADDR { get; set; } = string.Empty;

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
