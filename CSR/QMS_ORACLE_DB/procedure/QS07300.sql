 SELECT MH.IN_OUT_ORDER_NO     AS IN_OUT_ORDER_NO1
         ,0                      AS CHK
         ,MH.IN_OUT_ORDER_NO     AS IN_OUT_ORDER_NO
         ,MH.CORCD               AS CORCD
         ,MH.BIZCD               AS BIZCD
         ,QH.INADEQ_CD           AS INADEQ_CD
         ,QL.INADEQ_LINE_CD      AS INADEQ_LINE_CD
         ,'048' || QH.MEASURE_TYPE
                                 AS MEASURE_TYPE
         ,TO_CHAR(MH.TRANS_DATE, 'yyyy-MM-dd')
                                 AS TRANS_DATE
         ,TO_CHAR(QH.MEASURE_DATE, 'yyyy-MM-dd')
                                 AS MEASURE_DATE     -- 판정일
         ,NULL                   AS FORO_DIV         -- 사용X
         ,MH.ETC_REASONCD        AS IN_OUT_TYPE
         /*--> 2018.12.26 김태용 수정 */
         /*--> 수정후 */
         ,(CASE WHEN QL.IMPUTATION_DEPT IS NULL THEN QL.IMPUTATION_DEPT
                ELSE QL.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, QL.IMPUTATION_DEPT, IN_LANG_SET)
          END) AS IMPUTATION_DEPT                    -- 귀책부서
         /*<-- 수정후 */

         /*--> 수정전 */
         --,QL.IMPUTATION_DEPT     AS IMPUTATION_DEPT
         /*<-- 수정전 */
         /*<-- 2018.12.26 김태용 수정 */
         ,MD.PARTNO              AS PARTNO
         ,MD.PNO                 AS PNO
         ,FN_GET_PARTNM(MD.CORCD, MD.PARTNO, IN_LANG_SET)--IN_LANG_SET)
                                 AS PARTNAME         -- 품명
--         ,MD.VINCD               AS VINCD
         ,FN_GET_VINCD(MH.CORCD, MH.BIZCD, MD.PARTNO) AS VINCD   -- 차종
         ,FN_GET_ITEMNM_SAP(MD.CORCD, MD.PARTNO, IN_LANG_SET)
                                 AS ITEMCD           -- 품목
         ,MD.YARDNO              AS ST_YARDNO
         ,PKG_MM_COMMON.GET_YARD_NAME(MD.CORCD, MD.BIZCD, MD.YARDNO)
                                 AS ST_YARDNM
         ,MD.YARDNO_TO           AS ED_YARDNO
         ,PKG_MM_COMMON.GET_YARD_NAME(MD.CORCD, MD.BIZCD, MD.YARDNO_TO)
                                 AS ED_YARDNM
         ,MD.LOCCD               AS LOCCD
         ,MD.LOT_NO              AS LOT_NO
         ,MD.PALLET_NO           AS PALLET_NO
         ,MD.BOX_NO              AS BOX_NO
         --,NULL                   AS MOVE_QTY
         ,NVL(ML.REQ_QTY,0)      AS REQ_QTY
         ,NVL(ML.RESULT_QTY,0)   AS RESULT_QTY
         ,MH.JOB_TYPE            AS JOB_TYPE
         ,NULL                   AS CUSTCD
         ,QL.INADEQ_LINE_ID      AS INADEQ_LINE_ID
         ,MD.ITEM_TYPE           AS ITEM_TYPE
         ,MD.PROCCD              AS PROCCD
    -- ------------------------------------------------------------------------------
         ,MD.VENDCD              AS VENDCD
         ,PKG_MM_COMMON.FN_GET_VEND_NAME(MD.CORCD,MD.VENDCD,IN_LANG_SET)
                                 AS VENDNM             -- 업체명
         ,NULL                   AS SETTLE_FAULT_ID
         ,NULL                   AS SETTLE_RETURN_ID
         ,QL.IQC_LINE_ID         AS IQC_LINE_ID        -- 수입검사 ID
         ,QL.QC_ITEMREQ_LINE_ID  AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
         ,QL.WIP_DEFECT_ID       AS WIP_DEFECT_ID      -- 공정자재불량 ID
         ,QL.PM_QC_REQ_LINE_ID   AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
         ,QL.QC_FINAL_ID         AS QC_FINAL_ID        -- 최종검사 ID
    -- ------------------------------------------------------------------------------
         ,MD.USE_FLAG            AS USE_FLAG           -- 사용유무(삭제여부)
         ,MD.MES_IF_FLAG         AS MES_IF_FLAG        -- MES 인터페이스 여부
         ,MH.PROPOSAL_NO         AS PROPOSAL_NO        -- 품의번호
         /*--> 2018.12.26 김태용 추가 */
         -- 귀책구분, 귀책부서 추가
         ,QL.IMPUTATION_TYPE     AS IMPUTATION_TYPE    -- 귀책구분
         ,MD.APPR_EMPNO          AS APPR_EMPNO         -- 승인자 (?이동지시자?)
         ,FN_GET_QS_USER_NAME(MD.APPR_EMPNO) AS APPR_EMPNM
         ,QH.INSPECTOR_ID        AS INSPECTOR_ID       -- 검사자 (?판정자?)
         ,FN_GET_QS_TEST_USER_NAME(QH.INSPECTOR_ID) AS INSPECTOR_NM
         /*<-- 2018.12.26 김태용 추가 */
    FROM MM4090_H MH
       , MM4090_D MD
       , MM4090_L ML
       , QS5070   QH
       , QS5060   QL
    WHERE MH.OTHER_HEADER_ID = MD.OTHER_HEADER_ID
      AND MD.OTHER_LINE_ID   = ML.OTHER_LINE_ID
      AND ML.INADEQ_LINE_ID  = QL.INADEQ_LINE_ID
      AND QL.INADEQ_ID       = QH.INADEQ_ID
      -- 조회 조건 -------------------------------------------------------------------
      AND MH.CORCD           = IN_CORCD
      AND MH.BIZCD           = IN_BIZCD
      AND QH.MEASURE_DATE    BETWEEN TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) AND TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE)
      AND (MD.RESERVE01            = IN_MEASURE_TYPE    OR LENGTH(IN_MEASURE_TYPE)    IS NULL)
      AND (MH.ETC_REASONCD        = IN_IN_OUT_TYPE      OR LENGTH(IN_IN_OUT_TYPE)      IS NULL)
      AND (MD.VENDCD              = IN_VENDCD          OR LENGTH(IN_VENDCD)          IS NULL)
      AND (QL.IMPUTATION_DEPT     = IN_IMPUTATION_DEPT OR LENGTH(IN_IMPUTATION_DEPT) IS NULL)
      AND (QL.IMPUTATION_TYPE     = SUBSTR(IN_IMPUTATION_TYPE,3) OR LENGTH(IN_IMPUTATION_TYPE) IS NULL)
      AND (MD.PARTNO              = IN_PARTNO          OR LENGTH(IN_PARTNO)          IS NULL)
      AND (MD.VINCD               = IN_VINCD           OR LENGTH(IN_VINCD)           IS NULL)
      --AND (.MEASURE_INPUT_USER    = IN_MEASURE_INPUT_USER OR LENGTH(IN_MEASURE_INPUT_USER) IS NULL)
      AND (MH.PROPOSAL_NO         = IN_PROPOSAL_NO     OR LENGTH(IN_PROPOSAL_NO)     IS NULL)
      AND (MD.YARDNO              = IN_YARDNO_TO       OR LENGTH(IN_YARDNO_TO)       IS NULL)
      --AND (.IN_INPUT_USER         = IN_INPUT_USER      OR LENGTH(IN_INPUT_USER)      IS NULL)
--      AND (QL.INADEQ_LINE_CD      = IN_INADEQ_LINE_ID  OR LENGTH(IN_INADEQ_LINE_ID)  IS NULL)
      AND (QH.INADEQ_CD           = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
      -- ---------------------------------------------------------------------------
      AND MH.USE_FLAG             = 'Y'
    ORDER BY MH.TRANS_DATE DESC, MH.IN_OUT_ORDER_NO DESC, QH.INADEQ_CD
    ;

    END INQUIRY_MTL;