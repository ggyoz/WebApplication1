using System;

namespace CSR.Models
{
    public class IssueFile
    {
        public int FILEID { get; set; }
        public int ISSUEID { get; set; }
        public int? ISSUE_DEPTID { get; set; }
        public string? FILE_TYPE { get; set; }
        public string UPLOAD_FILENAME { get; set; }
        public string REAL_FILENAME { get; set; }
        public string FILEPATH { get; set; }
        public DateTime REG_DATE { get; set; }
        public string REG_USERID { get; set; }
        public string USEYN { get; set; }
    }
}
