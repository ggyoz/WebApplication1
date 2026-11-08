using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // QMS(품질관리시스템) SYSADM.QS1030 - 검사기준항목 마스터.
    // GAGE_ID로 검사장비(SYSADM.QS1050)를 참조한다.
    // CSR에서는 조회 전용으로만 사용한다 (INSERT/UPDATE/DELETE 없음).
    // 참고: QMS_ORACLE_DB/procedure/검사기준항목.sql (INQUERY_ITEM_LIST)
    public class QcItem
    {
        // QC_BASE_DIV(검사종류) 코드값. C/D 등 나머지 값은 확인되는 대로 추가.
        public static readonly IReadOnlyDictionary<string, string> QcBaseDivLabels = new Dictionary<string, string>
        {
            ["A"] = "수입검사",
            ["B"] = "최종검사"
        };

        [Display(Name = "검사항목ID")]
        public long QC_ITEM_ID { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "사업장코드")]
        public string? BIZCD { get; set; }

        [Display(Name = "검사항목코드")]
        public string? QC_ITEM_CD { get; set; }

        [Display(Name = "검사항목명")]
        public string? QC_ITEM_NAME { get; set; }

        [Display(Name = "출력순서")]
        public int? QC_ITEM_ORDER { get; set; }

        [Display(Name = "관리구분")]
        public string? QC_PROC_TYPE { get; set; }

        [Display(Name = "항목구분")]
        public string? QC_ITEM_TYPE { get; set; }

        [Display(Name = "측정게이지ID")]
        public long? GAGE_ID { get; set; }

        [Display(Name = "검사구분")]
        public string? QC_BASE_DIV { get; set; }

        // 조회용 (QC_BASE_DIV 코드 -> 이름)
        public string? QcBaseDivName => !string.IsNullOrEmpty(QC_BASE_DIV) && QcBaseDivLabels.TryGetValue(QC_BASE_DIV, out var name)
            ? name
            : QC_BASE_DIV;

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

        // 조회용 (SYSADM.QS1050 조인)
        public string? GageCd { get; set; }
        public string? GageName { get; set; }
    }
}
