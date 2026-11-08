using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models
{
    public class IssueDept
    {
        [Display(Name = "담당부서 배정번호")]
        public int ISSUE_DEPTID { get; set; }

        [Display(Name = "문제점번호")]
        public int ISSUEID { get; set; }

        [Required(ErrorMessage = "담당부서를 선택해주세요.")]
        [Display(Name = "담당부서")]
        public string DEPTCD { get; set; }

        [Display(Name = "담당자")]
        public string? RESUSERID { get; set; }

        [Display(Name = "답변내용(HTML)")]
        public string? ANSWER_HTML { get; set; }

        [Display(Name = "답변내용(TEXT)")]
        public string? ANSWER_TEXT { get; set; }

        [Display(Name = "답변상태")]
        public string ANSWER_STATUS { get; set; } = "대기";

        [Display(Name = "답변일")]
        public DateTime? ANSWER_DATE { get; set; }

        [Display(Name = "답변자")]
        public string? ANSWER_USERID { get; set; }

        public string USEYN { get; set; } = "Y";

        public DateTime REG_DATE { get; set; }

        public string REG_USERID { get; set; }

        public DateTime? UPDATE_DATE { get; set; }

        public string? UPDATE_USERID { get; set; }

        // For Display
        public string? DeptName { get; set; }
        public string? ResUserName { get; set; }
        public string? AnswerUserName { get; set; }
        public string? AnswerStatusName { get; set; }
    }
}
