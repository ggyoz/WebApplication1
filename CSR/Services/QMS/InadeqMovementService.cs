using Dapper;
using CSR.Models;
using CSR.Models.QMS;
using System;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;

// 폴더는 Services/QMS 이지만, 이 프로젝트의 서비스 자동등록(Program.cs)이
// 네임스페이스를 "CSR.Services"로 정확히 일치시켜 스캔하기 때문에
// 네임스페이스는 그대로 CSR.Services를 사용한다.
namespace CSR.Services
{
    public interface IInadeqMovementService
    {
        Task<PagedResult<InadeqMovement>> GetInadeqMovementsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            DateTime? measureDateFrom,
            DateTime? measureDateTo,
            string? partNo,
            string? vincd,
            string? vendCd,
            string? imputationDept,
            string? imputationType,
            string? yardNo,
            string? inadeqCd,
            string? proposalNo,
            string? measureType,
            string? inOutType);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 조회 전용: 어떤 테이블에도 쓰기 작업을 하지 않는다.
    //
    // 원본: QMS_ORACLE_DB/procedure/부적합이동현황.sql
    // 사용자와 함께 정리한 변경점:
    //  - 항상 NULL이던 FORO_DIV/CUSTCD/SETTLE_FAULT_ID/SETTLE_RETURN_ID 컬럼 제거.
    //  - MH.IN_OUT_ORDER_NO를 중복 선택하던 IN_OUT_ORDER_NO1 제거.
    //  - MEASURE_TYPE의 legacy 공통코드 그룹 접두어('048' || ...)는 제거하고 원본 코드값만 사용.
    //  - ITEMCD 별칭이던 컬럼은 실제로 FN_GET_ITEMNM_SAP(품목명) 결과라 ITEMNM으로 이름 정정.
    //  - TRANS_DATE/MEASURE_DATE는 TO_CHAR 문자열 대신 DATE 그대로 조회 후 화면(View)에서 포맷.
    //  - IMPUTATION_TYPE 필터는 legacy SUBSTR(...,3) 접두어 처리 없이 순수 코드값으로 비교.
    //  - YARDNO/INADEQ_CD 필터는 원본 쿼리의 실제 동작(파라미터명과 무관하게 MD.YARDNO, QH.INADEQ_CD와 비교)을 그대로 따름.
    //  - CORCD/BIZCD/판정일 범위는 원본에서 필수조건이었으나 다른 QMS 조회화면과 통일하기 위해 선택조건으로 완화.
    //  - LANG_SET은 'KO'로 고정.
    public class InadeqMovementService : IInadeqMovementService
    {
        private const string LangSet = "KO";

        private readonly IDbConnection _dbConnection;

        public InadeqMovementService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<PagedResult<InadeqMovement>> GetInadeqMovementsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            DateTime? measureDateFrom,
            DateTime? measureDateTo,
            string? partNo,
            string? vincd,
            string? vendCd,
            string? imputationDept,
            string? imputationType,
            string? yardNo,
            string? inadeqCd,
            string? proposalNo,
            string? measureType,
            string? inOutType)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.MM4090_H MH
                INNER JOIN SYSADM.MM4090_D MD ON MH.OTHER_HEADER_ID = MD.OTHER_HEADER_ID
                INNER JOIN SYSADM.MM4090_L ML ON MD.OTHER_LINE_ID = ML.OTHER_LINE_ID
                INNER JOIN SYSADM.QS5060 QL ON ML.INADEQ_LINE_ID = QL.INADEQ_LINE_ID
                INNER JOIN SYSADM.QS5070 QH ON QL.INADEQ_ID = QH.INADEQ_ID
                WHERE MH.USE_FLAG = 'Y'");

            var parameters = new DynamicParameters();
            parameters.Add("LangSet", LangSet);

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND MH.CORCD = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(bizCd))
            {
                baseQuery.Append(" AND MH.BIZCD = :BizCd");
                parameters.Add("BizCd", bizCd);
            }
            if (measureDateFrom.HasValue)
            {
                baseQuery.Append(" AND QH.MEASURE_DATE >= :MeasureDateFrom");
                parameters.Add("MeasureDateFrom", measureDateFrom.Value.Date);
            }
            if (measureDateTo.HasValue)
            {
                baseQuery.Append(" AND QH.MEASURE_DATE < :MeasureDateToExclusive");
                parameters.Add("MeasureDateToExclusive", measureDateTo.Value.Date.AddDays(1));
            }
            if (!string.IsNullOrEmpty(partNo))
            {
                baseQuery.Append(" AND MD.PARTNO = :PartNo");
                parameters.Add("PartNo", partNo);
            }
            if (!string.IsNullOrEmpty(vincd))
            {
                baseQuery.Append(" AND MD.VINCD = :Vincd");
                parameters.Add("Vincd", vincd);
            }
            if (!string.IsNullOrEmpty(vendCd))
            {
                baseQuery.Append(" AND MD.VENDCD = :VendCd");
                parameters.Add("VendCd", vendCd);
            }
            if (!string.IsNullOrEmpty(imputationDept))
            {
                baseQuery.Append(" AND QL.IMPUTATION_DEPT = :ImputationDept");
                parameters.Add("ImputationDept", imputationDept);
            }
            if (!string.IsNullOrEmpty(imputationType))
            {
                baseQuery.Append(" AND QL.IMPUTATION_TYPE = :ImputationType");
                parameters.Add("ImputationType", imputationType);
            }
            if (!string.IsNullOrEmpty(yardNo))
            {
                baseQuery.Append(" AND MD.YARDNO = :YardNo");
                parameters.Add("YardNo", yardNo);
            }
            if (!string.IsNullOrEmpty(inadeqCd))
            {
                baseQuery.Append(" AND QH.INADEQ_CD = :InadeqCd");
                parameters.Add("InadeqCd", inadeqCd);
            }
            if (!string.IsNullOrEmpty(proposalNo))
            {
                baseQuery.Append(" AND MH.PROPOSAL_NO = :ProposalNo");
                parameters.Add("ProposalNo", proposalNo);
            }
            if (!string.IsNullOrEmpty(measureType))
            {
                baseQuery.Append(" AND MD.RESERVE01 = :MeasureType");
                parameters.Add("MeasureType", measureType);
            }
            if (!string.IsNullOrEmpty(inOutType))
            {
                baseQuery.Append(" AND MH.ETC_REASONCD = :InOutType");
                parameters.Add("InOutType", inOutType);
            }

            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a2.*, ROWNUM rnum FROM (
                        SELECT
                            MH.IN_OUT_ORDER_NO as in_out_order_no,
                            MH.CORCD as corcd,
                            MH.BIZCD as bizcd,
                            QH.INADEQ_CD as inadeq_cd,
                            QL.INADEQ_LINE_CD as inadeq_line_cd,
                            QH.MEASURE_TYPE as measure_type,
                            MH.TRANS_DATE as trans_date,
                            QH.MEASURE_DATE as measure_date,
                            MH.ETC_REASONCD as in_out_type,
                            (CASE WHEN QL.IMPUTATION_DEPT IS NULL THEN QL.IMPUTATION_DEPT
                                  ELSE QL.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(MH.CORCD, QL.IMPUTATION_DEPT, :LangSet)
                             END) as imputation_dept,
                            MD.PARTNO as partno,
                            MD.PNO as pno,
                            FN_GET_PARTNM(MD.CORCD, MD.PARTNO, :LangSet) as partname,
                            FN_GET_VINCD(MH.CORCD, MH.BIZCD, MD.PARTNO) as vincd,
                            FN_GET_ITEMNM_SAP(MD.CORCD, MD.PARTNO, :LangSet) as itemnm,
                            MD.YARDNO as st_yardno,
                            PKG_MM_COMMON.GET_YARD_NAME(MD.CORCD, MD.BIZCD, MD.YARDNO) as st_yardnm,
                            MD.YARDNO_TO as ed_yardno,
                            PKG_MM_COMMON.GET_YARD_NAME(MD.CORCD, MD.BIZCD, MD.YARDNO_TO) as ed_yardnm,
                            MD.LOCCD as loccd,
                            MD.LOT_NO as lot_no,
                            MD.PALLET_NO as pallet_no,
                            MD.BOX_NO as box_no,
                            NVL(ML.REQ_QTY,0) as req_qty,
                            NVL(ML.RESULT_QTY,0) as result_qty,
                            MH.JOB_TYPE as job_type,
                            QL.INADEQ_LINE_ID as inadeq_line_id,
                            MD.ITEM_TYPE as item_type,
                            MD.PROCCD as proccd,
                            MD.VENDCD as vendcd,
                            PKG_MM_COMMON.FN_GET_VEND_NAME(MD.CORCD, MD.VENDCD, :LangSet) as vendnm,
                            QL.IQC_LINE_ID as iqc_line_id,
                            QL.QC_ITEMREQ_LINE_ID as qc_itemreq_line_id,
                            QL.WIP_DEFECT_ID as wip_defect_id,
                            QL.PM_QC_REQ_LINE_ID as pm_qc_req_line_id,
                            QL.QC_FINAL_ID as qc_final_id,
                            MD.USE_FLAG as use_flag,
                            MD.MES_IF_FLAG as mes_if_flag,
                            MH.PROPOSAL_NO as proposal_no,
                            QL.IMPUTATION_TYPE as imputation_type,
                            MD.APPR_EMPNO as appr_empno,
                            FN_GET_QS_USER_NAME(MD.APPR_EMPNO) as appr_empnm,
                            QH.INSPECTOR_ID as inspector_id,
                            FN_GET_QS_TEST_USER_NAME(QH.INSPECTOR_ID) as inspector_nm
                        {baseQuery}
                        ORDER BY MH.TRANS_DATE DESC, MH.IN_OUT_ORDER_NO DESC, QH.INADEQ_CD
                    ) a2 WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<InadeqMovement>(dataSql, parameters)).ToList();

            return new PagedResult<InadeqMovement>(items, totalCount, page, pageSize);
        }
    }
}
