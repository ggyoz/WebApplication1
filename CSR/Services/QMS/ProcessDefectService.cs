using Dapper;
using CSR.Models;
using CSR.Models.QMS;
using System;
using System.Data;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;

// 폴더는 Services/QMS 이지만, 이 프로젝트의 서비스 자동등록(Program.cs)이
// 네임스페이스를 "CSR.Services"로 정확히 일치시켜 스캔하기 때문에
// 네임스페이스는 그대로 CSR.Services를 사용한다.
namespace CSR.Services
{
    public interface IProcessDefectService
    {
        Task<PagedResult<ProcessDefect>> GetProcessDefectsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            DateTime? defectDateFrom,
            DateTime? defectDateTo,
            string? defectNo,
            string? partNo,
            string? defectPartNo,
            string? lineCd,
            string? defectDept,
            string? vincd);
    }

    // QMS(SYERP) 쪽 SYSADM 계정으로 붙는 별도 커넥션을 사용한다.
    // 조회 전용: 어떤 테이블에도 쓰기 작업을 하지 않는다.
    //
    // 원본: QMS_ORACLE_DB/procedure/공정불량목록.sql
    // 사용자와 함께 정리한 변경점:
    //  - 판정여부(settle_type, 원본에 동일 별칭 2개가 서로 덮어쓰던 버그), 불량품명 중복,
    //    불량발생차종/차종명 표시, 공정코드/공정명 표시, 반장정보, 대/중/소분류명,
    //    귀책업체(imput_vendcd/vendnm), 판정사유/조치내용(DEFECT_REASON/action_description)을 제거.
    //  - 위 컬럼들만 쓰던 죽은 조인(PM0107L, CD0080, QS5100 req, QS1060 dfc, QS5060 stl,
    //    QS5100 qrl, CD0010 defect_partno용 alias)도 함께 제거.
    //  - QS5070(sth) 조인은 원본에서도 SELECT절에 전혀 쓰이지 않던 죽은 조인이라 함께 제거.
    //  - 날짜 종료조건의 "+(1-1/84600)" 보정(오타로 보임, 하루=86400초)은 종료일 다음날 미만 비교로 대체.
    //  - CORCD/BIZCD를 필수조건에서 선택조건으로 완화 (다른 QMS 조회화면들과 통일).
    //  - 라인명/업체명 조인 시 필요한 LANG_SET은 'KO'로 고정.
    public class ProcessDefectService : IProcessDefectService
    {
        private const string LangSet = "KO";

        private readonly IDbConnection _dbConnection;

        public ProcessDefectService([FromKeyedServices("SysAdm")] IDbConnection dbConnection)
        {
            _dbConnection = dbConnection;
        }

        public async Task<PagedResult<ProcessDefect>> GetProcessDefectsAsync(
            int page,
            int pageSize,
            string? corCd,
            string? bizCd,
            DateTime? defectDateFrom,
            DateTime? defectDateTo,
            string? defectNo,
            string? partNo,
            string? defectPartNo,
            string? lineCd,
            string? defectDept,
            string? vincd)
        {
            var baseQuery = new System.Text.StringBuilder(@"
                FROM SYSADM.QS4160 wdf
                INNER JOIN SYSADM.CD0010 itm1 ON wdf.corcd = itm1.corcd AND wdf.partno = itm1.partno                
                INNER JOIN SYSADM.CD0080L lne ON wdf.corcd = lne.corcd AND wdf.linecd = lne.linecd AND lne.lang_set = :LangSet
                LEFT JOIN SYSADM.CD007SL vnd ON wdf.vendcd = vnd.vendcd AND vnd.lang_set = :LangSet
                LEFT JOIN SYSADM.QS4170 wdi ON wdf.wip_defect_id = wdi.wip_defect_id
                    AND wdi.use_flag = 'Y' AND (wdi.inadeq_flag IS NULL OR wdi.inadeq_flag != 'Y')
                LEFT JOIN SYSADM.QS1070 dfi ON wdi.defect_id = dfi.defect_id
                WHERE wdf.use_flag = 'Y'");

            var parameters = new DynamicParameters();
            parameters.Add("LangSet", LangSet);

            if (!string.IsNullOrEmpty(corCd))
            {
                baseQuery.Append(" AND wdf.corcd = :CorCd");
                parameters.Add("CorCd", corCd);
            }
            if (!string.IsNullOrEmpty(bizCd))
            {
                baseQuery.Append(" AND wdf.bizcd = :BizCd");
                parameters.Add("BizCd", bizCd);
            }
            if (!string.IsNullOrEmpty(defectDept))
            {
                baseQuery.Append(" AND REPLACE(wdf.defect_dept, '6Y', '') = :DefectDept");
                parameters.Add("DefectDept", defectDept);
            }
            if (!string.IsNullOrEmpty(lineCd))
            {
                baseQuery.Append(" AND wdf.linecd = :LineCd");
                parameters.Add("LineCd", lineCd);
            }
            if (!string.IsNullOrEmpty(partNo))
            {
                baseQuery.Append(" AND wdf.partno = :PartNo");
                parameters.Add("PartNo", partNo);
            }
            if (!string.IsNullOrEmpty(defectPartNo))
            {
                baseQuery.Append(" AND wdf.defect_partno = :DefectPartNo");
                parameters.Add("DefectPartNo", defectPartNo);
            }
            if (!string.IsNullOrEmpty(defectNo))
            {
                baseQuery.Append(" AND wdf.defect_no = :DefectNo");
                parameters.Add("DefectNo", defectNo);
            }
            if (defectDateFrom.HasValue)
            {
                baseQuery.Append(" AND wdf.defect_date >= :DefectDateFrom");
                parameters.Add("DefectDateFrom", defectDateFrom.Value.Date);
            }
            if (defectDateTo.HasValue)
            {
                // 원본의 "+(1-1/84600)" 보정 대신 종료일 다음날 미만 비교로 대체 (하루 전체 포함)
                baseQuery.Append(" AND wdf.defect_date < :DefectDateToExclusive");
                parameters.Add("DefectDateToExclusive", defectDateTo.Value.Date.AddDays(1));
            }
            if (!string.IsNullOrEmpty(vincd))
            {
                baseQuery.Append(" AND itm1.vincd = :Vincd");
                parameters.Add("Vincd", vincd);
            }
            var countSql = "SELECT COUNT(*) " + baseQuery;
            var totalCount = await _dbConnection.ExecuteScalarAsync<int>(countSql, parameters);

            var offset = (page - 1) * pageSize;
            var dataSql = $@"
                SELECT * FROM (
                    SELECT a2.*, ROWNUM rnum FROM (
                        SELECT
                            wdf.wip_defect_id,
                            wdf.corcd,
                            wdf.bizcd,
                            wdf.defect_date,
                            wdf.defect_no,
                            wdf.defect_partno,
                            PKG_QS_COMMON.FN_GET_PART_NAME(wdf.corcd, wdf.defect_partno, :LangSet) as defect_partname,               
                            wdf.linecd,
                            lne.linenm,
                            wdf.defect_qty,
                            wdf.vendcd,
                            vnd.vendnm,
                            wdf.partno,
                            PKG_QS_COMMON.FN_GET_PART_NAME(wdf.corcd, wdf.partno, :LangSet) as partname,
                            wdf.workorder,
                            wdf.inspect_type,
                            wdf.imputation_type,
                            REPLACE(wdf.defect_dept, '6Y', '') as rcv_dept,
                            FN_GET_LINENM(wdf.corcd, wdf.defect_dept, :LangSet) as defect_deptnm,
                            dfi.defect_cd as defect_code,
                            dfi.defect_name as defect_name,
                            wdf.remark,
                            FN_GET_QS_TEST_USER_NAME(wdf.inspect_empno) as inspect_empnm,
                            dfi.reserve01 as inspect_div
                        {baseQuery}
                        ORDER BY wdf.defect_date DESC, wdf.defect_no DESC
                    ) a2 WHERE ROWNUM <= :EndRow
                ) WHERE rnum > :StartRow";

            parameters.Add("StartRow", offset);
            parameters.Add("EndRow", offset + pageSize);

            var items = (await _dbConnection.QueryAsync<ProcessDefect>(dataSql, parameters)).ToList();

            return new PagedResult<ProcessDefect>(items, totalCount, page, pageSize);
        }
    }
}
