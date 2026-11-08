using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // TB_DEFECT_MAIL_ADDR 한 행(수신자) 입력용.
    public class DefectMailAddrInput
    {
        [Display(Name = "사내담당자ID")]
        public string? UserId { get; set; }

        [Display(Name = "메일주소")]
        public string MailAddr { get; set; } = string.Empty;
    }

    // TB_DEFECT_MAIL 등록/수정화면 입력 모델 (규칙 헤더 + 수신자 목록을 한번에 등록/수정).
    // DefectMailId가 없으면 등록, 있으면 수정 화면으로 동일한 뷰를 재사용한다.
    public class DefectMailCreateModel
    {
        public long? DefectMailId { get; set; }

        [Required(ErrorMessage = "법인코드를 입력해주세요.")]
        [Display(Name = "법인코드")]
        public string CorCd { get; set; } = "1200";

        [Required(ErrorMessage = "사업장코드를 입력해주세요.")]
        [Display(Name = "사업장코드")]
        public string BizCd { get; set; } = "1210";

        [Required(ErrorMessage = "품목코드를 입력해주세요.")]
        [Display(Name = "품목코드")]
        public string ItemCd { get; set; } = string.Empty;

        [Required(ErrorMessage = "불량유형을 선택해주세요.")]
        [Display(Name = "불량유형")]
        public long? DefectClassId { get; set; }

        [Display(Name = "사용여부")]
        public string UseFlag { get; set; } = "Y";

        public List<DefectMailAddrInput> Recipients { get; set; } = new();
    }
}
