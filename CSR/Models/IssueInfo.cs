using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace CSR.Models
{
    public class IssueInfo
    {
        [Display(Name = "문제점번호")]
        public int ISSUEID { get; set; }

        [Required(ErrorMessage = "제목을 입력해주세요.")]
        [Display(Name = "제목")]
        public string TITLE { get; set; }

        [Required(ErrorMessage = "내용을 입력해주세요.")]
        [Display(Name = "문제내용(HTML)")]
        public string? CONTENTS_HTML { get; set; }

        [Display(Name = "문제내용(TEXT)")]
        public string? CONTENTS_TEXT { get; set; }

        [Required(ErrorMessage = "단계를 선택해주세요.")]
        [Display(Name = "단계")]
        public string STAGE_CD { get; set; }

        [Display(Name = "문제유형")]
        public string? ISSUE_TYPE_CD { get; set; }

        [Display(Name = "공정명/라인명")]
        public string? PROCESS_NAME { get; set; }

        [Display(Name = "설비명")]
        public string? EQUIPMENT_NAME { get; set; }

        [Required(ErrorMessage = "문제발생일을 입력해주세요.")]
        [Display(Name = "문제발생일")]
        public DateTime OCCUR_DATE { get; set; }

        [Display(Name = "답변요구일")]
        public DateTime? DUEDATE { get; set; }

        [Required(ErrorMessage = "긴급도를 선택해주세요.")]
        [Display(Name = "긴급도")]
        public string PRIORITYCD { get; set; }

        [Display(Name = "진행상태")]
        public string? PROC_STATUS { get; set; }

        [Display(Name = "종결일")]
        public DateTime? CLOSE_DATE { get; set; }

        [Display(Name = "종결처리자")]
        public string? CLOSE_USERID { get; set; }

        [Display(Name = "종결의견")]
        public string? CLOSE_REMARK { get; set; }

        [Required]
        public string CORCD { get; set; }
        [Required]
        public string DEPTCD { get; set; }
        public string? OFFICECD { get; set; }
        public string? TEAMCD { get; set; }

        [Required]
        [Display(Name = "작성자")]
        public string REQUSERID { get; set; }

        public DateTime REG_DATE { get; set; }

        public string REG_USERID { get; set; }

        public DateTime? UPDATE_DATE { get; set; }

        public string? UPDATE_USERID { get; set; }

        public string USEYN { get; set; } = "Y";

        // Navigation properties
        public List<IssueDept> DeptAnswers { get; set; } = new List<IssueDept>();
        public List<IssueFile> AttachFiles { get; set; } = new List<IssueFile>();
        public List<IssueHist> History { get; set; } = new List<IssueHist>();

        // For Display
        public string? RegUserName { get; set; }
        public string? ReqUserName { get; set; }
        public string? CloseUserName { get; set; }
        public string? CorpName { get; set; }
        public string? DeptName { get; set; }
        public string? OfficeName { get; set; }
        public string? TeamName { get; set; }
        public string? StageName { get; set; }
        public string? IssueTypeName { get; set; }
        public string? PriorityName { get; set; }
        public string? ProcStatusName { get; set; }
        public int TotalDeptCount { get; set; }
        public int AnsweredDeptCount { get; set; }
    }
}
