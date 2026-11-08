using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CSR.Models.QMS
{
    // 불량코드 엑셀 업로드 1행. 컬럼 구성은 QMS_ORACLE_DB/QS1070_INSERT.sql 의 입력값과 같다.
    public class DefectCodeUploadRow
    {
        public int RowNo { get; set; }
        public string? CORCD { get; set; }
        public string? DEFECT_CD { get; set; }
        public string? DEFECT_NAME { get; set; }
        public string? DEFECT_CLASS_CD { get; set; }
        public string? INSPECT_TYPE { get; set; }
        public string? RESERVE01 { get; set; }

        // 아래 값은 서버 검증에서 채운다
        public long? DEFECT_CLASS_ID { get; set; }
        public string? ErrorMessage { get; set; }
        public bool IsValid => string.IsNullOrEmpty(ErrorMessage);
    }

    // QMS(품질관리시스템) SYSADM.QS1070 - 불량코드 마스터.
    // DEFECT_CLASS_ID로 불량유형(SYSADM.QS1060, 3뎁스)을 참조한다.
    // CSR에서는 조회와 등록(화면 등록, 엑셀 일괄 등록)만 수행한다 (UPDATE/DELETE 없음).
    public class DefectCode
    {
        // INSPECT_TYPE 코드값(QMS 쪽 코드테이블이 아닌 고정 코드로 확인됨)
        public static readonly IReadOnlyDictionary<string, string> InspectTypeLabels = new Dictionary<string, string>
        {
            ["A"] = "수입검사",
            ["B"] = "최종검사",
            ["C"] = "공정검사",
            ["D"] = "출하검사"
        };

        [Display(Name = "불량코드ID")]
        public long DEFECT_ID { get; set; }

        [Display(Name = "법인코드")]
        public string? CORCD { get; set; }

        [Display(Name = "불량코드")]
        public string? DEFECT_CD { get; set; }

        [Display(Name = "불량명")]
        public string? DEFECT_NAME { get; set; }

        [Display(Name = "불량유형ID")]
        public long? DEFECT_CLASS_ID { get; set; }

        [Display(Name = "검사유형")]
        public string? INSPECT_TYPE { get; set; }

        // 조회용 (INSPECT_TYPE 코드 -> 이름)
        public string? InspectTypeName => !string.IsNullOrEmpty(INSPECT_TYPE) && InspectTypeLabels.TryGetValue(INSPECT_TYPE, out var name)
            ? name
            : INSPECT_TYPE;

        [Display(Name = "부문구분")]
        public string? SECTOR_DIV { get; set; }

        [Display(Name = "결함등급")]
        public string? C_CLASS { get; set; }

        public string? RESERVE01 { get; set; }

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

        // 조회용 (SYSADM.QS1060 불량유형코드)
        public string? DEFECT_CLASS_CD { get; set; }

        // 조회용 (SYSADM.QS1060 3뎁스 경로: 대분류 > 중분류 > 소분류)
        public string? DefectClassPath { get; set; }
    }
}
