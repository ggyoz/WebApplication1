using System;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models
{
    public class IssueHist
    {
        [Display(Name = "이력번호")]
        public int HISTORYID { get; set; }

        [Display(Name = "문제점번호")]
        public int ISSUEID { get; set; }

        [Required]
        [Display(Name = "제목")]
        public string TITLE { get; set; }

        [Display(Name = "문제내용(HTML)")]
        public string? CONTENTS_HTML { get; set; }

        [Display(Name = "진행상태")]
        public string? PROC_STATUS { get; set; }

        public string? HISTORY_REASON { get; set; }

        public string? HISTORY_REASON_STR { get; set; }

        public string USEYN { get; set; } = "Y";

        public DateTime REG_DATE { get; set; }

        public string REG_USERID { get; set; }

        // For Display
        public string? RegUserName { get; set; }
    }
}
