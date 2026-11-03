CREATE OR REPLACE PACKAGE BODY SYSADM.PKG_QS07300 AS

    PROCEDURE INQUERY_LINE
    (
      IN_CORCD IN VARCHAR2,
      IN_LANG_SET IN VARCHAR2,
      OUT_CURSOR OUT REF_CURSOR
    ) IS
    BEGIN

      OPEN OUT_CURSOR FOR

      SELECT DISTINCT A.LINECD as OBJECT_ID
                    , A.LINECD || ' : ' || B.LINENM AS OBJECT_NM
                    , B.LINENM as OBJECT_NM
                    , A.LINECD as OBJECT_ID
                    , B.LINENM as OBJECT_NM

      FROM HR0010 A
      LEFT JOIN CD0080L B ON A.CORCD=B.CORCD AND A.LINECD=B.LINECD AND B.LANG_SET=IN_LANG_SET
      WHERE A.CORCD = IN_CORCD
        AND B.LINENM IS NOT NULL
      ORDER BY A.LINECD;

    END INQUERY_LINE;

    --영업 창고 조회
    PROCEDURE INQUERY_YARDNO
    (
      IN_CORCD  IN VARCHAR2,
      IN_BIZCD  IN VARCHAR2,
      OUT_CURSOR  OUT REF_CURSOR
    ) IS
    BEGIN

        OPEN OUT_CURSOR FOR

           /* SELECT TRIM(A.YARDNO) AS OBJECT_ID
                  , A.YARDNO || ' : ' || A.YARDNM AS OBJECT_NM
                  , A.YARDNM AS OBJECT_NM
                  , A.YARDNO AS OBJECT_ID
                  , A.YARDNM AS OBJECT_NM*/
           SELECT TRIM(A.YARDNO) AS YARDNO
                  , A.YARDNO || ':' || A.YARDNM AS YARDNM
            FROM    CD0140 A
            WHERE   A.CORCD = IN_CORCD
            AND A.BIZCD = IN_BIZCD
            AND YARD_DIV IN( 'ASB','ASA' )
            ORDER BY
                    A.YARDCD;

    END INQUERY_YARDNO;

    PROCEDURE INQUERY_VENDCD
    (
      IN_CORCD  IN VARCHAR2,
      IN_LANG_SET  IN VARCHAR2,
      OUT_CURSOR  OUT REF_CURSOR
    ) IS
    BEGIN

        OPEN OUT_CURSOR FOR
           SELECT DISTINCT TRIM(A.VENDCD) as OBJECT_ID
                  , A.VENDCD || ' : ' || B.VENDNM AS OBJECT_NM
                  , B.VENDNM as OBJECT_NM
                  , A.VENDCD as OBJECT_ID
                  , B.VENDNM as OBJECT_NM
            FROM    CD0070 A
                   ,cd007sl B
            WHERE   1=1
            AND A.CORCD = IN_CORCD
            AND A.VENDCD  = B.VENDCD
            AND B.LANG_SET = IN_LANG_SET
            ORDER BY
                    A.VENDCD;

    END INQUERY_VENDCD;

    PROCEDURE INQUERY_POPUP_PARTNO
    (
        IN_CORCD    IN VARCHAR2,
        IN_PARTNO    IN VARCHAR2,
        IN_PARTNM   IN VARCHAR2,
        IN_LANG_SET   IN VARCHAR2,
        OUT_CURSOR    OUT REF_CURSOR
    )
    IS
    BEGIN
        OPEN OUT_CURSOR FOR

          SELECT A.PARTNO, A.EPARTNO, B.PARTNM
          FROM CD0010 A
            INNER JOIN CD0020L B
            ON B.CORCD = A.CORCD
            AND B.EPARTNO = A.EPARTNO
            AND B.LANG_SET = IN_LANG_SET
            WHERE A.CORCD = IN_CORCD
            AND RPAD(A.PARTNO, 20, ' ') LIKE IN_PARTNO || '%'
            AND B.PARTNM LIKE IN_PARTNM || '%'
            AND ROWNUM <= 5000
          ORDER BY A.PARTNO;

    END INQUERY_POPUP_PARTNO;

    PROCEDURE INQUERY_POPUP_YARD
    (
        IN_CORCD       IN VARCHAR2,
        IN_BIZCD     IN VARCHAR2,
        IN_LANG_SET    IN VARCHAR2,
        OUT_CURSOR    OUT REF_CURSOR
    )
    IS
    BEGIN
        OPEN OUT_CURSOR FOR

        SELECT  A.YARDNO, A.YARDNM
        FROM    CD0140 A
                LEFT OUTER JOIN XD0411 B ON B.OBJECT_ID = A.PLANTCD AND B.LANG_SET = IN_LANG_SET
        WHERE   A.CORCD = IN_CORCD
                AND BIZCD = IN_BIZCD
                AND YARD_DIV IN( 'ASB','ASA','ASZ' )
                --AND YARD_DIV LIKE IN_YARD_DIV || '%'
        ORDER BY
                A.YARDNO;

    END INQUERY_POPUP_YARD;

    PROCEDURE INQUERY_TYPE_CODE
    (

        IN_CLASSID     IN VARCHAR2,
        IN_LANG_SET    IN VARCHAR2,
        OUT_CURSOR    OUT REF_CURSOR
    )
    IS
    BEGIN
        OPEN OUT_CURSOR FOR

        SELECT TRIM(A.CLASS_ID) as OBJECT_ID
                  , A.CLASS_ID || ' : ' || C.OBJECT_NM AS OBJECT_NM
                  , C.OBJECT_NM as OBJECT_NM
                  , B.OBJECT_ID as OBJECT_ID
                  , C.OBJECT_NM as OBJECT_NM
        FROM XD0400 A,
             XD0410 B,
             XD0411 C
        WHERE A.CLASS_ID = B.CLASS_ID
        AND   B.OBJECT_ID  = C.OBJECT_ID
        AND   A.CLASS_ID = IN_CLASSID
        AND   C.LANG_SET = IN_LANG_SET;


    END INQUERY_TYPE_CODE;

    PROCEDURE INQUERY_TYPE_CODE2
    (
        IN_CLASSID     IN VARCHAR2,
        IN_LANG_SET    IN VARCHAR2,
        OUT_CURSOR    OUT REF_CURSOR
    )
    IS
    BEGIN
        OPEN OUT_CURSOR FOR

        SELECT TRIM(A.CLASS_ID) as OBJECT_ID
                  , A.CLASS_ID || ' : ' || C.OBJECT_NM AS OBJECT_NM
                  , C.OBJECT_NM as OBJECT_NM
                  , B.OBJECT_ID as OBJECT_ID
                  , C.OBJECT_NM as OBJECT_NM
        FROM XD0500 A,
             XD0510 B,
             XD0511 C
        WHERE A.CLASS_ID = B.CLASS_ID
        AND   B.OBJECT_ID  = C.OBJECT_ID
        AND   A.CLASS_ID = IN_CLASSID
        AND   C.LANG_SET = IN_LANG_SET;


    END INQUERY_TYPE_CODE2;

    PROCEDURE INQUERY_IN_OUT_TYPE
    (
        IN_CORCD       IN VARCHAR2,
        IN_LANG_SET    IN VARCHAR2,
        OUT_CURSOR    OUT REF_CURSOR
    )
    IS
    BEGIN
        OPEN OUT_CURSOR FOR

        SELECT A.ETC_REASONCD AS OBJECT_ID
             , A.ETC_REASONNM AS OBJECT_NM
             , A.ETC_REASONCD AS OBJECT_ID
             , A.ETC_REASONNM AS OBJECT_NM
             , A.ETC_REASONCD AS OBJECT_ID
        FROM CD3070 A
        WHERE A.CORCD = IN_CORCD
        AND A.TRANSCD = 'IO'
        AND A.ETC_REASONCD IN ('O20','O50','O70','O80','O90') ;

    END INQUERY_IN_OUT_TYPE;

    -- -------------------------------------------------------------------------
    -- [TAB1]부적합 이동현황
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_MTL(
        IN_CORCD                IN VARCHAR2 -- 법인
       ,IN_BIZCD                IN VARCHAR2 -- 사업장
       -- //현황,지시서출력 - 판정일 : MEASURE_DATE // 이동,폐기,업체반송 - 발생일 : INPUT_DATE
       ,IN_INOUT_DATE_FR        IN VARCHAR2 -- FR_DATE
       ,IN_INOUT_DATE_TO        IN VARCHAR2 -- TO_DATE
       ,IN_MEASURE_TYPE         IN VARCHAR2 -- 판정유형
       ,IN_IN_OUT_TYPE          IN VARCHAR2 -- 이동유형
       ,IN_VENDCD               IN VARCHAR2 -- 귀책업체
       ,IN_IMPUTATION_DEPT      IN VARCHAR2 -- 귀책부서
       ,IN_IMPUTATION_TYPE      IN VARCHAR2 -- 귀책구분
       ,IN_INADEQ_LINE_ID       IN VARCHAR2 -- 판정번호
       ,IN_PARTNO               IN VARCHAR2 -- 품번
       ,IN_VINCD                IN VARCHAR2 -- 창고
       ,IN_MEASURE_INPUT_USER   IN VARCHAR2 -- 판정등록사번
       ,IN_PROPOSAL_NO          IN VARCHAR2 -- 품의번호
       ,IN_YARDNO_TO            IN VARCHAR2 -- YARD_TO
       ,IN_INPUT_USER           IN VARCHAR2 -- 불량등록사번
       ,IN_DATE_TYPE            IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET             IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR              OUT REF_CURSOR
    ) AS
    BEGIN

    OPEN OUT_CURSOR FOR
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

    -- -------------------------------------------------------------------------
    -- [TAB2]부적합이동대상
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_MTL_MOVE_TARGET(
        IN_CORCD                IN VARCHAR2 -- 법인
       ,IN_BIZCD                IN VARCHAR2 -- 사업장
       -- //현황,지시서출력 - 판정일 : MEASURE_DATE // 이동,폐기,업체반송 - 발생일 : INPUT_DATE
       ,IN_INOUT_DATE_FR        IN VARCHAR2 -- FR_DATE
       ,IN_INOUT_DATE_TO        IN VARCHAR2 -- TO_DATE
       ,IN_MEASURE_TYPE         IN VARCHAR2 -- 판정유형
       ,IN_IN_OUT_TYPE          IN VARCHAR2 -- 이동유형
       ,IN_VENDCD               IN VARCHAR2 -- 귀책업체
       ,IN_IMPUTATION_DEPT      IN VARCHAR2 -- 귀책부서
       ,IN_IMPUTATION_TYPE      IN VARCHAR2 -- 귀책구분
       ,IN_INADEQ_LINE_ID       IN VARCHAR2 -- 판정라인번호
       ,IN_PARTNO               IN VARCHAR2 -- 품번
       ,IN_VINCD                IN VARCHAR2 -- 창고
       ,IN_MEASURE_INPUT_USER   IN VARCHAR2 -- 판정등록사번
       ,IN_PROPOSAL_NO          IN VARCHAR2 -- 품의번호
       ,IN_YARDNO_TO            IN VARCHAR2 -- YARD_TO
       ,IN_INPUT_USER           IN VARCHAR2 -- 불량등록사번
       ,IN_DATE_TYPE            IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET             IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR              OUT REF_CURSOR
    ) AS
    BEGIN

        OPEN OUT_CURSOR FOR
				-- 불량이동탭
				-- FORO_DIV 047A

				-- 수입검사 부적합 판정 (OK -> NG 창고 이동)
				-- case1 iqc 불량수량
				-- MEASURE_TYPE 048A
        SELECT *
        FROM (

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE  AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O80'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET)  AS ITEMCD           -- 품목

			         /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB'))  AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)
              ,E.YARDNO AS ST_YARDNO        -- 창고번호
              ,E.YARDNO || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,E.YARDNO) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO)) AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)
							/* End of Modification (2025/10/05) */

              ,NULL AS LOCCD            -- 적재위치
              ,NULL AS LOT_NO           -- 로트번호
              ,NULL AS PALLET_NO        -- 팔레트번호
              ,NULL AS BOXNO            -- 박스번호
              ,NVL(C.NG_QTY,0)        AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(C.NG_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,NULL AS JOB_TYPE         -- 업무유형
              ,NULL AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,NULL AS ITEM_TYPE        -- 품목유형
              ,NULL AS PROCCD           -- 공정코드
              ,D.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(D.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                            -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(D.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS4050   D    -- 수입검사헤더
              ,QS4060   C    -- 수입검사라인
              ,MM9010   E    -- 납품전표 발행정보 -- Added by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O80'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L
        WHERE  1=1        
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.IQC_LINE_ID        = C.IQC_LINE_ID
        AND    C.IQC_ID             = D.IQC_ID
        AND    A.MEASURE_TYPE       IN ('A')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(C.NG_QTY,0)      > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
        AND    C.CORCD = E.CORCD
        AND    C.BIZCD = E.BIZCD
        AND    C.RECPNO = E.DELI_NOTE
        AND    C.RECPNO_SEQ = E.DELI_NOTE_CNT
				/* End of Modification (2025/10/05) */

        UNION ALL

				-- case5 최종(출하)검사 불량수량 (OK -> NG창고 이동)
				-- MEASURE_TYPE 048B
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O80'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
               ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                      ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목
              ,TRIM(NVL(GET_YARDNO(C.CORCD,C.BIZCD,C.LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))) AS ST_YARDNO        -- 창고번호
              ,TRIM(NVL(GET_YARDNO(C.CORCD,C.BIZCD,C.LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,NVL(GET_YARDNO(C.CORCD,C.BIZCD,C.LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI')))
                                      AS ST_YARDNM        -- 창고번호명

 			          /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ED_YARDNO        -- TO 창고번호 (생산불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD,
                                   TRIM(NVL(GET_YARDNO(C.CORCD,C.BIZCD,C.LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI')))) AS ED_YARDNO -- TO 창고번호 (생산불량창고)
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD,
                                   TRIM(NVL(GET_YARDNO(C.CORCD,C.BIZCD,C.LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))))
                                   || ' : ' ||
                                   pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD,
                                   TRIM(NVL(GET_YARDNO(C.CORCD,C.BIZCD,C.LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI')))))
                                      AS ED_YARDNM        -- TO 창고번호명 (생산불량창고)
							/* End of Modification (2025/10/05) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(C.DEFECT_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(C.DEFECT_QTY,0) - NVL(L.REQ_QTY,0) AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5090   C    -- 최종검사라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O80'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_FINAL_ID        = C.QC_FINAL_ID
        AND    A.MEASURE_TYPE       IN ('B')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(C.DEFECT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

     		UNION ALL

				-- 수입검사 판정 (NG -> OK 창고이동)
				-- case1 IQC(양품,재작업)
				-- MEASURE_TYPE 없음
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 불량이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			         /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB'))
--                                      AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,E.YARDNO AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,E.YARDNO || ' : ' || pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,E.YARDNO) AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)
							/* End of Modification (2025/10/05) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.APPOINT_QTY,0)   AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.APPOINT_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,D.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(D.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS4050   D    -- 수입검사헤더
              ,QS4060   C    -- 수입검사라인
              ,MM9010   E    -- 납품전표 발행정보 -- Added by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경
               ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O90', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O90', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.IQC_LINE_ID        = C.IQC_LINE_ID
        AND    C.IQC_ID             = D.IQC_ID
        AND    A.MEASURE_TYPE       IN ('A')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.APPOINT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    L.INADEQ_LINE_ID     IS NOT NULL
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
        AND    C.CORCD = E.CORCD
        AND    C.BIZCD = E.BIZCD
        AND    C.RECPNO = E.DELI_NOTE
        AND    C.RECPNO_SEQ = E.DELI_NOTE_CNT
				/* End of Modification (2025/10/05) */

        UNION ALL

				-- 수입검사판정 (REWORK창고이동)
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			         /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK')) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, E.YARDNO))
                                      AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('MAT', 'REWORK', A.CORCD, A.BIZCD, E.YARDNO) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,FN_GET_YARD_MAPPING('MAT', 'REWORK', A.CORCD, A.BIZCD, E.YARDNO) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('MAT', 'REWORK', A.CORCD, A.BIZCD, E.YARDNO))
                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)
							/* End of Modification (2025/10/05) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,(NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,D.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(D.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS4050   D    -- 수입검사헤더
              ,QS4060   C    -- 수입검사라인
              ,MM9010   E    -- 납품전표 발행정보 -- Added by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경
               ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O50', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O50', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.IQC_LINE_ID        = C.IQC_LINE_ID
        AND    C.IQC_ID             = D.IQC_ID
        AND    A.MEASURE_TYPE       IN ('A')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.REPAIR_QTY,0)
              +NVL(B.REWORK_QTY,0)  > NVL(L.REQ_QTY,0)
        -- IQC/OQC 는 양품 -> 불량 필수 MM4090_L 에 데이터 무조껀 있음.
        AND    L.INADEQ_LINE_ID     IS NOT NULL
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
        AND    C.CORCD = E.CORCD
        AND    C.BIZCD = E.BIZCD
        AND    C.RECPNO = E.DELI_NOTE
        AND    C.RECPNO_SEQ = E.DELI_NOTE_CNT
				/* End of Modification (2025/10/05) */


        UNION ALL

				-- 자재부적합 판정 (NG -> OK 창고이동)
				-- MEASURE_TYPE 048E

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB')) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GB'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_MAT', 'MAT', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,FN_GET_YARD_MAPPING('DEF_MAT', 'MAT', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_MAT', 'MAT', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)
							/* End of Modification (2025/10/07) */

              ,DECODE(C.LOCCD,NULL,pkg_mm_common.get_default_loc_no(A.CORCD,A.BIZCD)) AS LOCCD            -- 적재위치
              ,DECODE(C.LOT_NO,NULL,pkg_mm_common.get_default_lot_no(A.CORCD,A.BIZCD)) AS LOT_NO           -- 로트번호
              ,DECODE(C.PALLET_NO,NULL,pkg_mm_common.get_default_pallet_no(A.CORCD,A.BIZCD)) AS PALLET_NO        -- 팔레트번호
              ,DECODE(C.BOX_NO,NULL,pkg_mm_common.get_default_box_no(A.CORCD,A.BIZCD)) AS BOXNO            -- 박스번호
              ,NVL(B.ACCEPT_QTY,0) AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)    AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0) AS RESULT_QTY       -- 실적수량
              ,NVL(B.ACCEPT_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,C.JOB_TYPE AS JOB_TYPE         -- 업무유형
              ,C.CUSTCD AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,C.ITEM_TYPE AS ITEM_TYPE        -- 품목유형
              ,C.PROCCD AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,MM4080_D C    -- 자재품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O90'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_ITEMREQ_LINE_ID        = C.QC_ITEMREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('E')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.ACCEPT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

        UNION ALL

				-- 자재부적합 판정 (REWORK창고이동)
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE  AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_MAT', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,FN_GET_YARD_MAPPING('DEF_MAT', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_MAT', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)
							/* End of Modification (2025) */

              ,DECODE(C.LOCCD,NULL,pkg_mm_common.get_default_loc_no(A.CORCD,A.BIZCD)) AS LOCCD            -- 적재위치
              ,DECODE(C.LOT_NO,NULL,pkg_mm_common.get_default_lot_no(A.CORCD,A.BIZCD)) AS LOT_NO           -- 로트번호
              ,DECODE(C.PALLET_NO,NULL,pkg_mm_common.get_default_pallet_no(A.CORCD,A.BIZCD)) AS PALLET_NO        -- 팔레트번호
              ,DECODE(C.BOX_NO,NULL,pkg_mm_common.get_default_box_no(A.CORCD,A.BIZCD)) AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0) AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,(NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,C.JOB_TYPE AS JOB_TYPE         -- 업무유형
              ,C.CUSTCD AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,C.ITEM_TYPE AS ITEM_TYPE        -- 품목유형
              ,C.PROCCD AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,MM4080_D C    -- 자재품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O50'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_ITEMREQ_LINE_ID        = C.QC_ITEMREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('E')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND   (NVL(B.REPAIR_QTY,0)
              +NVL(B.REWORK_QTY,0))  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

        UNION ALL

				/* Deleted by SKJIN (2025/08/04) : NG -> OK 창고이동 대상을 조회하는 QUERY인데,
				   양품판정인 경우는 이미 OK창고에 있고, 재판정인 경우는 시스템에서 자동으로 OK창고로 이동하기 때문에 이동대상이 될수 없어 주석 처리 */
--				-- 공정불량판정 (NG -> OK 창고이동)
--				-- MEASURE_TYPE 048H
--        SELECT 0 AS CHK
--              ,A.CORCD                AS CORCD            -- 법인
--              ,A.BIZCD                AS BIZCD            -- 사업장
--              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
--              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
--              ,'048' || A.MEASURE_TYPE
--                                      AS MEASURE_TYPE     -- 판정구분
--              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd')
--                                      AS MEASURE_DATE     -- 판정일
--              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd')--IN_DATE_TYPE)
--                                      AS REQ_DT           -- 의뢰일
--              ,'047A'                 AS FORO_DIV         -- 출고유형
--              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
--              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
--                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
--                END) AS IMPUTATION_DEPT                    -- 귀책부서
--              ,B.PARTNO               AS PARTNO           -- 생산품번
--              ,NULL                   AS PNO              -- 고객품번
--              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET)--IN_LANG_SET)
--                                      AS PARTNAME         -- 품명
--              ,B.VINCD                AS VINCD            -- 차종
--              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET)
--                                      AS ITEMCD           -- 품목
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(NVL(GET_YARDNO(D.CORCD,D.BIZCD,D.WO_LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI')))
--                                      AS ED_YARDNO        -- TO 창고번호
--              ,NVL(GET_YARDNO(D.CORCD,D.BIZCD,D.WO_LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI')) || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,NVL(GET_YARDNO(D.CORCD,D.BIZCD,D.WO_LINECD),PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI')))
--                                      AS ED_YARDNM        -- TO 창고번호명
--              ,'' --DECODE(C.LOCCD,NULL,pkg_mm_common.get_default_loc_no(A.CORCD,A.BIZCD))
--                                      AS LOCCD            -- 적재위치
--              ,'' --DECODE(C.LOT_NO,NULL,pkg_mm_common.get_default_lot_no(A.CORCD,A.BIZCD))
--                                      AS LOT_NO           -- 로트번호
--              ,'' --DECODE(C.PALLET_NO,NULL,pkg_mm_common.get_default_pallet_no(A.CORCD,A.BIZCD))
--                                      AS PALLET_NO        -- 팔레트번호
--              ,'' --DECODE(C.BOX_NO,NULL,pkg_mm_common.get_default_box_no(A.CORCD,A.BIZCD))
--                                      AS BOXNO            -- 박스번호
--              ,NVL(B.ACCEPT_QTY,0)    AS MOVE_QTY         -- 판정수량
--              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
--              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
--              ,NVL(B.ACCEPT_QTY,0)
--              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
--              ,'' --C.JOB_TYPE
--                                      AS JOB_TYPE         -- 업무유형
--              ,'' --C.CUSTCD
--                                      AS CUSTCD           -- 거래처고객코드
--              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
--              ,'' --C.ITEM_TYPE
--                                      AS ITEM_TYPE        -- 품목유형
--              ,'' --C.PROCCD
--                                      AS PROCCD           -- 공정코드
-----------------------------------------------------------------------------------------------------------------------
--              ,B.VENDCD               AS VENDCD             -- 업체
--              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET)
--                                      AS VENDNM             -- 업체명
--              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
--              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
--              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
--              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
--              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
--              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
--              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
--              ,B.IMPUTATION_TYPE                     -- 귀책구분
--              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
--        FROM   QS5070   A    -- 품질판정헤더
--              ,QS5060   B    -- 품질판정라인
--              ,QS4160   C    -- 공정자재불량
--              ,PM1700   D    -- 작업지시
--              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
--                  FROM MM4090_L T  -- 기타입출고라인 - 판정라인 매핑
--                 WHERE T.ETC_REASONCD = 'O90'
--                   AND T.USE_FLAG = 'Y'
--                 GROUP BY T.INADEQ_LINE_ID
--               ) L           -- 품질판정 지시서 매핑
--        WHERE  1=1
--        AND    A.INADEQ_ID          = B.INADEQ_ID
--        AND    B.WIP_DEFECT_ID      = C.WIP_DEFECT_ID
--        AND    C.CORCD              = D.CORCD
--        AND    C.BIZCD              = D.BIZCD
--        AND    C.WORKORDER          = D.WORKORDER
--        AND    A.MEASURE_TYPE       IN ('H')
--        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
--        AND    NVL(B.ACCEPT_QTY,0)  > NVL(L.REQ_QTY,0)
--        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
--
--        UNION ALL

				/* End of Deletion (2025/08/04) */

        -- 공정불량 판정 (Rework 창고 이동 )
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNO        -- TO 창고번호
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNM        -- TO 창고번호명

              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD,A.BIZCD,C.LINECD)) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD,A.BIZCD,C.LINECD)) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD,A.BIZCD,C.LINECD)))
                                      AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('PROD', 'REWORK', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD,A.BIZCD,C.LINECD)) AS ED_YARDNO        -- TO 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'REWORK', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD,A.BIZCD,C.LINECD)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'REWORK', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD,A.BIZCD,C.LINECD)))
                                      AS ED_YARDNM        -- TO 창고번호명
							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0)
              +NVL(B.REWORK_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,(NVL(B.REPAIR_QTY,0)
              +NVL(B.REWORK_QTY,0))
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS4160   C    -- 공정자재불량
              ,PM1700   D    -- 작업지시
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O50'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.WIP_DEFECT_ID      = C.WIP_DEFECT_ID
        AND    C.CORCD              = D.CORCD(+) --20250901 hjm RMA
        AND    C.BIZCD              = D.BIZCD(+) --20250901 hjm RMA
        AND    C.WORKORDER          = D.WORKORDER(+) --20250901 hjm RMA
        AND   (D.WORKORDER IS NOT NULL OR (D.WORKORDER IS NULL AND C.WORKORDER LIKE 'R%')) --20250901 hjm RMA
        AND    A.MEASURE_TYPE       IN ('H')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND   (NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)) > NVL(L.REQ_QTY,0)
        AND   (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

        UNION ALL

				-- 생산창고 부적합 판정 (NG -> OK 창고이동) : 현재 사용되지 않음
				-- MEASURE_TYPE 없음.
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))
--                                      AS ED_YARDNO        -- TO 창고번호
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))
--                                      AS ED_YARDNM        -- TO 창고번호명

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD, TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_PROD', 'PROD', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호
              ,FN_GET_YARD_MAPPING('DEF_PROD', 'PROD', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_PROD', 'PROD', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명
							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.ACCEPT_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.ACCEPT_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,PM4080_D C    -- 생산품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O90'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.PM_QC_REQ_LINE_ID   = C.PM_QC_REQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('P')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.ACCEPT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료


        UNION ALL

        -- RMA 생산창고 부적합 판정에 사용됨 (NG -> OK 창고이동) : 2910 > 3110
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,NVL(TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd'),TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd')) AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))
--                                      AS ED_YARDNO        -- TO 창고번호
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GI'))
--                                      AS ED_YARDNM        -- TO 창고번호명

              ,NVL(TO_CHAR(C.YARDNO),'2910') AS ST_YARDNO        -- 창고번호
              ,NVL(TO_CHAR(C.YARDNO),'2910') || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD, NVL(TO_CHAR(C.YARDNO),'2910')) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_PROD', 'SALES', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호
              ,FN_GET_YARD_MAPPING('DEF_PROD', 'SALES', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_PROD', 'SALES', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명
							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.ACCEPT_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.ACCEPT_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,PM4080_D C    -- 생산품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O90'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.PM_QC_REQ_LINE_ID   = C.PM_QC_REQ_LINE_ID(+)
        AND    A.MEASURE_TYPE       IN ('H')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.ACCEPT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료


        UNION ALL

				-- 생산창고 부적합 판정 (Rework창고이동) : 현재 사용되지 않음
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd')  AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNO        -- TO 창고번호
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNM        -- TO 창고번호명

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_PROD', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호
              ,FN_GET_YARD_MAPPING('DEF_PROD', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_PROD', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명
							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0) AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,(NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)) - NVL(L.REQ_QTY,0) AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,PM4080_D C    -- 생산품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O50'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.PM_QC_REQ_LINE_ID   = C.PM_QC_REQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('P')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND   (NVL(B.REPAIR_QTY,0)  +
               NVL(B.REWORK_QTY,0))      > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
  			AND   A.STAT_FLAG = 'B'

        UNION ALL

				-- 최종검사판정  (NG -> OK 창고이동)
				-- case5 OQC(양품,재작업)
				-- MEASURE_TYPE 048B
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,D.V_ETC_16             AS ED_YARDNO
--              ,D.V_ETC_16 || ' : ' || fn_get_yardnm(D.CORCD,D.BIZCD,D.V_ETC_16,IN_LANG_SET)  AS ED_YARDNM

              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16))
                                      AS ST_YARDNM        -- 창고번호명
              ,D.V_ETC_16             AS ED_YARDNO
              ,D.V_ETC_16 || ' : ' || fn_get_yardnm(D.CORCD,D.BIZCD,D.V_ETC_16,IN_LANG_SET)  AS ED_YARDNM
							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.ACCEPT_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.ACCEPT_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5090   C    -- 최종검사라인
              ,PM1700   D    -- 작업지시
               ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O90', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O90', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_FINAL_ID        = C.QC_FINAL_ID
        AND    C.CORCD              = D.CORCD
        AND    C.BIZCD              = D.BIZCD
        AND    C.WORKORDER          = D.WORKORDER
        AND    A.MEASURE_TYPE       IN ('B')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.ACCEPT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    L.INADEQ_LINE_ID     IS NOT NULL
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

        UNION ALL

				-- 최종검사판정 (REWORK 창고이동)
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET)
                                      AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,D.V_ETC_16             AS ED_YARDNO
--              ,D.V_ETC_16 || ' : ' || fn_get_yardnm(D.CORCD,D.BIZCD,D.V_ETC_16,IN_LANG_SET)  AS ED_YARDNM

              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16))
                                      AS ST_YARDNM        -- 창고번호명
              ,D.V_ETC_16             AS ED_YARDNO
              ,D.V_ETC_16 || ' : ' || fn_get_yardnm(D.CORCD,D.BIZCD,D.V_ETC_16,IN_LANG_SET)  AS ED_YARDNM

							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,(NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5090   C    -- 최종검사라인
              ,PM1700   D    -- 작업지시
               ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O50', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O50', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_FINAL_ID        = C.QC_FINAL_ID
        AND    C.CORCD              = D.CORCD
        AND    C.BIZCD              = D.BIZCD
        AND    C.WORKORDER          = D.WORKORDER
        AND    A.MEASURE_TYPE       IN ('B')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND   (NVL(B.REPAIR_QTY,0)  +
               NVL(B.REWORK_QTY,0))      > NVL(L.REQ_QTY,0)
        AND    L.INADEQ_LINE_ID     IS NOT NULL
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

        UNION ALL

				-- 고객반송판정 (NG -> OK 창고이동)
				-- MEASURE_TYPE 없음
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O90'                  AS IN_OUT_TYPE      -- 출고유형 : 불량이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GD')) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GD') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GD'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_SALES', 'SALES', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,FN_GET_YARD_MAPPING('DEF_SALES', 'SALES', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_SALES', 'SALES', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.ACCEPT_QTY,0) AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.ACCEPT_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,SD4080_D C    -- 영업품질판정라인
               ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O90', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O90', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_PRODREQ_LINE_ID = C.QC_PRODREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('C')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND		 A.INPUT_USER_ID 			!= 'RMA' -- 20250901 hjm RMA 3910 > 2910 으로 넘어간 데이터 안보기
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.ACCEPT_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료

        UNION ALL

				-- 고객반송판정 (REWORK 창고이동)
        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,B.VINCD                AS VINCD            -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC'))
--                                      AS ST_YARDNM        -- 창고번호명
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GK'))
--                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
              ,FN_GET_YARD_MAPPING('DEF_SALES', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) AS ED_YARDNO        -- TO 창고번호 (자재불량창고)
              ,FN_GET_YARD_MAPPING('DEF_SALES', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)) || ' : ' ||
               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('DEF_SALES', 'REWORK', A.CORCD, A.BIZCD, TO_CHAR(C.YARDNO)))
                                      AS ED_YARDNM        -- TO 창고번호명 (자재불량창고)

							/* End of Modification (2025/10/07) */

              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)    AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,(NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0)) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,SD4080_D C    -- 영업품질판정라인
               ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O50', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O50', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_PRODREQ_LINE_ID = C.QC_PRODREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('C')
        AND	   C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.REPAIR_QTY,0)
              +NVL(B.REWORK_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        AND		 A.INPUT_USER_ID 			!= 'RMA' -- 20250901 hjm RMA 3910 > 2910 으로 넘어간 데이터 안보기

      ) x
      WHERE x.CORCD                   = IN_CORCD
      AND x.BIZCD                     = IN_BIZCD
      AND x.REQ_DT                    BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO
      AND (x.MEASURE_TYPE             = IN_MEASURE_TYPE    OR LENGTH(IN_MEASURE_TYPE)    IS NULL)
      AND (x.IN_OUT_TYPE              = IN_IN_OUT_TYPE      OR LENGTH(IN_IN_OUT_TYPE)      IS NULL)
      AND (x.VENDCD                   = IN_VENDCD          OR LENGTH(IN_VENDCD)          IS NULL)
      AND (x.IMPUTATION_DEPT          = IN_IMPUTATION_DEPT OR LENGTH(IN_IMPUTATION_DEPT) IS NULL)
      AND (x.IMPUTATION_TYPE          = SUBSTR(IN_IMPUTATION_TYPE,3) OR LENGTH(IN_IMPUTATION_TYPE) IS NULL)
      AND (X.PARTNO                   LIKE IN_PARTNO || '%'     OR LENGTH(IN_PARTNO)          IS NULL)
      AND (X.VINCD                    = IN_VINCD           OR LENGTH(IN_VINCD)           IS NULL)
      --AND (.MEASURE_INPUT_USER        = IN_MEASURE_INPUT_USER OR LENGTH(IN_MEASURE_INPUT_USER) IS NULL)
      --AND (X.PROPOSAL_NO              = IN_PROPOSAL_NO     OR LENGTH(IN_PROPOSAL_NO)     IS NULL)
      AND (X.ST_YARDNO                = IN_YARDNO_TO       OR LENGTH(IN_YARDNO_TO)       IS NULL)
      --AND (.IN_INPUT_USER             = IN_INPUT_USER      OR LENGTH(IN_INPUT_USER)      IS NULL)
--      AND (X.INADEQ_LINE_CD           LIKE IN_INADEQ_LINE_ID || '%'  OR LENGTH(IN_INADEQ_LINE_ID)  IS NULL)
     ORDER BY MEASURE_TYPE, IN_OUT_TYPE, ST_YARDNO, MEASURE_DATE, REQ_DT, INADEQ_CD, INADEQ_LINE_CD
     ;

    END INQUIRY_MTL_MOVE_TARGET;

    -- -------------------------------------------------------------------------
    -- 부적합입고대상
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_MTL_MOVE_IN_TARGET(
        IN_CORCD              IN VARCHAR2 -- 법인
       ,IN_BIZCD              IN VARCHAR2 -- 사업장
       ,IN_MEASURE_DATE_FR    IN VARCHAR2 -- 시작 판정일
       ,IN_MEASURE_DATE_TO    IN VARCHAR2 -- 종료 판정일
       ,IN_PARTNO             IN VARCHAR2 -- 생산품번
       ,IN_DATE_TYPE          IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET           IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR           OUT REF_CURSOR
    ) AS
    BEGIN
        OPEN OUT_CURSOR FOR
        -- 공정 불량 : 생산 창고 -> 생산불량창고
        SELECT 0                      AS CHK
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.CORCD                AS CORCD            -- 법인
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE         AS MEASURE_TYPE     -- 판정구분
              ,D.WORKORDER            AS WORKORDER        -- 작업지시 번호
              ,TO_CHAR(C.INPUT_DATE, IN_DATE_TYPE)           AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 불량폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,D.PNO                  AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,PKG_MM_COMMON.fn_get_itemcd(D.PNO) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GI') as st_yardno
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GI') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GI'))
--                                      AS ST_YARDNM        -- 창고번호
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GH') || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GH'))
--                                      AS ED_YARDNO        -- TO 창고번호

              ,D.V_ETC_16 as st_yardno
              ,D.V_ETC_16 || ' : ' || pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,D.V_ETC_16) AS ST_YARDNM        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16))
                                      AS ED_YARDNO        -- TO 창고번호
							/* End of Modification (2025/10/07) */

              ,PKG_MM_COMMON.get_default_loc_no(A.CORCD,A.BIZCD) AS LOCCD            -- 적재위치
              ,PKG_MM_COMMON.get_default_lot_no(A.CORCD,A.BIZCD) AS LOT_NO           -- 로트번호
              ,PKG_MM_COMMON.get_default_pallet_no(A.CORCD,A.BIZCD) AS PALLET_NO        -- 팔레트번호
              ,PKG_MM_COMMON.get_default_box_no(A.CORCD,A.BIZCD) AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0) + NVL(B.RETURN_QTY,0) + NVL(B.UNUSE_QTY,0)     AS MOVE_QTY       -- 출고수량
              ,D.JOB_TYPE             AS JOB_TYPE         -- 업무유형
              ,D.CUSTCD               AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,''                     AS ITEM_TYPE        -- 품목유형
              ,C.PROCCD               AS PROCCD           -- 공정코드
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS4160   C    -- 공정자재불량
              ,PM1700   D    -- 작업지시
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.WIP_DEFECT_ID      = C.WIP_DEFECT_ID
        AND    C.CORCD              = D.CORCD
        AND    C.BIZCD              = D.BIZCD
        AND    C.WORKORDER          = D.WORKORDER
        AND    A.CORCD              = IN_CORCD
        AND    A.BIZCD              = IN_BIZCD
        AND   (A.MEASURE_DATE       >= TO_DATE(REPLACE(IN_MEASURE_DATE_FR,'-',''), IN_DATE_TYPE)               OR LENGTH(IN_MEASURE_DATE_FR) IS NULL)
        AND   (A.MEASURE_DATE       <= TO_DATE(REPLACE(IN_MEASURE_DATE_TO,'-',''), IN_DATE_TYPE)+(1-1/84600)   OR LENGTH(IN_MEASURE_DATE_TO) IS NULL)
        AND    (B.PARTNO            LIKE IN_PARTNO      || '%' OR LENGTH(IN_PARTNO)      IS NULL)
        AND    A.MEASURE_TYPE       IN ('H')
        AND    NVL(B.PROC_FLAG,'N') = 'N'
        AND   (NVL(B.REPAIR_QTY,0)  > 0
         OR    NVL(B.REWORK_QTY,0)  > 0)
        --AND    NVL(B.MOVE_FLAG,'N') = 'N'
        AND    NOT EXISTS
              (SELECT 'X'
               FROM   MM4090_D MD
                    ,MM4090_H MH
              WHERE  1=1
              AND    MD.CORCD          = MH.CORCD
              AND    MD.OTHER_HEADER_ID  = MH.OTHER_HEADER_ID
              AND    MD.CORCD          = B.CORCD
              AND    MD.INADEQ_LINE_ID = B.INADEQ_LINE_ID--IN_INADEQ_LINE_ID
              )
        UNION ALL
        -- 최종검사 : 생산창고 -> 생산불량창고
        SELECT 0                      AS CHK
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.CORCD                AS CORCD            -- 법인
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,A.MEASURE_TYPE         AS MEASURE_TYPE     -- 판정구분
              ,D.WORKORDER            AS WORKORDER        -- 작업지시 번호
              ,TO_CHAR(C.INPUT_DATE, IN_DATE_TYPE)           AS REQ_DT           -- 의뢰일
              ,'047A'                 AS FORO_DIV         -- 출고유형
              ,'O50'                  AS IN_OUT_TYPE      -- 출고유형 : 재고이동
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,D.PNO                  AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,PKG_MM_COMMON.fn_get_itemcd(D.PNO) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GI') as st_yardno
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GI') || ' : ' ||
--               pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GI'))
--                                      AS ST_YARDNM        -- 창고번호
--              ,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GH') || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD, A.BIZCD, 'GH'))
--                                      AS ED_YARDNO        -- TO 창고번호

              ,D.V_ETC_16 as st_yardno
              ,D.V_ETC_16 || ' : ' || pkg_mm_common.get_yard_name(A.CORCD,A.BIZCD,D.V_ETC_16) AS ST_YARDNM        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, D.V_ETC_16))
                                      AS ED_YARDNO        -- TO 창고번호
							/* End of Modification (2025/10/07) */

              ,PKG_MM_COMMON.get_default_loc_no(A.CORCD,A.BIZCD) AS LOCCD            -- 적재위치
              ,PKG_MM_COMMON.get_default_lot_no(A.CORCD,A.BIZCD) AS LOT_NO           -- 로트번호
              ,PKG_MM_COMMON.get_default_pallet_no(A.CORCD,A.BIZCD) AS PALLET_NO        -- 팔레트번호
              ,PKG_MM_COMMON.get_default_box_no(A.CORCD,A.BIZCD) AS BOXNO            -- 박스번호
              ,NVL(B.REPAIR_QTY,0) + NVL(B.REWORK_QTY,0) + NVL(B.RETURN_QTY,0) + NVL(B.UNUSE_QTY,0)     AS MOVE_QTY       -- 출고수량
              ,D.JOB_TYPE             AS JOB_TYPE         -- 업무유형
              ,D.CUSTCD               AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,''                     AS ITEM_TYPE        -- 품목유형
              ,D.PROCCD               AS PROCCD           -- 공정코드
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5090   C    -- 최종검사
              ,PM1700   D    -- 작업지시
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_FINAL_ID        = C.QC_FINAL_ID
        AND    C.CORCD              = D.CORCD
        AND    C.BIZCD              = D.BIZCD
        AND    C.WORKORDER          = D.WORKORDER
        AND    A.CORCD              = IN_CORCD
        AND    A.BIZCD              = IN_BIZCD
        AND   (A.MEASURE_DATE       >= TO_DATE(REPLACE(IN_MEASURE_DATE_FR,'-',''), IN_DATE_TYPE)               OR LENGTH(IN_MEASURE_DATE_FR) IS NULL)
        AND   (A.MEASURE_DATE       <= TO_DATE(REPLACE(IN_MEASURE_DATE_TO,'-',''), IN_DATE_TYPE)+(1-1/84600)   OR LENGTH(IN_MEASURE_DATE_TO) IS NULL)
        AND    (B.PARTNO            LIKE IN_PARTNO      || '%' OR LENGTH(IN_PARTNO)      IS NULL)
        AND    A.MEASURE_TYPE       IN ('B')
        AND    NVL(B.PROC_FLAG,'N') = 'N'
        AND   (NVL(B.REPAIR_QTY,0)  > 0
         OR    NVL(B.REWORK_QTY,0)  > 0)
        --AND    NVL(B.MOVE_FLAG,'N') = 'N'
        AND    NOT EXISTS
              (SELECT 'X'
               FROM   MM4090_D MD
                    ,MM4090_H MH
              WHERE  1=1
              AND    MD.CORCD          = MH.CORCD
              AND    MD.OTHER_HEADER_ID  = MH.OTHER_HEADER_ID
              AND    MD.CORCD          = B.CORCD
              AND    MD.INADEQ_LINE_ID = B.INADEQ_LINE_ID--IN_INADEQ_LINE_ID
              )
        ;

    END INQUIRY_MTL_MOVE_IN_TARGET;

    -- -------------------------------------------------------------------------
    -- 폐기출고대상
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_MTL_SCRAP_TARGET(
        IN_CORCD                IN VARCHAR2 -- 법인
       ,IN_BIZCD                IN VARCHAR2 -- 사업장
       -- //현황,지시서출력 - 판정일 : MEASURE_DATE // 이동,폐기,업체반송 - 발생일 : INPUT_DATE
       ,IN_INOUT_DATE_FR        IN VARCHAR2 -- FR_DATE
       ,IN_INOUT_DATE_TO        IN VARCHAR2 -- TO_DATE
       ,IN_MEASURE_TYPE         IN VARCHAR2 -- 판정유형
       ,IN_IN_OUT_TYPE          IN VARCHAR2 -- 이동유형
       ,IN_VENDCD               IN VARCHAR2 -- 귀책업체
       ,IN_IMPUTATION_DEPT      IN VARCHAR2 -- 귀책부서
       ,IN_IMPUTATION_TYPE      IN VARCHAR2 -- 귀책구분
       ,IN_INADEQ_LINE_ID       IN VARCHAR2 -- 판정라인번호
       ,IN_PARTNO               IN VARCHAR2 -- 품번
       ,IN_VINCD                IN VARCHAR2 -- 창고
       ,IN_MEASURE_INPUT_USER   IN VARCHAR2 -- 판정등록사번
       ,IN_PROPOSAL_NO          IN VARCHAR2 -- 품의번호
       ,IN_YARDNO_TO            IN VARCHAR2 -- YARD_TO
       ,IN_INPUT_USER           IN VARCHAR2 -- 불량등록사번
       ,IN_DATE_TYPE            IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET             IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR              OUT REF_CURSOR
    ) AS
    BEGIN
        OPEN OUT_CURSOR FOR

-- 폐기탭
-- FORO_DIV 047B

-- case1 IQC
-- MEASURE_TYPE 048A
        SELECT *
        FROM (

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE  AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd')  AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047B'                 AS FORO_DIV         -- 출고유형
              ,'O20'                  AS IN_OUT_TYPE      -- 출고유형 : 폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, '') AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, '') || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, ''))                                      AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.UNUSE_QTY,0)     AS UNUSE_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.UNUSE_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.IMPUTATION_TYPE                        AS IMPUTATION_TYPE  -- 귀책구분
              ,(SELECT P.PARTNO FROM QS5210 P WHERE P.INADEQ_LINE_ID = B.INADEQ_LINE_ID AND ROWNUM = 1 ) AS CAUSE_PARTNO -- 귀책품번
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM  -- 판정자명
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS4050   D    -- 수입검사헤더
              ,QS4060   C    -- 수입검사라인
--              ,MM9010   E    -- 납품전표 발행정보 -- Added by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경
              ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O20', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O20', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND 	A.CORCD = IN_CORCD
        AND 	A.BIZCD = IN_BIZCD
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.IQC_LINE_ID        = C.IQC_LINE_ID
        AND    C.IQC_ID             = D.IQC_ID
        AND    A.MEASURE_TYPE       IN ('A')
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.UNUSE_QTY,0)   > NVL(L.REQ_QTY,0)
        AND    L.INADEQ_LINE_ID     IS NOT NULL
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'   -- 판정완료
        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
--        AND    C.CORCD = E.CORCD
--        AND    C.BIZCD = E.BIZCD
--        AND    C.RECPNO = E.DELI_NOTE
--        AND    C.RECPNO_SEQ = E.DELI_NOTE_CNT
		/* End of Modification (2025/10/05) */
		AND	C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, 'YYYY-MM-DD') 
		AND C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, 'YYYY-MM-DD') + 1  -- 20260128 HJM 날자조건 추가

        UNION ALL

-- case2 자재
-- MEASURE_TYPE 048E

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047B'                 AS FORO_DIV         -- 출고유형
              ,'O20'                  AS IN_OUT_TYPE      -- 출고유형 : 폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.UNUSE_QTY,0)     AS UNUSE_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.UNUSE_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.IMPUTATION_TYPE                        AS IMPUTATION_TYPE  -- 귀책구분
              ,(SELECT P.PARTNO FROM QS5210 P WHERE P.INADEQ_LINE_ID = B.INADEQ_LINE_ID AND ROWNUM = 1 ) AS CAUSE_PARTNO -- 귀책품번
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM  -- 판정자명
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,MM4080_D C    -- 자재품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O20'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND 	A.CORCD = IN_CORCD
        AND 	A.BIZCD = IN_BIZCD
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_ITEMREQ_LINE_ID = C.QC_ITEMREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('E')
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.UNUSE_QTY,0)   > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'   -- 판정완료
		AND		C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, 'YYYY-MM-DD') 
		AND 	C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, 'YYYY-MM-DD') + 1  -- 20260128 HJM 날자조건 추가

        UNION ALL

-- case3 공정
-- MEASURE_TYPE 048H

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047B'                 AS FORO_DIV         -- 출고유형
              ,'O20'                  AS IN_OUT_TYPE      -- 출고유형 : 폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, FN_GET_YARDNO(A.CORCD, A.BIZCD, C.LINECD)) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, FN_GET_YARDNO(A.CORCD, A.BIZCD, C.LINECD)) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, FN_GET_YARDNO(A.CORCD, A.BIZCD, C.LINECD)))
                                      AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.UNUSE_QTY,0)     AS MOVE_QTY         -- 판정수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.UNUSE_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.IMPUTATION_TYPE                        AS IMPUTATION_TYPE  -- 귀책구분
              ,(SELECT P.PARTNO FROM QS5210 P WHERE P.INADEQ_LINE_ID = B.INADEQ_LINE_ID AND ROWNUM = 1 ) AS CAUSE_PARTNO -- 귀책품번
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM  -- 판정자명
		FROM   QS4160   C    -- 공정자재불량
              ,QS5100   F
              ,QS5060   B    -- 품질판정라인
              ,QS5070   A    -- 품질판정헤더
  /* 베트남에서만 사용하는 쿼리 수원공장에서 주석처리함_20260626_HJW */
--              ,PM1700   D    -- 작업지시
  /* 베트남에서만 사용하는 쿼리 수원공장에서 주석처리함_20260626_HJW */
--              ,(SELECT FP.INADEQ_LINE_ID, MAX(FV.VENDCD) AS VENDCD
--                FROM   QS5210 FP    -- 품질귀책품번
--                      ,QS5230 FV    -- 업체반송
--                 WHERE FP.SETTLE_FAULT_ID = FV.SETTLE_FAULT_ID
--                 GROUP BY FP.INADEQ_LINE_ID
--               ) E
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O20'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
		AND   F.WIP_DEFECT_ID = C.WIP_DEFECT_ID
		AND   F.CORCD = C.CORCD
        AND   F.BIZCD = C.BIZCD
        AND   A.INADEQ_ID          = B.INADEQ_ID
        AND   B.WIP_DEFECT_ID      = C.WIP_DEFECT_ID
        AND   B.QC_REQ_LINE_ID = F.QC_REQ_LINE_ID        
        /* 베트남에서만 사용하는 쿼리 수원공장에서 주석처리함_20260626_HJW */
--        AND    C.CORCD              = D.CORCD(+) -- 20250901 hjm RMA
--        AND    C.BIZCD              = D.BIZCD(+) -- 20250901 hjm RMA
--        AND    C.WORKORDER          = D.WORKORDER(+) -- 20250901 hjm RMA
--        AND    (D.WORKORDER IS NOT NULL OR (D.WORKORDER IS NULL AND C.WORKORDER LIKE 'R%')) -- 20250901 hjm RMA        
        /* 베트남에서만 사용하는 쿼리 수원공장에서 주석처리함_20260626_HJW */
        AND 	A.CORCD = IN_CORCD
        AND 	A.BIZCD = IN_BIZCD
        AND    A.MEASURE_TYPE       IN ('H')
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
--        AND    E.INADEQ_LINE_ID(+)  = B.INADEQ_LINE_ID
        AND    NVL(B.UNUSE_QTY,0)   > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'   -- 판정완료
		AND		C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, 'YYYY-MM-DD') 
		AND 	C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, 'YYYY-MM-DD') + 1  -- 20260128 HJM 날자조건 추가
		

        UNION ALL

-- case4 생산
-- MEASURE_TYPE 048P

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047B'                 AS FORO_DIV         -- 출고유형
              ,'O20'                  AS IN_OUT_TYPE      -- 출고유형 : 폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명

							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.UNUSE_QTY,0)     AS UNUSE_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.UNUSE_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.IMPUTATION_TYPE                        AS IMPUTATION_TYPE  -- 귀책구분
              ,(SELECT P.PARTNO FROM QS5210 P WHERE P.INADEQ_LINE_ID = B.INADEQ_LINE_ID AND ROWNUM = 1 ) AS CAUSE_PARTNO -- 귀책품번
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM  -- 판정자명
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,PM4080_D C    -- 생산품질판정의뢰라인
--              ,(SELECT FP.INADEQ_LINE_ID, MAX(FV.VENDCD) AS VENDCD
--                FROM   QS5210 FP    -- 품질귀책품번
--                      ,QS5230 FV    -- 업체반송
--                 WHERE FP.SETTLE_FAULT_ID = FV.SETTLE_FAULT_ID
--                 GROUP BY FP.INADEQ_LINE_ID
--               ) E
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O20'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND 	A.CORCD = IN_CORCD
        AND 	A.BIZCD = IN_BIZCD
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.PM_QC_REQ_LINE_ID   = C.PM_QC_REQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('P')
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
--        AND    E.INADEQ_LINE_ID(+)  = B.INADEQ_LINE_ID
        AND    NVL(B.UNUSE_QTY,0)   > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'   -- 판정완료
        AND		C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, 'YYYY-MM-DD') 
		AND 	C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, 'YYYY-MM-DD') + 1  -- 20260128 HJM 날자조건 추가

        UNION ALL

-- case5 OQC
-- MEASURE_TYPE 048B

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047B'                 AS FORO_DIV         -- 출고유형
              ,'O20'                  AS IN_OUT_TYPE      -- 출고유형 : 폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(C.CORCD, C.BIZCD, C.LINECD)) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(C.CORCD, C.BIZCD, C.LINECD)) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(C.CORCD, C.BIZCD, C.LINECD)))
                                      AS ST_YARDNM        -- 창고번호명

							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.UNUSE_QTY,0)     AS UNUSE_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.UNUSE_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
               ,B.IMPUTATION_TYPE                        AS IMPUTATION_TYPE  -- 귀책구분
              ,(SELECT P.PARTNO FROM QS5210 P WHERE P.INADEQ_LINE_ID = B.INADEQ_LINE_ID AND ROWNUM = 1 ) AS CAUSE_PARTNO -- 귀책품번
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM  -- 판정자명
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5090   C    -- 최종검사라인
--              ,(SELECT FP.INADEQ_LINE_ID, MAX(FV.VENDCD) AS VENDCD
--                FROM   QS5210 FP    -- 품질귀책품번
--                      ,QS5230 FV    -- 업체반송
--                 WHERE FP.SETTLE_FAULT_ID = FV.SETTLE_FAULT_ID
--                 GROUP BY FP.INADEQ_LINE_ID
--               ) E
              ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O20', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O20', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND 	A.CORCD = IN_CORCD
        AND 	A.BIZCD = IN_BIZCD
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_FINAL_ID        = C.QC_FINAL_ID
        AND    A.MEASURE_TYPE       IN ('B')
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID
--        AND    E.INADEQ_LINE_ID(+)  = B.INADEQ_LINE_ID
        AND    NVL(B.UNUSE_QTY,0)      > NVL(L.REQ_QTY,0)
        -- IQC/OQC 는 양품 -> 불량 필수 MM4090_L 에 데이터 무조껀 있음.        
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'   -- 판정완료
        AND		C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, 'YYYY-MM-DD') 
		AND 	C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, 'YYYY-MM-DD') + 1  -- 20260128 HJM 날자조건 추가
        

        UNION ALL
-- case6 고객반송
-- MEASURE_TYPE 048E

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(C.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047B'                 AS FORO_DIV         -- 출고유형
              ,'O20'                  AS IN_OUT_TYPE      -- 출고유형 : 폐기
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET)--IN_LANG_SET)
                                      AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC'))
--                                      AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,TO_CHAR(C.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(C.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(C.YARDNO)) AS ST_YARDNM        -- 창고번호명

							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.UNUSE_QTY,0)     AS UNUSE_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.UNUSE_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
               ,B.IMPUTATION_TYPE                        AS IMPUTATION_TYPE  -- 귀책구분
              ,(SELECT P.PARTNO FROM QS5210 P WHERE P.INADEQ_LINE_ID = B.INADEQ_LINE_ID AND ROWNUM = 1 ) AS CAUSE_PARTNO -- 귀책품번
              ,B.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(B.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM  -- 판정자명
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,SD4080_D C    -- 영업품질판정의뢰라인
--              ,(SELECT FP.INADEQ_LINE_ID, MAX(FV.VENDCD) AS VENDCD
--                FROM   QS5210 FP    -- 품질귀책품번
--                      ,QS5230 FV    -- 업체반송
--                 WHERE FP.SETTLE_FAULT_ID = FV.SETTLE_FAULT_ID
--                 GROUP BY FP.INADEQ_LINE_ID
--               ) E
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O20'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND 	A.CORCD = IN_CORCD
        AND 	A.BIZCD = IN_BIZCD
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.QC_PRODREQ_LINE_ID = C.QC_PRODREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('C')
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
--        AND    E.INADEQ_LINE_ID(+)  = B.INADEQ_LINE_ID
        AND    NVL(B.UNUSE_QTY,0)   > NVL(L.REQ_QTY,0)
        AND    (A.INADEQ_CD = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
        AND    A.STAT_FLAG = 'B'   -- 판정완료
        AND		 A.INPUT_USER_ID 			!= 'RMA' -- 20250901 hjm RMA 3910 > 2910 으로 넘어간 데이터 안보기        
		AND		C.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, 'YYYY-MM-DD') 
		AND 	C.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, 'YYYY-MM-DD') + 1  -- 20260128 HJM 날자조건 추가

      ) x
      WHERE x.CORCD                   = IN_CORCD
      AND x.BIZCD                     = IN_BIZCD
      AND x.REQ_DT                    BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO
      AND (x.MEASURE_TYPE             = IN_MEASURE_TYPE    OR LENGTH(IN_MEASURE_TYPE)    IS NULL)
      AND (x.IN_OUT_TYPE              = IN_IN_OUT_TYPE      OR LENGTH(IN_IN_OUT_TYPE)      IS NULL)
      AND (x.VENDCD                   = IN_VENDCD          OR LENGTH(IN_VENDCD)          IS NULL)
      AND (x.IMPUTATION_DEPT          = IN_IMPUTATION_DEPT OR LENGTH(IN_IMPUTATION_DEPT) IS NULL)
      AND (x.IMPUTATION_TYPE          = SUBSTR(IN_IMPUTATION_TYPE,3) OR LENGTH(IN_IMPUTATION_TYPE) IS NULL)
      AND (X.PARTNO                   = IN_PARTNO          OR LENGTH(IN_PARTNO)          IS NULL)
      AND (X.VINCD                    = IN_VINCD           OR LENGTH(IN_VINCD)           IS NULL)
      --AND (.MEASURE_INPUT_USER        = IN_MEASURE_INPUT_USER OR LENGTH(IN_MEASURE_INPUT_USER) IS NULL)
      --AND (X.PROPOSAL_NO              = IN_PROPOSAL_NO     OR LENGTH(IN_PROPOSAL_NO)     IS NULL)
      AND (X.ST_YARDNO                = IN_YARDNO_TO       OR LENGTH(IN_YARDNO_TO)       IS NULL)
      --AND (.IN_INPUT_USER             = IN_INPUT_USER      OR LENGTH(IN_INPUT_USER)      IS NULL)
--      AND (X.INADEQ_LINE_CD           = IN_INADEQ_LINE_ID  OR LENGTH(IN_INADEQ_LINE_ID)  IS NULL)
     ORDER BY ST_YARDNO, MEASURE_DATE, REQ_DT, INADEQ_CD, INADEQ_LINE_CD
              ;

    END INQUIRY_MTL_SCRAP_TARGET;

    -- -------------------------------------------------------------------------
    -- 업체반송대상
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_MTL_RETURN_TARGET(
        IN_CORCD                IN VARCHAR2 -- 법인
       ,IN_BIZCD                IN VARCHAR2 -- 사업장
       -- //현황,지시서출력 - 판정일 : MEASURE_DATE // 이동,폐기,업체반송 - 발생일 : INPUT_DATE
       ,IN_INOUT_DATE_FR        IN VARCHAR2 -- FR_DATE
       ,IN_INOUT_DATE_TO        IN VARCHAR2 -- TO_DATE
       ,IN_MEASURE_TYPE         IN VARCHAR2 -- 판정유형
       ,IN_IN_OUT_TYPE          IN VARCHAR2 -- 이동유형
       ,IN_VENDCD               IN VARCHAR2 -- 귀책업체
       ,IN_IMPUTATION_DEPT      IN VARCHAR2 -- 귀책부서
       ,IN_IMPUTATION_TYPE      IN VARCHAR2 -- 귀책구분
       ,IN_INADEQ_LINE_ID       IN VARCHAR2 -- 판정라인번호
       ,IN_PARTNO               IN VARCHAR2 -- 품번
       ,IN_VINCD                IN VARCHAR2 -- 창고
       ,IN_MEASURE_INPUT_USER   IN VARCHAR2 -- 판정등록사번
       ,IN_PROPOSAL_NO          IN VARCHAR2 -- 품의번호
       ,IN_YARDNO_TO            IN VARCHAR2 -- YARD_TO
       ,IN_INPUT_USER           IN VARCHAR2 -- 불량등록사번
       ,IN_DATE_TYPE            IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET             IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR              OUT REF_CURSOR
    ) AS
    BEGIN
        OPEN OUT_CURSOR FOR

-- 업체반송탭
-- FORO_DIV 047C

-- case1 IQC
-- MEASURE_TYPE 048A
       SELECT *
       FROM (

       SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047C'                 AS FORO_DIV         -- 출고유형
              ,'O70'                  AS IN_OUT_TYPE      -- 출고유형 : 업체반송
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, G.YARDNO) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, G.YARDNO) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('MAT', 'DEF_MAT', A.CORCD, A.BIZCD, G.YARDNO))
                                      AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.RETURN_QTY,0)    AS RETURN_QTY       -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.RETURN_QTY,0) - NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,F.VENDCD               AS VENDCD             -- 업체
              ,FN_QS_MM_VENDNM(F.VENDCD, IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM -- 판정자명
              ,'' AS BAN_EMPNM	--20250901 hjm 반장명 추가
              ,'' AS RTN_ARRIVAL_NO --고객반송입고번호 추가 20260406 HJM 
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              --,QS5210   C    -- 품질귀책품번
              --,QS5230   D    -- 업체반송
              ,QS4050   F    -- 수입검사헤더
              ,QS4060   E    -- 수입검사라인
              ,MM9010   G    -- 납품전표 발행정보 -- Added by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경
              ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O70', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O70', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 --WHERE T.ETC_REASONCD = 'O70'
                   --AND T.CORCD = IN_CORCD
                   --AND T.BIZCD = IN_BIZCD
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        --AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        --AND    C.SETTLE_FAULT_ID    = D.SETTLE_FAULT_ID
        AND    B.IQC_LINE_ID        = E.IQC_LINE_ID
        AND    E.IQC_ID             = F.IQC_ID
        AND    A.MEASURE_TYPE       IN ('A')
        AND	   E.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    E.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.RETURN_QTY,0)      > NVL(L.REQ_QTY,0)
        -- IQC/OQC 는 양품 -> 불량 필수 MM4090_L 에 데이터 무조껀 있음.
        AND    L.INADEQ_LINE_ID     IS NOT NULL
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
        AND    E.CORCD = G.CORCD
        AND    E.BIZCD = G.BIZCD
        AND    E.RECPNO = G.DELI_NOTE
        AND    E.RECPNO_SEQ = G.DELI_NOTE_CNT
				/* End of Modification (2025/10/05) */
--				AND 	 TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO -- 20260128 HJM 날자조건 추가

        UNION ALL

-- case2 자재
-- MEASURE_TYPE 048E

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047C'                 AS FORO_DIV         -- 출고유형
              ,'O70'                  AS IN_OUT_TYPE      -- 출고유형 : 업체반송
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,B.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(B.CORCD, B.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, B.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

			        /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GA'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,TO_CHAR(E.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(E.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(E.YARDNO)) AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.RETURN_QTY,0)    AS RETURN_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.RETURN_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,B.VENDCD               AS VENDCD             -- 업체
              ,PKG_MM_COMMON.FN_GET_VEND_NAME(B.CORCD,B.VENDCD,IN_LANG_SET) AS VENDNM             -- 업체명
              ,NULL                   AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,NULL                   AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM -- 판정자명
              ,'' AS BAN_EMPNM	--20250901 hjm 반장명 추가
              ,'' AS RTN_ARRIVAL_NO --고객반송입고번호 추가 20260406 HJM 
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              --,QS5210   C    -- 품질귀책품번
              --,QS5230   D    -- 업체반송
              ,MM4080_D E    -- 품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(DECODE(T.ETC_REASONCD, 'O70', T.REQ_QTY, 0) - DECODE(T.ETC_REASONCD, 'O80', T.RESULT_QTY - T.REQ_QTY ,0)) AS REQ_QTY,
                                         SUM(DECODE(T.ETC_REASONCD, 'O70', T.RESULT_QTY,0)) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.USE_FLAG = 'Y'
                 --WHERE T.ETC_REASONCD = 'O70'
                   --AND T.CORCD = IN_CORCD
                   --AND T.BIZCD = IN_BIZCD
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        --AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        --AND    C.SETTLE_FAULT_ID    = D.SETTLE_FAULT_ID
        AND    B.QC_ITEMREQ_LINE_ID = E.QC_ITEMREQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('E')
        AND	   E.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    E.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.RETURN_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
--        AND 	 TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO -- 20260128 HJM 날자조건 추가

        UNION ALL

-- case3 공정
-- MEASURE_TYPE 048H

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047C'                 AS FORO_DIV         -- 출고유형
              ,'O70'                  AS IN_OUT_TYPE      -- 출고유형 : 업체반송
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,C.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(C.CORCD, C.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, C.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

							/* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD, A.BIZCD, E.LINECD)) AS ST_YARDNO        -- 창고번호
              ,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD, A.BIZCD, E.LINECD)) || ' : ' ||
               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,FN_GET_YARD_MAPPING('PROD', 'DEF_PROD', A.CORCD, A.BIZCD, GET_YARDNO(A.CORCD, A.BIZCD, E.LINECD)))
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.RETURN_QTY,0)    AS RETURN_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.RETURN_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,D.VENDCD               AS VENDCD             -- 업체
              ,PKG_MM_COMMON.FN_GET_VEND_NAME(IN_CORCD,D.VENDCD,IN_LANG_SET) AS VENDNM             -- 업체명
              ,C.SETTLE_FAULT_ID      AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,D.SETTLE_RETURN_ID     AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM -- 판정자명
              ,(SELECT MIN(B.USERNAME) FROM XD1120 B WHERE lin.BAN_EMPNO = B.EMPNO) AS BAN_EMPNM -- 반장명 --20250901 hjm 반장명 추가
              ,'' AS RTN_ARRIVAL_NO --고객반송입고번호 추가 20260406 HJM 
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5210   C    -- 품질귀책품번
              ,QS5230   D    -- 업체반송
              ,QS4160   E    -- 공정자재불량
              ,PM1700   F    -- 작업지시
              ,CD0080   lin	 --20250901 hjm 반장명 추가
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O70'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        AND    C.SETTLE_FAULT_ID    = D.SETTLE_FAULT_ID
        AND    B.WIP_DEFECT_ID      = E.WIP_DEFECT_ID
        AND    E.CORCD              = F.CORCD(+) -- 20250901 hjm RMA
        AND    E.BIZCD              = F.BIZCD(+) -- 20250901 hjm RMA
        AND    E.WORKORDER          = F.WORKORDER(+) -- 20250901 hjm RMA
        AND   (E.WORKORDER IS NOT NULL OR (E.WORKORDER IS NULL AND F.WORKORDER LIKE 'R%')) -- 20250901 hjm RMA
        AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('H')
        AND	   E.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    E.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.RETURN_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        AND    E.linecd           = lin.linecd	--20250901 hjm 반장명 추가
        AND    E.corcd            = lin.corcd		--20250901 hjm 반장명 추가
--        AND 	 TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO -- 20260128 HJM 날자조건 추가

        UNION ALL

-- case4 생산
-- MEASURE_TYPE 048P

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047C'                 AS FORO_DIV         -- 출고유형
              ,'O70'                  AS IN_OUT_TYPE      -- 출고유형 : 업체반송
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,C.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(C.CORCD, C.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, C.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

              /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GH'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,TO_CHAR(E.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(E.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(E.YARDNO)) AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.RETURN_QTY,0)    AS RETURN_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.RETURN_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,D.VENDCD               AS VENDCD             -- 업체
              ,PKG_MM_COMMON.FN_GET_VEND_NAME(D.CORCD,D.VENDCD,IN_LANG_SET) AS VENDNM             -- 업체명
              ,C.SETTLE_FAULT_ID      AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,D.SETTLE_RETURN_ID     AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM -- 판정자명
              ,'' AS BAN_EMPNM --20250901 hjm 반장명 추가
              ,'' AS RTN_ARRIVAL_NO --고객반송입고번호 추가 20260406 HJM 
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5210   C    -- 품질귀책품번
              ,QS5230   D    -- 업체반송
              ,PM4080_D E    -- 생산품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O70'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        AND    C.SETTLE_FAULT_ID    = D.SETTLE_FAULT_ID
        AND    B.PM_QC_REQ_LINE_ID   = E.PM_QC_REQ_LINE_ID
        AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('P')
        AND	   E.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    E.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.RETURN_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        AND		 C.RESERVE01 = 'V' --업체만
--        AND 	 TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO -- 20260128 HJM 날자조건 추가

        UNION ALL
-- case6 영업
-- MEASURE_TYPE 048P

        SELECT 0 AS CHK
              ,A.CORCD                AS CORCD            -- 법인
              ,A.BIZCD                AS BIZCD            -- 사업장
              ,A.INADEQ_CD            AS INADEQ_CD        -- 판정번호
              ,B.INADEQ_LINE_CD       AS INADEQ_LINE_CD   -- 판정라인번호
              ,'048' || A.MEASURE_TYPE  AS MEASURE_TYPE     -- 판정구분
              ,TO_CHAR(A.MEASURE_DATE, 'yyyy-MM-dd') AS MEASURE_DATE     -- 판정일
              ,TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') AS REQ_DT           -- 의뢰일
              ,'047C'                 AS FORO_DIV         -- 출고유형
              ,'O70'                  AS IN_OUT_TYPE      -- 출고유형 : 업체반송
              ,(CASE WHEN B.IMPUTATION_DEPT IS NULL THEN B.IMPUTATION_DEPT
                     ELSE B.IMPUTATION_DEPT || ' : ' || PKG_MM_COMMON.FN_GET_LINE_NAME(IN_CORCD, B.IMPUTATION_DEPT, IN_LANG_SET)
                END) AS IMPUTATION_DEPT                    -- 귀책부서
              ,C.PARTNO               AS PARTNO           -- 생산품번
              ,NULL                   AS PNO              -- 고객품번
              ,FN_GET_PARTNM(C.CORCD, C.PARTNO, IN_LANG_SET) AS PARTNAME         -- 품명
              ,FN_GET_VINCD(A.CORCD, A.BIZCD, C.PARTNO) AS VINCD   -- 차종
              ,FN_GET_ITEMNM_SAP(B.CORCD, B.PARTNO, IN_LANG_SET) AS ITEMCD           -- 품목

              /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */

--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) AS ST_YARDNO        -- 창고번호
--              ,TRIM(PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC')) || ' : ' ||
--               PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,PKG_CD_COMMON.get_biz_option(A.CORCD,A.BIZCD, 'GC'))
--                                      AS ST_YARDNM        -- 창고번호명

              ,TO_CHAR(E.YARDNO) AS ST_YARDNO        -- 창고번호
              ,TO_CHAR(E.YARDNO) || ' : ' || PKG_MM_COMMON.get_yard_name(A.CORCD,A.BIZCD,TO_CHAR(E.YARDNO)) AS ST_YARDNM        -- 창고번호명
							/* End of Modification (2025/10/07) */

              ,NULL                   AS ED_YARDNO        -- TO 창고번호
              ,NULL                   AS ED_YARDNM        -- TO 창고번호명
              ,'' AS LOCCD            -- 적재위치
              ,'' AS LOT_NO           -- 로트번호
              ,'' AS PALLET_NO        -- 팔레트번호
              ,'' AS BOXNO            -- 박스번호
              ,NVL(B.RETURN_QTY,0)    AS RETURN_QTY         -- 출고수량
              ,NVL(L.REQ_QTY,0)       AS REQ_QTY          -- 지시요청수량
              ,NVL(L.RESULT_QTY,0)    AS RESULT_QTY       -- 실적수량
              ,NVL(B.RETURN_QTY,0)
              -NVL(L.REQ_QTY,0)       AS DIFF_QTY         -- 차이수량
              ,'' AS JOB_TYPE         -- 업무유형
              ,'' AS CUSTCD           -- 거래처고객코드
              ,B.INADEQ_LINE_ID       AS INADEQ_LINE_ID   -- 품질판정라인 ID
              ,'' AS ITEM_TYPE        -- 품목유형
              ,'' AS PROCCD           -- 공정코드
              ,D.VENDCD               AS VENDCD             -- 업체
              ,PKG_MM_COMMON.FN_GET_VEND_NAME(DECODE(D.CORCD,'',A.CORCD,D.CORCD),D.VENDCD,IN_LANG_SET) AS VENDNM             -- 업체명 --20260128 HJM CORCD 예외처리 추가
              ,C.SETTLE_FAULT_ID      AS SETTLE_FAULT_ID    -- 품질귀책품번 ID
              ,D.SETTLE_RETURN_ID     AS SETTLE_RETURN_ID   -- 업체반송 ID
              ,B.IQC_LINE_ID          AS IQC_LINE_ID        -- 수입검사 ID
              ,B.QC_ITEMREQ_LINE_ID   AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
              ,B.WIP_DEFECT_ID        AS WIP_DEFECT_ID      -- 공정자재불량 ID
              ,B.PM_QC_REQ_LINE_ID    AS PM_QC_REQ_LINE_ID  -- 생산품질판정의뢰라인 ID
              ,B.QC_FINAL_ID          AS QC_FINAL_ID        -- 최종검사 ID
              ,B.IMPUTATION_TYPE                     -- 귀책구분
              ,FN_GET_QS_TEST_USER_NAME(A.INSPECTOR_ID) AS INSPECTOR_NM -- 판정자명
              ,'' AS BAN_EMPNM --20250901 hjm 반장명 추가
              ,E.FORO_NO AS RTN_ARRIVAL_NO -- 고객반송입고번호 추가 20260406 HJM
        FROM   QS5070   A    -- 품질판정헤더
              ,QS5060   B    -- 품질판정라인
              ,QS5210   C    -- 품질귀책품번
              ,QS5230   D    -- 업체반송
              ,SD4080_D E    -- 영업품질판정의뢰라인
              ,(SELECT T.INADEQ_LINE_ID, SUM(T.REQ_QTY) AS REQ_QTY, SUM(T.RESULT_QTY) AS RESULT_QTY
                  FROM MM4090_L T
                 WHERE T.ETC_REASONCD = 'O70'
                   AND T.USE_FLAG = 'Y'
                 GROUP BY T.INADEQ_LINE_ID
               ) L           -- 품질판정 지시서 매핑
        WHERE  1=1
        AND    A.INADEQ_ID          = B.INADEQ_ID
        AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        AND    C.SETTLE_FAULT_ID    = D.SETTLE_FAULT_ID
        AND    B.QC_PRODREQ_LINE_ID = E.QC_PRODREQ_LINE_ID
        AND    B.INADEQ_LINE_ID     = C.INADEQ_LINE_ID
        AND    A.MEASURE_TYPE       IN ('C')
        AND	   E.INPUT_DATE >= TO_DATE(IN_INOUT_DATE_FR, IN_DATE_TYPE) 
		AND    E.INPUT_DATE < TO_DATE(IN_INOUT_DATE_TO, IN_DATE_TYPE) + 1
        AND    B.INADEQ_LINE_ID     = L.INADEQ_LINE_ID(+)
        AND    NVL(B.RETURN_QTY,0)  > NVL(L.REQ_QTY,0)
        AND    A.STAT_FLAG = 'B'  -- 판정완료
        AND		 A.INPUT_USER_ID 			!= 'RMA' -- 20250901 hjm RMA 3910 > 2910 으로 넘어간 데이터 안보기
--        AND 	 TO_CHAR(E.INPUT_DATE, 'yyyy-MM-dd') BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO -- 20260128 HJM 날자조건 추가

      ) x
      WHERE x.CORCD                   = IN_CORCD
      AND x.BIZCD                     = IN_BIZCD
      AND x.REQ_DT                    BETWEEN IN_INOUT_DATE_FR AND IN_INOUT_DATE_TO
      AND (x.MEASURE_TYPE             = IN_MEASURE_TYPE    OR LENGTH(IN_MEASURE_TYPE)    IS NULL)
      AND (x.IN_OUT_TYPE              = IN_IN_OUT_TYPE      OR LENGTH(IN_IN_OUT_TYPE)      IS NULL)
      AND (x.VENDCD                   = IN_VENDCD          OR LENGTH(IN_VENDCD)          IS NULL)
      AND (x.IMPUTATION_DEPT          = IN_IMPUTATION_DEPT OR LENGTH(IN_IMPUTATION_DEPT) IS NULL)
      AND (x.IMPUTATION_TYPE          = SUBSTR(IN_IMPUTATION_TYPE,3) OR LENGTH(IN_IMPUTATION_TYPE) IS NULL)
      AND (X.PARTNO                   = IN_PARTNO          OR LENGTH(IN_PARTNO)          IS NULL)
      AND (X.VINCD                    = IN_VINCD           OR LENGTH(IN_VINCD)           IS NULL)
      --AND (.MEASURE_INPUT_USER        = IN_MEASURE_INPUT_USER OR LENGTH(IN_MEASURE_INPUT_USER) IS NULL)
      --AND (X.PROPOSAL_NO              = IN_PROPOSAL_NO     OR LENGTH(IN_PROPOSAL_NO)     IS NULL)
      AND (X.ST_YARDNO                = IN_YARDNO_TO       OR LENGTH(IN_YARDNO_TO)       IS NULL)
      --AND (.IN_INPUT_USER             = IN_INPUT_USER      OR LENGTH(IN_INPUT_USER)      IS NULL)
--      AND (X.INADEQ_LINE_CD           = IN_INADEQ_LINE_ID  OR LENGTH(IN_INADEQ_LINE_ID)  IS NULL)
      AND (X.INADEQ_CD                = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
     ORDER BY ST_YARDNO, MEASURE_DATE, REQ_DT, INADEQ_CD, INADEQ_LINE_CD
              ;

    END INQUIRY_MTL_RETURN_TARGET;

    -- -------------------------------------------------------------------------
    -- 지시서 조회
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_MTL_PRINT_TARGET(
        IN_CORCD                IN VARCHAR2 -- 법인
       ,IN_BIZCD                IN VARCHAR2 -- 사업장
       -- //현황,지시서출력 - 판정일 : MEASURE_DATE // 이동,폐기,업체반송 - 발생일 : INPUT_DATE
       ,IN_INOUT_DATE_FR        IN VARCHAR2 -- FR_DATE
       ,IN_INOUT_DATE_TO        IN VARCHAR2 -- TO_DATE
       ,IN_MEASURE_TYPE         IN VARCHAR2 -- 판정유형
       ,IN_IN_OUT_TYPE          IN VARCHAR2 -- 이동유형
       ,IN_VENDCD               IN VARCHAR2 -- 귀책업체
       ,IN_IMPUTATION_DEPT      IN VARCHAR2 -- 귀책부서
       ,IN_IMPUTATION_TYPE      IN VARCHAR2 -- 귀책구분
       ,IN_INADEQ_LINE_ID       IN VARCHAR2 -- 판정라인번호
       ,IN_PARTNO               IN VARCHAR2 -- 품번
       ,IN_VINCD                IN VARCHAR2 -- 창고
       ,IN_MEASURE_INPUT_USER   IN VARCHAR2 -- 판정등록사번
       ,IN_PROPOSAL_NO          IN VARCHAR2 -- 품의번호
       ,IN_YARDNO_TO            IN VARCHAR2 -- YARD_TO
       ,IN_INPUT_USER           IN VARCHAR2 -- 불량등록사번
       ,IN_DATE_TYPE            IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET             IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR              OUT REF_CURSOR
    ) AS
    BEGIN

    OPEN OUT_CURSOR FOR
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
         ,NULL                   AS FORO_DIV     -- 사용X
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
          /*--> 2018.12.26 김태용 수정 */
         ,MD.PARTNO              AS PARTNO
         ,MD.PNO                 AS PNO
         ,FN_GET_PARTNM(MD.CORCD, MD.PARTNO, IN_LANG_SET)--IN_LANG_SET)
                                 AS PARTNAME         -- 품명
--         ,MD.VINCD               AS VINCD

         ,FN_GET_VINCD(MH.CORCD, MH.BIZCD, MD.PARTNO) AS VINCD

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
         ,QL.VENDCD              AS VENDCD
         ,PKG_MM_COMMON.FN_GET_VEND_NAME(QL.CORCD,QL.VENDCD,IN_LANG_SET)
                                 AS VENDNM             -- 업체명
         ,NULL                   AS SETTLE_FAULT_ID
         ,NULL                   AS SETTLE_RETURN_ID
         ,QL.IQC_LINE_ID         AS IQC_LINE_ID        -- 수입검사 ID
         ,QL.QC_ITEMREQ_LINE_ID  AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
         ,QL.WIP_DEFECT_ID       AS WIP_DEFECT_ID      -- 공정자재불량 ID
         ,QL.PM_QC_REQ_LINE_ID   AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
         ,QL.QC_FINAL_ID         AS QC_FINAL_ID        -- 최종검사 ID
    -- ------------------------------------------------------------------------------
         ,MD.MES_IF_FLAG         AS MES_IF_FLAG        -- MES 인터페이스 여부
         ,MH.PROPOSAL_NO         AS PROPOSAL_NO   -- 품의번호
         /*--> 2018.12.26 김태용 추가 */
         -- 귀책구분 추가
         ,QL.IMPUTATION_TYPE                     -- 귀책구분
         ,MD.APPR_EMPNO          AS APPR_EMPNO   -- 승인자 사번
         ,FN_GET_QS_USER_NAME(MD.APPR_EMPNO) AS APPR_EMPNM       -- 승인자 (?이동지시자?)
         ,QH.INSPECTOR_ID        AS INSPECTOR_ID -- 판정자(검사원자격ID)
         ,FN_GET_QS_TEST_USER_NAME(QH.INSPECTOR_ID) AS INSPECTOR_NM   -- 판정자명
         /*<-- 2018.12.26 김태용 추가 */
         ,(SELECT MIN(B.USERNAME) FROM XD1120 B WHERE LIN.BAN_EMPNO = B.EMPNO) AS BAN_EMPNM -- 반장명 --20250901 hjm 반장명 추가
         ,Q1.FORO_NO AS RTN_ARRIVAL_NO -- 고객반송입고번호 추가 20260403 HJM
    FROM MM4090_H MH
       , MM4090_D MD
       , MM4090_L ML
       , QS5070   QH
       , QS5060   QL
       , QS4160   E   --20250901 hjm 반장명 추가
       , CD0080   LIN --20250901 hjm 반장명 추가
       , SD4080_D Q1 -- 20260406 HJM 고객반송입고번호 추가
    WHERE MH.OTHER_HEADER_ID = MD.OTHER_HEADER_ID
      AND MD.OTHER_LINE_ID   = ML.OTHER_LINE_ID
      AND ML.INADEQ_LINE_ID  = QL.INADEQ_LINE_ID
      AND QL.INADEQ_ID       = QH.INADEQ_ID
      AND QL.QC_PRODREQ_LINE_ID = Q1.QC_PRODREQ_LINE_ID(+)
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
--      AND (MD.VINCD               = IN_VINCD           OR LENGTH(IN_VINCD)           IS NULL)
			AND (FN_GET_VINCD(MH.CORCD, MH.BIZCD, MD.PARTNO) = IN_VINCD           OR LENGTH(IN_VINCD)           IS NULL)
      --AND (.MEASURE_INPUT_USER    = IN_MEASURE_INPUT_USER OR LENGTH(IN_MEASURE_INPUT_USER) IS NULL)
      AND (MH.PROPOSAL_NO         = IN_PROPOSAL_NO     OR LENGTH(IN_PROPOSAL_NO)     IS NULL)
      AND (MD.YARDNO              = IN_YARDNO_TO       OR LENGTH(IN_YARDNO_TO)       IS NULL)
      --AND (.IN_INPUT_USER         = IN_INPUT_USER      OR LENGTH(IN_INPUT_USER)      IS NULL)
--      AND (QL.INADEQ_LINE_CD      = IN_INADEQ_LINE_ID  OR LENGTH(IN_INADEQ_LINE_ID)  IS NULL)
      AND (QH.INADEQ_CD           = IN_INADEQ_LINE_ID OR LENGTH(IN_INADEQ_LINE_ID) IS NULL)
      -- ---------------------------------------------------------------------------
      AND MH.USE_FLAG             = 'Y'
      AND ML.USE_FLAG             = 'Y'  -- ADDED BY SKJIN (2025/08/11) : 재판정으로 사용되지 못하는 출하계획데이터 FILTERING
      AND	QH.INPUT_USER_ID 			 != 'RMA' -- 20250901 hjm RMA 3910 > 2910 으로 넘어간 데이터 안보기
      AND QL.WIP_DEFECT_ID = E.WIP_DEFECT_ID(+)   --20250901 hjm 반장명 추가
      AND E.CORCD = LIN.CORCD(+)                  --20250901 hjm 반장명 추가
      AND E.LINECD = LIN.LINECD(+)								--20250901 hjm 반장명 추가
    ORDER BY MH.TRANS_DATE DESC, MH.IN_OUT_ORDER_NO DESC, QH.INADEQ_CD
    ;

    END INQUIRY_MTL_PRINT_TARGET;

    -- -------------------------------------------------------------------------
    -- 자재기타입출고헤더
    -- -------------------------------------------------------------------------
    PROCEDURE SAVE_MM4090H_OTHERS_INOUT_HEAD(
        IN_IN_OUT_DIV             IN  VARCHAR2    -- 입출고구분
       ,IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_REQUEST_USER_ID        IN  VARCHAR2    -- 요청자
       ,IN_REQUEST_DEPT           IN  VARCHAR2    -- 요청부서?
       ,IN_REQUEST_VEND           IN  VARCHAR2    -- 요청업체?
       ,IN_REQUEST_DATE           IN  VARCHAR2    -- 요청일자
       ,IN_REQUEST_OUT_DATE       IN  VARCHAR2    -- 출고요청일자
       --,IN_IN_OUT_EMPNO           IN  VARCHAR2    -- 출고담당자
       ,IN_ETC_REASONCD           IN  VARCHAR2    -- 발생사유코드?
       ,IN_JOB_TYPE               IN  VARCHAR2    -- 업무유형?
       ,IN_LINECD                 IN  VARCHAR2    -- 부서라인코드?
       ,IN_VENDORCD               IN  VARCHAR2    -- 거래처고객코드?
       ,IN_ATTACH_FILE_NAME       IN  VARCHAR2    -- 첨부파일명
       ,IN_ATTACH_FILE_SAVE       IN  VARCHAR2    -- 첨부저장파일명
       ,IN_ATTACH_FILE_SIZE       IN  VARCHAR2    -- 첨부파일크기
       ,IN_ATTACH_FILE_LOC        IN  VARCHAR2    -- 첨부파일위치
       ,IN_REMARK                 IN  VARCHAR2    -- 비고
       ,IN_PROPOSAL_NO            IN  VARCHAR2    -- 품의번호
       -------------------------------------------------------------------------
       ,IN_NOW_DATE               IN  VARCHAR2    -- 현재시간
       ,IN_TXN_USER_ID            IN  VARCHAR2    -- 사용자 ID
       ,IN_LANG_SET               IN  VARCHAR2    -- 언어코드
       ,IN_DATE_TYPE              IN  VARCHAR2    -- DATE FORMAT
       -------------------------------------------------------------------------
       ,OUT_CURSOR                OUT REF_CURSOR  -- OUT CURSOR
       -- ----------------------------------------------------------------------
    ) AS
        V_OTHER_HEADER_ID         NUMBER;
        V_IN_OUT_ORDER_NO         VARCHAR2(30);
        V_IN_OUT_DIV              VARCHAR2(10);
        -- ---------------------------------------------------------------------
        V_RUN_EXCEPTION           EXCEPTION;
        V_RUN_CODE                VARCHAR2(20);
        V_RUN_MSG                 VARCHAR2(500);
    BEGIN
        -- ---------------------------------------------------------------------
        -- 필수값 체크
        -- ---------------------------------------------------------------------
        IF (IN_LANG_SET  IS NULL OR IN_DATE_TYPE IS NULL) THEN
            -- -----------------------------------------------------------------
            -- 키 생성에 실패하였습니다.
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT 'MM00-0007' FROM DUAL
                 UNION ALL
                SELECT 'DATE TYPE'  FROM DUAL;
            RETURN;
        END IF;
        V_IN_OUT_DIV := 'ER' || IN_IN_OUT_DIV;
        -- ---------------------------------------------------------------------
        -- 헤더 ID 채번.
        -- ---------------------------------------------------------------------
        V_OTHER_HEADER_ID := SEQ_MM4090_H.NEXTVAL;
        -- ---------------------------------------------------------------------
        -- 처리번호 생성
        -- ERI + 일자 + 순번4자리 = ERI + YYYYMMDD + 9999
        -- ---------------------------------------------------------------------
        BEGIN
            IF (IN_IN_OUT_DIV = 'I') THEN
                SELECT MAX(MMH.IN_OUT_ORDER_NO)
                INTO   V_IN_OUT_ORDER_NO
                FROM   MM4090_H MMH
                WHERE  1=1  -- 2019-12-30
                -- AND    MMH.CORCD = IN_CORCD  -- 2019-12-30
                -- AND    MMH.BIZCD = IN_BIZCD  -- 2019-12-30
                AND    MMH.IN_OUT_ORDER_NO LIKE 'ERI' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '%';

                IF(V_IN_OUT_ORDER_NO IS NULL) THEN
                    V_IN_OUT_ORDER_NO := 'ERI' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '0001';
                ELSE
                    V_IN_OUT_ORDER_NO := 'ERI' || TO_CHAR(TO_NUMBER(SUBSTR(V_IN_OUT_ORDER_NO, 4)) + 1);
                END IF;
            ELSE
                SELECT MAX(MMH.IN_OUT_ORDER_NO)
                INTO   V_IN_OUT_ORDER_NO
                FROM   MM4090_H MMH
                WHERE  1=1  -- 2019-12-30
                -- AND    MMH.CORCD = IN_CORCD  -- 2019-12-30
                -- AND    MMH.BIZCD = IN_BIZCD  -- 2019-12-30
                AND    MMH.IN_OUT_ORDER_NO LIKE 'ERO' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '%';

                IF(V_IN_OUT_ORDER_NO IS NULL) THEN
                    V_IN_OUT_ORDER_NO := 'ERO' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '0001';
                ELSE
                    V_IN_OUT_ORDER_NO := 'ERO' || TO_CHAR(TO_NUMBER(SUBSTR(V_IN_OUT_ORDER_NO, 4)) + 1);
                END IF;
            END IF;
        EXCEPTION WHEN OTHERS THEN
            -- -----------------------------------------------------------------
            -- 키 생성에 실패하였습니다.
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
               SELECT 'MM00-0007' FROM DUAL
                 UNION ALL
                SELECT 'IN_OUT_ORDER_NO'  FROM DUAL;
            RETURN;
        END;

        -- ---------------------------------------------------------------------
        -- 기타입출고계획헤더
        -- ---------------------------------------------------------------------
        BEGIN
        INSERT INTO MM4090_H(
            OTHER_HEADER_ID        -- 기타입출고계획헤더 ID
           ,CORCD                  -- 법인코드
           ,BIZCD                  -- 사업장코드
           ,IN_OUT_TYPE            -- 입출고구분
           ,JOB_TYPE               -- 업무유형
           ,ETC_REASONCD           -- 발생사유코드
           ,IN_OUT_ORDER_NO        -- 입출고지시번호
           ,REQUEST_VEND           -- 요청업체
           ,REQUEST_DEPT           -- 요청부서
           ,REQUEST_USER_ID        -- 요청자
           ,REQUEST_DATE           -- 요청일자
           ,TRANS_DATE             -- 입고요청일자
           ,LINECD                 -- 부서코드
           ,VENDORCD               -- 거래처 고객코드
           ,PROPOSAL_NO            -- 품의번호
           ,ATTACH_FILE_NAME       -- 첨부파일명
           ,ATTACH_FILE_SAVE       -- 첨부저장파일명
           ,ATTACH_FILE_SIZE       -- 첨부파일크기
           ,ATTACH_FILE_LOC        -- 첨부파일위치
           ,REMARK                 -- 비고
           ,START_DATE             -- 사용시작일
           ,END_DATE               -- 사용종료일
           ,USE_FLAG               -- 사용여부
           ,INPUT_USER_ID          -- 최초등록자
           ,INPUT_DATE             -- 최초등록일
           ,EDIT_USER_ID           -- 최종등록자
           ,EDIT_DATE              -- 최종등록일
        )
        VALUES(
            V_OTHER_HEADER_ID      -- 기타입출고계획헤더 ID
           ,IN_CORCD               -- 법인코드
           ,IN_BIZCD               -- 사업장코드
           ,V_IN_OUT_DIV           -- 입출고구분
           ,IN_JOB_TYPE            -- 업무유형
           ,IN_ETC_REASONCD        -- 발생사유코드
           ,V_IN_OUT_ORDER_NO      -- 입출고지시번호
           ,IN_REQUEST_VEND        -- 요청업체
           ,IN_REQUEST_DEPT        -- 요청부서
           ,IN_REQUEST_USER_ID     -- 요청자
           ,TO_DATE(IN_REQUEST_DATE,IN_DATE_TYPE)        -- 요청일자
           ,TO_DATE(IN_REQUEST_OUT_DATE,IN_DATE_TYPE)     -- 입고요청일자
           ,IN_LINECD              -- 부서코드
           ,IN_VENDORCD            -- 거래처 고객코드
           ,IN_PROPOSAL_NO         -- 품의번호
           ,IN_ATTACH_FILE_NAME    -- 첨부파일명
           ,IN_ATTACH_FILE_SAVE    -- 첨부저장파일명
           ,IN_ATTACH_FILE_SIZE    -- 첨부파일크기
           ,IN_ATTACH_FILE_LOC     -- 첨부파일위치
           ,IN_REMARK              -- 비고
           ,NULL                   -- 사용시작일
           ,NULL                   -- 사용종료일
           ,'Y'                    -- 사용여부
           ,IN_TXN_USER_ID         -- 등록담당자
           ,SYSDATE             -- 등록일자
           ,IN_TXN_USER_ID         -- 수정담당자
           ,SYSDATE             -- 수정일자
        );
        EXCEPTION WHEN OTHERS THEN

            V_RUN_CODE := 'CD00-XXXA';
            V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                       || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
            RETURN;
        END;
        -- ---------------------------------------------------------------------
        -- 결과리턴
        -- - CD00-0055 데이터가 저장되었습니다.
        -- ---------------------------------------------------------------------
        OPEN OUT_CURSOR FOR
            SELECT 'CD00-0055'                FROM DUAL
            UNION ALL
            SELECT TO_CHAR(V_OTHER_HEADER_ID) FROM DUAL
            UNION ALL
            SELECT V_IN_OUT_ORDER_NO          FROM DUAL;
    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
            V_RUN_CODE := 'CD00-XXXX';
            V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                       || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

    END SAVE_MM4090H_OTHERS_INOUT_HEAD;

    -- -------------------------------------------------------------------------
    -- 자재기타입출고라인
    -- -------------------------------------------------------------------------
    PROCEDURE SAVE_MM4090D_OTHERS_INOUT_LINE(
        IN_INTERFACE_ID           IN  VARCHAR2    -- 인터페이스 ID
       ,IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_OTHER_HEADER_ID        IN  VARCHAR2    -- 기타입출고계획헤더 ID
       ,IN_SETTLE_LINE_ID         IN  VARCHAR2    -- 처리라인 ID
       ,IN_INADEQ_LINE_ID         IN  VARCHAR2    -- 품질판정라인 ID
       ,IN_YARDNO                 IN  VARCHAR2    -- 창고번호
       ,IN_TO_YARDNO              IN  VARCHAR2    -- 창고번호
       ,IN_LOCCD                  IN  VARCHAR2    -- 적재위치코드
       ,IN_LOT_NO                 IN  VARCHAR2    -- 로트번호
       ,IN_PALLET_NO              IN  VARCHAR2    -- 팔레트번호
       ,IN_BOX_NO                 IN  VARCHAR2    -- 박스번호
       ,IN_ITEM_TYPE              IN  VARCHAR2    -- 품목유형
       ,IN_PARTNO                 IN  VARCHAR2    -- 생산품번
       ,IN_VINCD                  IN  VARCHAR2    -- 차종코드
       ,IN_PNO                    IN  VARCHAR2    -- 고객품번
       ,IN_PROCCD                 IN  VARCHAR2    -- 공정코드
       ,IN_VENDCD                 IN  VARCHAR2    -- 입고업체코드
       ,IN_PLAN_QTY               IN  VARCHAR2    -- 입출고계획수량
       ,IN_MONEY_SETTLE_YN        IN  VARCHAR2    -- 대금정산여부
       ,IN_REQ_REMARK             IN  VARCHAR2    -- 요청비고
       ,IN_UCOST                  IN  VARCHAR2    -- 반품단가
       ,IN_COST                   IN  VARCHAR2    -- 반품금액
       ,IN_COST_INPUT_DIV         IN  VARCHAR2    -- 단가등록구분
       ,IN_MES_SEND_FLAG          IN  VARCHAR2    -- MES/IF여부
       -- ----------------------------------------------------------------------
       ,IN_MEASURE_TYPE           IN  VARCHAR2    -- 판정유형
       ,IN_PROC_TYPE              IN  VARCHAR2    -- 부적합유형
       --추가
       ,IN_TRANSIT_DATE           IN  VARCHAR2    -- 이동일자
       ,IN_IN_OUT_TYPE            IN  VARCHAR2    -- 입출고유형
       ,IN_TRANSIT_TYPE           IN  VARCHAR2    -- 이동유형
       ,IN_TRANSIT_TYPE_SUB       IN  VARCHAR2    -- 이동유형상세코드
       ,IN_TRANSIT_TYPE_NO        IN  VARCHAR2    -- 이동유형지시번호
       ,IN_TRANSIT_STATUS         IN  VARCHAR2    -- 자재이동상태
       ,IN_REMARK                 IN  VARCHAR2    -- 비고
       ,IN_VENDORCD               IN  VARCHAR2    -- 업체오더코드
       -------------------------------------------------------------------------
       ,IN_NOW_DATE               IN  VARCHAR2    -- 현재시간
       ,IN_TXN_USER_ID            IN  VARCHAR2    -- 사용자 ID
       ,IN_LANG_SET               IN  VARCHAR2    -- 언어코드
       ,IN_DATE_TYPE              IN  VARCHAR2    -- DATE FORMAT
       -------------------------------------------------------------------------
       ,OUT_CURSOR                OUT REF_CURSOR  -- OUT CURSOR
       -- ----------------------------------------------------------------------
    ) AS
        V_SYS_DATE                VARCHAR2(50);
        V_OTHER_LINE_ID           NUMBER;
        V_LINE_ID                 NUMBER;
        -- ---------------------------------------------------------------------
        V_PROC_QTY                NUMBER;
        V_ACCUM_QTY               NUMBER;
        V_RUN_EXCEPTION           EXCEPTION;
        V_VALID_ERROR             EXCEPTION;               -- 예외상황
        V_RUN_ERROR               EXCEPTION;
        V_RUN_CODE                VARCHAR2(20);
        V_RUN_MSG                 VARCHAR2(500);
        V_ROWCHK                  NUMBER;
        V_TRANS_DATE              VARCHAR2(10);
        V_TRANS_COUNT             NUMBER;
        V_ETC_TRANSNO             VARCHAR2(20);
        V_ROW_COUNT               NUMBER;
        V_TRANSIT_ID              MM4070.TRANSIT_ID%TYPE; -- 재고이동ID
        V_DIFF_QTY                NUMBER;
        V_PROC_RETURN             VARCHAR2(500);
        V_PROC_MSG                VARCHAR2(500);
        V_TRANS_CNT               mm2040.trans_cnt    %TYPE; -- 수불차수
        -- ---------------------------------------------------------------------
        V_NEXT_NO                 NUMBER;
        V_NEXT_ID                 NUMBER;
        V_DOC_NO                  VARCHAR2(20);
        V_RTNNO                   NUMBER;
        V_RTN_CNT                 NUMBER;

    BEGIN
        -- --------------------------------------------------------------------
        -- 임시 처리용
        -- --------------------------------------------------------------------
        BEGIN
          UPDATE MM4090_H A SET A.ETC_REASONCD = IN_PROC_TYPE
          WHERE  A.CORCD = IN_CORCD
          AND    A.BIZCD = IN_BIZCD
          AND    A.OTHER_HEADER_ID = TO_NUMBER(IN_OTHER_HEADER_ID)
          ;
        EXCEPTION
            WHEN OTHERS THEN
              NULL;
        END;
        -- ---------------------------------------------------------------------
        -- 필수값 체크
        -- ---------------------------------------------------------------------
        IF (IN_LANG_SET IS NULL OR IN_DATE_TYPE IS NULL) THEN
            -- -----------------------------------------------------------------
            -- 키 생성에 실패하였습니다.
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT 'MM00-0007' FROM DUAL
                UNION ALL
                SELECT 'DATE_TYPE'  FROM DUAL;
            RETURN;
        END IF;
        -- ---------------------------------------------------------------------
        -- 변수 치환
        -- ---------------------------------------------------------------------
        V_SYS_DATE := IN_NOW_DATE;
        V_PROC_QTY := 0;
        V_ROWCHK   := 0;
        -- ---------------------------------------------------------------------
        -- 동일 해더 같은 품번 있는지 체크
        -- ---------------------------------------------------------------------
        SELECT COUNT(*)
              ,MAX(MD.OTHER_LINE_ID)
        INTO   V_ROWCHK
              ,V_OTHER_LINE_ID
        FROM   MM4090_D MD
        WHERE  MD.OTHER_HEADER_ID = TO_NUMBER(IN_OTHER_HEADER_ID)
        AND    MD.PARTNO          = IN_PARTNO
        AND    MD.CORCD           = IN_CORCD
        AND    MD.BIZCD           = IN_BIZCD
        ;

        IF V_ROWCHK > 0 THEN
            BEGIN
                UPDATE MM4090_D MD
                SET    MD.PLAN_QTY = MD.PLAN_QTY + IN_PLAN_QTY
                     , MD.APPR_QTY = MD.APPR_QTY + IN_PLAN_QTY
                WHERE  MD.OTHER_LINE_ID = V_OTHER_LINE_ID
                AND    MD.PARTNO        = IN_PARTNO
                AND    MD.CORCD         = IN_CORCD
                AND    MD.BIZCD         = IN_BIZCD
                ;

            EXCEPTION
             WHEN V_RUN_EXCEPTION THEN
                 OPEN OUT_CURSOR FOR
                     SELECT V_RUN_CODE FROM DUAL
                     UNION ALL
                     SELECT V_RUN_MSG  FROM DUAL;
             WHEN OTHERS THEN
                 V_RUN_CODE := 'CD00-XXXA';
                 V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                            || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
                 -- -----------------------------------------------------------------
                 OPEN OUT_CURSOR FOR
                     SELECT V_RUN_CODE FROM DUAL
                     UNION ALL
                     SELECT V_RUN_MSG  FROM DUAL;
            END;
        ELSE
            -- ---------------------------------------------------------------------
            -- 라인 ID 채번
            -- ---------------------------------------------------------------------
            V_OTHER_LINE_ID := SEQ_MM4090_D.NEXTVAL;
            -- ---------------------------------------------------------------------
            -- 기타입출고계획라인
            -- ---------------------------------------------------------------------
            BEGIN
              INSERT INTO MM4090_D(
                  OTHER_LINE_ID       -- 기타입출고계획라인 ID
                 ,CORCD               -- 법인코드
                 ,BIZCD               -- 사업장코드
                 ,OTHER_HEADER_ID     -- 기타입출고계획헤더 ID
                 ,SETTLE_LINE_ID      -- 처리라인 ID
                 ,INADEQ_LINE_ID      -- 품질판정라인 ID
                 ,YARDNO              -- 창고번호
                 ,YARDNO_TO           -- TO_창고번호
                 ,LOCCD               -- 적재위치코드
                 ,LOT_NO              -- 로트번호
                 ,PALLET_NO           -- 팔레트번호
                 ,BOX_NO              -- 박스번호
                 ,ITEM_TYPE           -- 품목유형
                 ,PARTNO              -- 생산품번
                 ,VINCD               -- 차종코드
                 ,PNO                 -- 고객품번
                 ,PROCCD              -- 공정코드
                 ,VENDCD              -- 입고업체코드
                 ,PLAN_QTY            -- 입출고계획수량
                 ,UCOST               -- 반품단가
                 ,COST                -- 반품금액
                 ,COST_INPUT_DIV      -- 단가등록구분
                 ,APPR_DATE           -- 승인일자
                 ,APPR_QTY            -- 입출고승인수량
                 ,IN_OUT_QTY          -- 입출고수량
                 ,IN_OUT_DEPT         -- 입출고부서
                 ,IN_OUT_USER_ID      -- 입출고담당자
                 ,IN_OUT_STATUS       -- 입출고상태
                 ,MONEY_SETTLE_YN     -- 대금정산여부
                 ,MES_IF_FLAG         -- MES전송여부
                 ,PRINT_FLAG          -- 출력여부
                 ,QA_YN               -- QAIF여부
                 ,REQ_REMARK          -- 요청비고
                 ,TXN_REMARK          -- 처리비고
                 ,INTERFACE_ID        -- 인터페이스 ID
                 ,START_DATE          -- 사용시작일
                 ,END_DATE            -- 사용종료일
                 ,USE_FLAG            -- 사용여부
                 ,INPUT_USER_ID       -- 최초등록자
                 ,INPUT_DATE          -- 최초등록일
                 ,EDIT_USER_ID        -- 최종등록자
                 ,EDIT_DATE           -- 최종등록일
                 ,RESERVE01           -- 판정유형
                 ,APPR_EMPNO          -- 승인자
              )
              VALUES(
                  V_OTHER_LINE_ID     -- 기타입출고계획라인 ID
                 ,IN_CORCD            -- 법인코드
                 ,IN_BIZCD            -- 사업장코드
                 ,TO_NUMBER(IN_OTHER_HEADER_ID)  -- 기타입출고계획헤더 ID
                 ,IN_SETTLE_LINE_ID   -- 처리라인 ID
                 ,IN_INADEQ_LINE_ID   -- 품질판정라인 ID
                 ,IN_YARDNO           -- 창고번호
                 ,IN_TO_YARDNO        -- TO창고번호
                 ,IN_LOCCD            -- 적재위치코드
                 ,IN_LOT_NO           -- 로트번호
                 ,IN_PALLET_NO        -- 팔레트번호
                 ,IN_BOX_NO           -- 박스번호
                 ,IN_ITEM_TYPE        -- 품목유형
                 ,IN_PARTNO           -- 생산품번
                 ,IN_VINCD            -- 차종코드
                 ,IN_PNO              -- 고객품번
                 ,IN_PROCCD           -- 공정코드
                 ,IN_VENDCD           -- 입고업체코드
                 ,IN_PLAN_QTY         -- 입출고계획수량
                 ,IN_UCOST            -- 반품단가
                 ,IN_COST             -- 반품금액
                 ,IN_COST_INPUT_DIV   -- 단가등록구분
                 ,TO_DATE(TO_CHAR(SYSDATE, 'YYYY-MM-DD'), 'YYYY-MM-DD')
                 ,IN_PLAN_QTY         -- 입출고승인수량
                 ,DECODE(IN_MES_SEND_FLAG, 'Y', NULL, 'N', IN_PLAN_QTY)         -- 입출고수량
                 ,NULL                -- 입출고부서
                 ,IN_TXN_USER_ID      -- 입출고담당자
                 ,'B'                 -- 입출고상태
                 ,IN_MONEY_SETTLE_YN  -- 대금정산여부
                 --,IN_MES_SEND_FLAG    -- MES전송여부
                 ,'Y'                 -- MES전송여부
                 ,'N'                 -- 출력여부
                 ,'N'                 -- QAIF여부
                 ,IN_REQ_REMARK       -- 요청비고
                 ,IN_REQ_REMARK       -- 처리비고
                 ,IN_INTERFACE_ID     -- 인터페이스 ID
                 ,NULL                -- 사용시작일
                 ,NULL                -- 사용종료일
                 ,'Y'                 -- 사용여부
                 ,IN_TXN_USER_ID      -- 등록담당자
                 ,SYSDATE             -- 등록일자
                 ,IN_TXN_USER_ID      -- 수정담당자
                 ,SYSDATE             -- 수정일자
                 ,IN_MEASURE_TYPE     -- 판정유형
                 ,IN_TXN_USER_ID      -- 승인자
              );

          EXCEPTION
            WHEN V_RUN_EXCEPTION THEN
                OPEN OUT_CURSOR FOR
                    SELECT V_RUN_CODE FROM DUAL
                    UNION ALL
                    SELECT V_RUN_MSG  FROM DUAL;
            WHEN OTHERS THEN
                V_RUN_CODE := 'CD00-XXXA';
                V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                           || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
                -- -----------------------------------------------------------------
                OPEN OUT_CURSOR FOR
                    SELECT V_RUN_CODE FROM DUAL
                    UNION ALL
                    SELECT V_RUN_MSG  FROM DUAL;

           END;
       END IF;

       -- -----------------------------------------------------------------
       -- LINE_ID 채번
       -- -----------------------------------------------------------------
       V_LINE_ID := SEQ_MM4090_L.NEXTVAL;

       -- -----------------------------------------------------------------
       -- 기타입출고 라인,품질판정라인 매핑 생성
       -- -----------------------------------------------------------------
       BEGIN
          INSERT INTO MM4090_L(
              LINE_ID             -- 라인_ID
             ,INADEQ_LINE_ID      -- 기타입출고계획라인_ID
             ,OTHER_LINE_ID       -- 품질판정라인_ID
             ,CORCD               -- 법인코드
             ,BIZCD               -- 사업장코드
             ,ETC_REASONCD        -- 수불처리유형코드
             ,REQ_QTY             -- 요청수량(지시수량)
             ,RESULT_QTY          -- 실적수량
          )
          VALUES(
              V_LINE_ID
             ,IN_INADEQ_LINE_ID
             ,V_OTHER_LINE_ID
             ,IN_CORCD
             ,IN_BIZCD
             ,IN_PROC_TYPE
             ,IN_PLAN_QTY
             ,0
          );

      EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
            V_RUN_CODE := 'CD00-XXXA';
            V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                       || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

        END;

        -- -------------------------------------------------------------------------
        -- MES전송
        -- -------------------------------------------------------------------------
        send_interface(in_corcd            => IN_CORCD
                      ,in_bizcd            => IN_BIZCD
                      ,in_other_line_id    => v_other_line_id
                      ,in_transaction_code => CASE IN_PROC_TYPE WHEN 'O80' THEN 'SNDE'
                                                                WHEN 'O90' THEN 'SNDE'
                                                                WHEN 'O50' THEN 'SNDE'
                                                                WHEN 'O20' THEN 'SNDB'
                                                                WHEN 'O70' THEN 'SNDB'
                                                                ELSE 'SNDB' END
                      ,in_txn_user_id      => IN_TXN_USER_ID
                      ,in_txn_date         => SYSDATE
                      ,in_date_type        => in_date_type
                      ,out_return_code     => V_PROC_RETURN
                      ,out_return_msg      => V_PROC_MSG
                      );

        IF (V_PROC_RETURN != 'S') THEN
            RAISE v_run_error;
        END IF;

        -- ---------------------------------------------------------------------
        -- 결과리턴
        -- - CD00-0055 데이터가 저장되었습니다
        -- ---------------------------------------------------------------------
        OPEN OUT_CURSOR FOR
            SELECT 'CD00-0055'               FROM DUAL
            UNION ALL
            SELECT TO_CHAR(V_OTHER_LINE_ID ) FROM DUAL;
    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
          ROLLBACK;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
          ROLLBACK;
            V_RUN_CODE := 'CD00-XXXX';
            V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                       || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

    END SAVE_MM4090D_OTHERS_INOUT_LINE;
/*
    -- -------------------------------------------------------------------------
    -- 자재기타입출고지시
    -- -------------------------------------------------------------------------
    PROCEDURE SAVE_MM2040_OTHERS_INOUT_ORDER(
        IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_OTHER_LINE_ID          IN  VARCHAR2    -- 기타입출고계획라인 ID
       ,IN_TRANS_CNT              IN  VARCHAR2    -- 수불차수
       -------------------------------------------------------------------------
       ,IN_TXN_USER_ID            IN  VARCHAR2    -- 사용자 ID
       ,IN_DATE_TYPE              IN  VARCHAR2    -- DATE FORMAT
       -------------------------------------------------------------------------
       ,OUT_CURSOR                OUT REF_CURSOR  -- OUT CURSOR
       -- ----------------------------------------------------------------------
    ) AS

        V_TRANS_DATE              VARCHAR2(10);
        V_TRANS_COUNT             NUMBER;
        V_ETC_TRANSNO             VARCHAR2(20);
        -- ---------------------------------------------------------------------
        V_RUN_EXCEPTION           EXCEPTION;
        V_RUN_CODE                VARCHAR2(20);
        V_RUN_MSG                 VARCHAR2(500);
    BEGIN

        -- ---------------------------------------------------------------------
        -- 수불일자 수집
        -- ---------------------------------------------------------------------
        SELECT TO_CHAR(NVL(MAX(MMH.TRANS_DATE),MAX(MMD.APPR_DATE)), IN_DATE_TYPE)
        INTO   V_TRANS_DATE
        FROM   MM4090_D MMD
             , MM4090_H MMH
        WHERE  MMD.OTHER_LINE_ID = IN_OTHER_LINE_ID
        AND    MMH.OTHER_HEADER_ID = MMD.OTHER_HEADER_ID;

        -- ---------------------------------------------------------------------
        -- 수불차수 수집
        -- ---------------------------------------------------------------------
        IF (IN_TRANS_CNT IS NULL) THEN
            V_TRANS_COUNT := PKG_MM_QS_IF.FN_GET_TRANS_CNT(PI_COMPANY_CODE => IN_CORCD
                                                          ,PI_BIZ_CODE     => IN_BIZCD
                                                          ,PI_TRANS_DATE   => V_TRANS_DATE
                                                          );
        ELSE
            V_TRANS_COUNT := IN_TRANS_CNT;
        END IF;

        -- ---------------------------------------------------------------------
        -- 기타입출고 (MM2040)
        -- ---------------------------------------------------------------------
        INSERT INTO MM2040(
            CORCD                      -- 법인코드
           ,BIZCD                      -- 사업장코드
           ,ETC_TRANSNO                -- 기타수불번호
           ,TRANS_DATE                 -- 수불일자
           ,TRANS_CNT                  -- 수불차수
           ,IO_DIV                     -- 입출고구분
           ,YARDNO                     -- 창고번호
           ,PARTNO                     -- 생산품번
           ,MAT_TYPE                   -- 자재유형
           ,VINCD                      -- 차종코드
           ,LINECD                     -- 라인코드
           ,VENDORCD                   -- 거래처 고객코드
           ,TRANS_QTY                  -- 수불수량
           ,ETC_REASONCD               -- 발생사유코드
           ,MONEY_SETTLE_YN            -- 대금정산여부
           ,JOB_TYPE                   -- 업무유형
           ,LOTNO                      -- LOT NO
           ,TRANS_EMPNO                -- 수불담당자
           ,VENDCD                     -- 입고업체코드
           ,REQT_VENDCD                -- 신청업체
           ,REQT_LINECD                -- 신청부서
           ,REQT_MAN                   -- 신청자이름
           ,REMARK                     -- 비고
           ,TRANSCD                    -- 수불유형코드
           ,RCV_YN                     -- 입고처리여부
           ,PID                        -- HEPS연동KEY
           ,INV_INSPECTNO              -- 실사재고번호
           ,UPDATE_DATE                -- 최종수정일
           ,UPDATE_ID                  -- 최종수정자
           ,PROCCD                     -- 공정코드
           ,UCOST                      -- 반품단가
           ,COST                       -- 반품금액
           ,COST_INPUT_DIV             -- 단가등록구분
           ,INSERT_DATE                -- 최초등록일
           ,INSERT_ID                  -- 최초등록자
           ,QA_YN                      -- QAIF여부
           ,OUT_NO                     -- 출고번호
           ,OUT_DATE                   -- 출고일자
           ,WORKORDER                  -- 작업지시번호
           ,LOCCD                      -- 적재위치코드
           ,OUT_REMARK                 -- 출고 비고
           ,OUT_QTY                    -- 출고 수량
           ,REQT_DATE                  -- 출고 요청일
           ,REQT_VEND_NAME             -- 출고 거래처명
           ,REQT_VEND_MAN              -- 출고 거래처담당자
           ,OTHER_LINE_ID              -- 기타입출고계획라인 ID
           ,PALLET_NO                  -- 팔레트번호
           ,BOX_NO                     -- 박스번호
        )
        SELECT IN_CORCD                -- 법인코드
              ,IN_BIZCD                -- 사업장코드
              ,V_ETC_TRANSNO           -- 기타수불번호
              ,V_TRANS_DATE            -- 수불일자
              ,V_TRANS_COUNT           -- 수불차수
              ,MMH.IN_OUT_TYPE         -- 입출고구분
              ,MMD.YARDNO              -- 창고번호
              ,MMD.PARTNO              -- 생산품번
              ,MMD.ITEM_TYPE           -- 자재유형
              ,NVL(MMD.VINCD, 'A3ZZ')  -- 차종코드
              ,MMH.LINECD              -- 라인코드
              ,MMH.VENDORCD            -- 거래처 고객코드
              ,MMD.APPR_QTY            -- 수불수량 ( 승인수량 )
              ,MMH.ETC_REASONCD        -- 발생사유코드
              ,MMD.MONEY_SETTLE_YN     -- 대금정산여부
              ,MMH.JOB_TYPE            -- 업무유형
              ,NULL                    -- LOT NO
              ,MMD.IN_OUT_USER_ID      -- 수불담당자
              ,MMD.VENDCD              -- 입고업체코드
              ,MMH.REQUEST_VEND        -- 신청업체
              ,MMH.REQUEST_DEPT        -- 신청부서
              ,MMH.REQUEST_USER_ID     -- 신청자이름
              ,MMD.TXN_REMARK          -- 비고
              ,M70.TRANSCD             -- 수불유형코드
              ,'N'                     -- 입고처리여부
              ,NULL                    -- HEPS연동KEY
              ,NULL                    -- 실사재고번호
              ,V_TRANS_DATE            -- 최종수정일
              ,IN_TXN_USER_ID          -- 최종수정자
              ,MMD.PROCCD              -- 공정코드
              ,MMD.UCOST               -- 반품단가
              ,MMD.COST                -- 반품금액
              ,MMD.COST_INPUT_DIV      -- 단가등록구분
              ,V_TRANS_DATE            -- 최초등록일
              ,IN_TXN_USER_ID          -- 최초등록자
              ,MMD.QA_YN               -- QAIF여부
              ,NULL                    -- 출고번호
              ,NULL                    -- 출고일자
              ,NULL                    -- 작업지시번호
              ,NULL                    -- 적재위치코드
              ,NULL                    -- 출고 비고
              ,NULL                    -- 출고 수량
              ,NULL                    -- 출고 요청일
              ,NULL                    -- 출고 거래처명
              ,NULL                    -- 출고 거래처담당자
              ,MMD.OTHER_LINE_ID       -- 기타입출고계획라인 ID
              ,NULL                    -- 팔레트번호
              ,MMD.BOX_NO              -- 박스번호
        FROM   MM4090_H MMH
              ,MM4090_D MMD
              ,CD3070   M70
        WHERE  MMD.OTHER_LINE_ID   = IN_OTHER_LINE_ID
        AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID
        AND    MMH.CORCD           = M70.CORCD
        AND    MMH.ETC_REASONCD    = M70.ETC_REASONCD;

        IF (V_RUN_CODE != 'S') THEN
            RAISE V_RUN_EXCEPTION;
        END IF;
    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
            V_RUN_CODE := 'CD00-XXXX';
            V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                       || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

    END SAVE_MM2040_OTHERS_INOUT_ORDER;

    -- -------------------------------------------------------------------------
    -- 자재기타입출고실적
    -- -------------------------------------------------------------------------
    PROCEDURE SAVE_MM2040_OTHERS_INOUT_ACT(
        IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_OTHER_LINE_ID          IN  VARCHAR2    -- 기타입출고계획라인 ID
       ,IN_TRANS_CNT              IN  VARCHAR2    -- 수불차수
       -------------------------------------------------------------------------
       ,IN_TXN_USER_ID            IN  VARCHAR2    -- 사용자 ID
       ,IN_DATE_TYPE              IN  VARCHAR2    -- DATE FORMAT
       -------------------------------------------------------------------------
       ,OUT_CURSOR                OUT REF_CURSOR  -- OUT CURSOR
       ,OUT_RETURN_CODE           OUT VARCHAR2  -- 처리결과코드
       ,OUT_RETURN_MSG            OUT VARCHAR2 -- 처리결과메시지
       -- ----------------------------------------------------------------------
    ) AS

        V_TRANS_DATE              VARCHAR2(10);
        V_TRANS_COUNT             NUMBER;
        V_ETC_TRANSNO             VARCHAR2(20);
        -- ---------------------------------------------------------------------
        V_RUN_EXCEPTION           EXCEPTION;
        V_RUN_CODE                VARCHAR2(20);
        V_RUN_MSG                 VARCHAR2(500);
    BEGIN

        -- ---------------------------------------------------------------------
        -- 수불일자 수집
        -- ---------------------------------------------------------------------
        SELECT TO_CHAR(NVL(MAX(MMH.TRANS_DATE),MAX(MMD.APPR_DATE)), IN_DATE_TYPE)
        INTO   V_TRANS_DATE
        FROM   MM4090_D MMD
             , MM4090_H MMH
        WHERE  MMD.OTHER_LINE_ID = IN_OTHER_LINE_ID
        AND    MMH.OTHER_HEADER_ID = MMD.OTHER_HEADER_ID;

        -- ---------------------------------------------------------------------
        -- 수불차수 수집
        -- ---------------------------------------------------------------------
        IF (IN_TRANS_CNT IS NULL) THEN
            V_TRANS_COUNT := PKG_MM_QS_IF.FN_GET_TRANS_CNT(PI_COMPANY_CODE => IN_CORCD
                                                          ,PI_BIZ_CODE     => IN_BIZCD
                                                          ,PI_TRANS_DATE   => V_TRANS_DATE
                                                          );
        ELSE
            V_TRANS_COUNT := IN_TRANS_CNT;
        END IF;
        -- ---------------------------------------------------------------------
        -- 기타입출고번호 생성
        -- ---------------------------------------------------------------------
        SELECT NVL(MAX(m40.etc_transno), 0) + 1
        INTO   V_ETC_TRANSNO
        FROM   mm2040 m40
        WHERE  m40.corcd  = in_corcd
        AND    m40.bizcd  = in_bizcd;

        -- ---------------------------------------------------------------------
        -- 기타입출고 (MM2040)
        -- ---------------------------------------------------------------------
        INSERT INTO MM2040(
            CORCD                      -- 법인코드
           ,BIZCD                      -- 사업장코드
           ,ETC_TRANSNO                -- 기타수불번호
           ,TRANS_DATE                 -- 수불일자
           ,TRANS_CNT                  -- 수불차수
           ,IO_DIV                     -- 입출고구분
           ,YARDNO                     -- 창고번호
           ,PARTNO                     -- 생산품번
           ,MAT_TYPE                   -- 자재유형
           ,VINCD                      -- 차종코드
           ,LINECD                     -- 라인코드
           ,VENDORCD                   -- 거래처 고객코드
           ,TRANS_QTY                  -- 수불수량
           ,ETC_REASONCD               -- 발생사유코드
           ,MONEY_SETTLE_YN            -- 대금정산여부
           ,JOB_TYPE                   -- 업무유형
           ,LOTNO                      -- LOT NO
           ,TRANS_EMPNO                -- 수불담당자
           ,VENDCD                     -- 입고업체코드
           ,REQT_VENDCD                -- 신청업체
           ,REQT_LINECD                -- 신청부서
           ,REQT_MAN                   -- 신청자이름
           ,REMARK                     -- 비고
           ,TRANSCD                    -- 수불유형코드
           ,RCV_YN                     -- 입고처리여부
           ,PID                        -- HEPS연동KEY
           ,INV_INSPECTNO              -- 실사재고번호
           ,UPDATE_DATE                -- 최종수정일
           ,UPDATE_ID                  -- 최종수정자
           ,PROCCD                     -- 공정코드
           ,UCOST                      -- 반품단가
           ,COST                       -- 반품금액
           ,COST_INPUT_DIV             -- 단가등록구분
           ,INSERT_DATE                -- 최초등록일
           ,INSERT_ID                  -- 최초등록자
           ,QA_YN                      -- QAIF여부
           ,OUT_NO                     -- 출고번호
           ,OUT_DATE                   -- 출고일자
           ,WORKORDER                  -- 작업지시번호
           ,LOCCD                      -- 적재위치코드
           ,OUT_REMARK                 -- 출고 비고
           ,OUT_QTY                    -- 출고 수량
           ,REQT_DATE                  -- 출고 요청일
           ,REQT_VEND_NAME             -- 출고 거래처명
           ,REQT_VEND_MAN              -- 출고 거래처담당자
           ,OTHER_LINE_ID              -- 기타입출고계획라인 ID
           ,PALLET_NO                  -- 팔레트번호
           ,BOX_NO                     -- 박스번호
        )
        SELECT IN_CORCD                -- 법인코드
              ,IN_BIZCD                -- 사업장코드
              ,V_ETC_TRANSNO           -- 기타수불번호
              ,V_TRANS_DATE            -- 수불일자
              ,V_TRANS_COUNT           -- 수불차수
              ,MMH.IN_OUT_TYPE         -- 입출고구분
              ,MMD.YARDNO              -- 창고번호
              ,MMD.PARTNO              -- 생산품번
              ,MMD.ITEM_TYPE           -- 자재유형
              ,NVL(MMD.VINCD, 'A3ZZ')  -- 차종코드
              ,MMH.LINECD              -- 라인코드
              ,MMH.VENDORCD            -- 거래처 고객코드
              ,MMD.APPR_QTY            -- 수불수량 ( 승인수량 )
              ,MMH.ETC_REASONCD        -- 발생사유코드
              ,MMD.MONEY_SETTLE_YN     -- 대금정산여부
              ,MMH.JOB_TYPE            -- 업무유형
              ,NULL                    -- LOT NO
              ,MMD.IN_OUT_USER_ID      -- 수불담당자
              ,MMD.VENDCD              -- 입고업체코드
              ,MMH.REQUEST_VEND        -- 신청업체
              ,MMH.REQUEST_DEPT        -- 신청부서
              ,MMH.REQUEST_USER_ID     -- 신청자이름
              ,MMD.TXN_REMARK          -- 비고
              ,M70.TRANSCD             -- 수불유형코드
              ,'N'                     -- 입고처리여부
              ,NULL                    -- HEPS연동KEY
              ,NULL                    -- 실사재고번호
              ,SYSDATE                 -- 최종수정일
              ,IN_TXN_USER_ID          -- 최종수정자
              ,MMD.PROCCD              -- 공정코드
              ,MMD.UCOST               -- 반품단가
              ,MMD.COST                -- 반품금액
              ,MMD.COST_INPUT_DIV      -- 단가등록구분
              ,SYSDATE                 -- 최초등록일
              ,IN_TXN_USER_ID          -- 최초등록자
              ,MMD.QA_YN               -- QAIF여부
              ,NULL                    -- 출고번호
              ,NULL                    -- 출고일자
              ,NULL                    -- 작업지시번호
              ,NULL                    -- 적재위치코드
              ,NULL                    -- 출고 비고
              ,NULL                    -- 출고 수량
              ,NULL                    -- 출고 요청일
              ,NULL                    -- 출고 거래처명
              ,NULL                    -- 출고 거래처담당자
              ,MMD.OTHER_LINE_ID       -- 기타입출고계획라인 ID
              ,NULL                    -- 팔레트번호
              ,MMD.BOX_NO              -- 박스번호
        FROM   MM4090_H MMH
              ,MM4090_D MMD
              ,CD3070   M70
        WHERE  MMD.OTHER_LINE_ID   = IN_OTHER_LINE_ID
        AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID
        AND    MMH.CORCD           = M70.CORCD
        AND    MMH.ETC_REASONCD    = M70.ETC_REASONCD;

         OPEN OUT_CURSOR FOR
            SELECT 'CD00-0055'               FROM DUAL
            UNION ALL
            SELECT TO_CHAR(V_ETC_TRANSNO ) FROM DUAL;
    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
           OUT_RETURN_CODE := V_RUN_CODE;
           OUT_RETURN_MSG := V_RUN_MSG;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
            V_RUN_CODE := 'CD00-XXXX';
            V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                       || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
             OUT_RETURN_CODE := V_RUN_CODE;
             OUT_RETURN_MSG := V_RUN_MSG;
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

    END SAVE_MM2040_OTHERS_INOUT_ACT;

    -- -------------------------------------------------------------------------
    -- 창고간이동 TXN
    -- -------------------------------------------------------------------------
    PROCEDURE SAVE_MM4075_MOVE_ORDER(
        IN_CORCD              IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD              IN  VARCHAR2    -- 사업장코드
       ,IN_REGIST_USER_ID     IN  VARCHAR2    -- 담당자_ID
       ,IN_REQUEST_STATUS     IN  VARCHAR2    -- 요청상태
       ,IN_FROM_YARDNO        IN  VARCHAR2    -- FROM_창고번호
       ,IN_FROM_LOCCD         IN  VARCHAR2    -- FROM_적재위치코드
       ,IN_FROM_LOT_NO        IN  VARCHAR2    -- FROM_로트번호
       ,IN_FROM_PALLET_NO     IN  VARCHAR2    -- FROM_팔레트번호
       ,IN_PARTNO             IN  VARCHAR2    -- 생산품번
       ,IN_JOB_TYPE           IN  VARCHAR2    -- 업무유형
       ,IN_ITEM_TYPE          IN  VARCHAR2    -- 폼목유형
       ,IN_VINCD              IN  VARCHAR2    -- 차종
       ,IN_PROCCD             IN  VARCHAR2    -- 공정코드
       ,IN_TRANSIT_QTY        IN  VARCHAR2    -- 이동수량
       ,IN_TO_YARDNO          IN  VARCHAR2    -- TO_창고번호
       ,IN_TO_LOCCD           IN  VARCHAR2    -- TO_저장위치
       ,IN_TO_LOT_NO          IN  VARCHAR2    -- TO_로트번호
       ,IN_TO_PALLET_NO       IN  VARCHAR2    -- TO_팔레트번호
       ,IN_MES_SEND_FLAG      IN  VARCHAR2    -- MES전송여부
       ,IN_REMARK             IN  VARCHAR2    -- 비고
       ,IN_OTHER_LINE_ID      IN  VARCHAR2    -- 기타출고 라인ID
       ,IN_INADEQ_LINE_ID     IN  VARCHAR2    -- 품질판정라인 ID
       -------------------------------------------------------------------------
       ,IN_NOW_DATE               IN  VARCHAR2    -- 현재시간
       ,IN_TXN_USER_ID        IN  VARCHAR2    -- 사용자 ID
       ,IN_LANG_SET           IN  VARCHAR2    -- 언어코드
       ,IN_DATE_TYPE          IN  VARCHAR2    -- DATE FORMAT
       -------------------------------------------------------------------------
       ,OUT_CURSOR            OUT REF_CURSOR  -- OUT CURSOR
    ) AS
        -- ---------------------------------------------------------------------
        -- BASIC 변수 선언
        -- ---------------------------------------------------------------------
        V_CORCD                VARCHAR2(10) ;  -- 법인코드
        V_BIZCD                VARCHAR2(10) ;  -- 사업장코드
        V_SYS_DATE             DATE         ;
        V_TXN_USE_ID           VARCHAR2(100);  -- 사용자 ID
        -- ---------------------------------------------------------------------
        -- 변수 선언
        -- ---------------------------------------------------------------------
        V_STOCK_TRANSIT_ID     MM4075.STOCK_TRANSIT_ID  %TYPE;  -- 이동지시 ID
        V_IQC_LINE_ID          MM4075.IQC_LINE_ID       %TYPE;  -- 수입검사라인 ID
        V_INADEQ_LINE_ID       MM4075.INADEQ_LINE_ID    %TYPE;  -- 품질판정라인 ID
        V_STOCK_TRANSIT_NO     MM4075.STOCK_TRANSIT_NO  %TYPE;  -- 이동지시번호
        V_STOCK_TRANSIT_TYPE   MM4075.STOCK_TRANSIT_TYPE%TYPE;  -- 이동지시번호
        V_REGIST_DATE          MM4075.REGIST_DATE       %TYPE;  -- 등록일자
        V_REGIST_USER_ID       MM4075.REGIST_USER_ID    %TYPE;  -- 담당자 ID
        V_REQUEST_STATUS       MM4075.REQUEST_STATUS    %TYPE;  -- 요청상태
        V_FROM_YARDNO          MM4075.FROM_YARDNO       %TYPE;  -- FROM_창고번호
        V_FROM_LOCCD           MM4075.FROM_LOCCD        %TYPE;  -- FROM_적재위치코드
        V_FROM_LOT_NO          MM4075.FROM_LOT_NO       %TYPE;  -- FROM_로트번호
        V_FROM_PALLET_NO       MM4075.FROM_PALLET_NO    %TYPE;  -- FROM_팔레트번호
        V_FROM_BOX_NO          MM4075.FROM_BOX_NO       %TYPE;  -- FROM_박스번호
        V_PARTNO               MM4075.PARTNO            %TYPE;  -- 생산품번
        V_JOB_TYPE             MM4075.JOB_TYPE          %TYPE;  -- 업무유형
        V_ITEM_TYPE            MM4075.ITEM_TYPE         %TYPE;  -- 폼목유형
        V_VINCD                MM4075.VINCD             %TYPE;  -- 차종
        V_PROCCD               MM4075.PROCCD            %TYPE;  -- 공정코드
        V_TRANSIT_ORD_QTY      MM4075.TRANSIT_ORD_QTY   %TYPE;  -- 이동지시수량
        V_TO_YARDNO            MM4075.TO_YARDNO         %TYPE;  -- TO_창고번호
        V_TO_LOCCD             MM4075.TO_LOCCD          %TYPE;  -- TO_저장위치
        V_TO_LOT_NO            MM4075.TO_LOT_NO         %TYPE;  -- TO_로트번호
        V_TO_PALLET_NO         MM4075.TO_PALLET_NO      %TYPE;  -- TO_팔레트번호
        V_TO_BOX_NO            MM4075.TO_BOX_NO         %TYPE;  -- TO_박스번호
        V_MES_SEND_FLAG        MM4075.MES_SEND_FLAG     %TYPE;  -- MES전송여부
        V_INTERFACE_ID         MM4075.INTERFACE_ID      %TYPE;  -- 인터페이스 ID
        V_REMARK               MM4075.REMARK            %TYPE;  -- 비고
        -- ---------------------------------------------------------------------
        V_REQUIRED_LOC_CD      VARCHAR2(50) ;          -- LOCATION 필수여부
        V_REQUIRED_LOT_NO      VARCHAR2(50) ;          -- LOT NO 필수여부
        V_REQUIRED_PALLET_NO   VARCHAR2(50) ;          -- PALLET NO 필수여부
        V_DEFAULT_LOC_CD       VARCHAR2(50) ;          -- DEFAULT LOCATION
        V_DEFAULT_LOT_NO       VARCHAR2(50) ;          -- DEFAULT LOT NO
        V_DEFAULT_PALLET_NO    VARCHAR2(50) ;          -- DEFAULT PALLET NO
        -- ---------------------------------------------------------------------
        V_TXN_DATE             VARCHAR2(10);            -- 처리일자
        -- ---------------------------------------------------------------------
        -- 리턴 메세지
        -- ---------------------------------------------------------------------
        V_RUN_CODE             VARCHAR2(100);           -- 처리결과코드
        V_RUN_MSG              VARCHAR2(1000);          -- 처리결과메시지
        -- ---------------------------------------------------------------------
        -- EXCEPTION
        -- ---------------------------------------------------------------------
        V_RUN_EXCEPTION        EXCEPTION;               -- 예외상황
    BEGIN
        -- ---------------------------------------------------------------------
        -- 필수값 체크
        -- ---------------------------------------------------------------------
        IF (IN_LANG_SET IS NULL OR IN_DATE_TYPE IS NULL) THEN
            OPEN OUT_CURSOR FOR
            SELECT 'MM-ERR-0001'
                  ,'CAN NOT FOUND LANG_SET OR DATE_TYPE!'
            FROM   DUAL;
            RETURN;
        END IF;

        -- ---------------------------------------------------------------------
        -- 변수 치환
        -- ---------------------------------------------------------------------
        V_SYS_DATE        := IN_NOW_DATE;
        V_TXN_USE_ID      := TRIM(IN_TXN_USER_ID);
        -- ---------------------------------------------------------------------
        SELECT TO_CHAR(IN_NOW_DATE,IN_DATE_TYPE)
        INTO   V_TXN_DATE
        FROM   DUAL;

        -- ---------------------------------------------------------------------
        V_CORCD           := IN_CORCD;
        V_BIZCD           := IN_BIZCD;
        V_REGIST_USER_ID  := TRIM     (IN_REGIST_USER_ID);  -- 담당자 ID
        V_REQUEST_STATUS  := TRIM     (IN_REQUEST_STATUS);  -- 요청상태
        V_FROM_YARDNO     := TRIM     (IN_FROM_YARDNO   );  -- FROM_창고번호
        V_FROM_LOCCD      := TRIM     (IN_FROM_LOCCD    );  -- FROM_적재위치코드
        V_FROM_LOT_NO     := TRIM     (IN_FROM_LOT_NO   );  -- FROM_로트번호
        V_FROM_PALLET_NO  := TRIM     (IN_FROM_PALLET_NO);  -- FROM_팔레트번호
        V_PARTNO          := TRIM     (IN_PARTNO        );  -- 생산품번
        V_JOB_TYPE        := TRIM     (IN_JOB_TYPE      );  -- 업무유형
        V_ITEM_TYPE       := TRIM     (IN_ITEM_TYPE     );  -- 폼목유형
        V_VINCD           := TRIM     (IN_VINCD         );  -- 차종
        V_PROCCD          := TRIM     (IN_PROCCD        );  -- 공정코드
        V_TRANSIT_ORD_QTY := TO_NUMBER(IN_TRANSIT_QTY   );  -- 이동수량
        V_TO_YARDNO       := TRIM     (IN_TO_YARDNO     );  -- TO_창고번호
        V_TO_LOCCD        := TRIM     (IN_TO_LOCCD      );  -- TO_저장위치
        V_TO_LOT_NO       := TRIM     (IN_TO_LOT_NO     );  -- TO_로트번호
        V_TO_PALLET_NO    := TRIM     (IN_TO_PALLET_NO  );  -- TO_팔레트번호
        V_MES_SEND_FLAG   := TRIM     (IN_MES_SEND_FLAG );  -- MES전송여부
        V_REMARK          := TRIM     (IN_REMARK        );  -- 비고
        -- ---------------------------------------------------------------------
        -- 사업장별 설정 추출.
        -- DEFAULT LOCATION, LOT_NO, PALLET_NO 수집
        -- ---------------------------------------------------------------------
        V_REQUIRED_LOC_CD    := PKG_SD_COMMON.GET_REQ_LOC_FLAG   (IN_CORCD, IN_BIZCD); -- LOCATION 필수여부
        V_REQUIRED_LOT_NO    := PKG_SD_COMMON.GET_REQ_LOT_FLAG   (IN_CORCD, IN_BIZCD); -- LOT NO 필수여부
        V_REQUIRED_PALLET_NO := PKG_SD_COMMON.GET_REQ_PALLET_FLAG(IN_CORCD, IN_BIZCD); -- PALLET NO 필수여부
        V_DEFAULT_LOC_CD     := PKG_SD_COMMON.GET_DEF_LOC_NO     (IN_CORCD, IN_BIZCD); -- DEFAULT LOCATION
        V_DEFAULT_LOT_NO     := PKG_SD_COMMON.GET_DEF_LOT_NO     (IN_CORCD, IN_BIZCD); -- DEFAULT LOT NO
        V_DEFAULT_PALLET_NO  := PKG_SD_COMMON.GET_DEF_PALLET_NO  (IN_CORCD, IN_BIZCD); -- DEFAULT PALLET NO
        -- ---------------------------------------------------------------------
        -- 창고관련 정보지정(LOCATION, LOT NO, PALLET NO)
        -- 1. 필수여부가 N인 경우는 강제로 DEFAULT VALUE 설정.
        -- 2. 해당 VALUE 값이 NULL인 경우 DEFAULT VALUE 설정.
        -- ---------------------------------------------------------------------
        -- 1. 필수여부가 N인 경우는 강제로 DEFAULT VALUE 설정.
        -- ---------------------------------------------------------------------
        IF (V_REQUIRED_LOC_CD    = 'N') THEN
            V_FROM_LOCCD := V_DEFAULT_LOC_CD;
            V_TO_LOCCD   := V_DEFAULT_LOC_CD;
        END IF;
        IF (V_REQUIRED_LOT_NO    = 'N') THEN
            V_FROM_LOT_NO := V_DEFAULT_LOT_NO;
            V_TO_LOT_NO   := V_DEFAULT_LOT_NO;
        END IF;
        IF (V_REQUIRED_PALLET_NO = 'N') THEN
            V_FROM_PALLET_NO := V_DEFAULT_PALLET_NO;
            V_TO_PALLET_NO   := V_DEFAULT_PALLET_NO;
        END IF;
        -- ---------------------------------------------------------------------
        -- 2. 해당 VALUE 값이 NULL인 경우 DEFAULT VALUE 설정.
        -- ---------------------------------------------------------------------
        V_FROM_LOCCD     := NVL(V_FROM_LOCCD    , V_DEFAULT_LOC_CD   );
        V_TO_LOCCD       := NVL(V_TO_LOCCD      , V_DEFAULT_LOC_CD   );
        V_FROM_LOT_NO    := NVL(V_FROM_LOT_NO   , V_DEFAULT_LOT_NO   );
        V_TO_LOT_NO      := NVL(V_TO_LOT_NO     , V_DEFAULT_LOT_NO   );
        V_FROM_PALLET_NO := NVL(V_FROM_PALLET_NO, V_DEFAULT_PALLET_NO);
        V_TO_PALLET_NO   := NVL(V_TO_PALLET_NO  , V_DEFAULT_PALLET_NO);

        -- ---------------------------------------------------------------------
        -- 데이터 처리
        -- ---------------------------------------------------------------------
        -- 이동지시 ID 채번.
        -- ---------------------------------------------------------------------
        V_STOCK_TRANSIT_ID := SEQ_MM4075.NEXTVAL;
        -- ---------------------------------------------------------------------
        -- 이동지시번호 생성
        -- 일자 + 순번 4 자리 = YYYYMMDD + 99999
        -- ---------------------------------------------------------------------
        BEGIN
            SELECT MAX(MM.STOCK_TRANSIT_NO)
            INTO   V_STOCK_TRANSIT_NO
            FROM   MM4075 MM
            WHERE  MM.CORCD            = V_CORCD
            AND    MM.BIZCD            = V_BIZCD
            AND    MM.STOCK_TRANSIT_NO LIKE TO_CHAR(SYSDATE, 'YYYYMMDD') || '%';

            IF(V_STOCK_TRANSIT_NO IS NULL) THEN
                V_STOCK_TRANSIT_NO := TO_CHAR(SYSDATE, 'YYYYMMDD') || '00001';
            ELSE
                V_STOCK_TRANSIT_NO := TO_CHAR(TO_NUMBER(V_STOCK_TRANSIT_NO) + 1);
            END IF;
        EXCEPTION WHEN OTHERS THEN
            -- -----------------------------------------------------------------
            -- 키 생성에 실패하였습니다.
            -- -----------------------------------------------------------------
            OPEN OUT_CURSOR FOR
            SELECT 'MM-ERR-0001'
            FROM   DUAL
             UNION ALL
             SELECT 'CAN NOT MAKE STOCK TRANSIT NO!'
            FROM   DUAL;
            RETURN;
        END;
        -- ---------------------------------------------------------------------
        -- 변수대입
        -- ---------------------------------------------------------------------
        V_IQC_LINE_ID        := NULL              ;  -- 수입검사라인 ID
        V_INADEQ_LINE_ID     := IN_INADEQ_LINE_ID ;  -- 품질판정라인 ID
        V_STOCK_TRANSIT_TYPE := 'KBA'             ;  -- 이동지시유형 KB
        V_REGIST_DATE        := TRUNC(V_SYS_DATE) ;  -- 등록일자
        V_REQUEST_STATUS     := 'M2B'             ;  -- 요청상태( M2B:요청승인 )
        V_FROM_BOX_NO        := NULL              ;  -- FROM 박스번호
        V_TO_BOX_NO          := NULL              ;  -- TO 박스번호
        V_MES_SEND_FLAG      :=  'N'              ;  -- MES전송여부
        V_INTERFACE_ID       := NULL              ;  -- 인터페이스 ID

        -- ---------------------------------------------------------------------
        -- INSERT.
        -- ---------------------------------------------------------------------
        INSERT
        INTO   MM4075
              (STOCK_TRANSIT_ID      -- 이동지시_ID
              ,CORCD                 -- 법인코드
              ,BIZCD                 -- 사업장코드
              ,IQC_LINE_ID           -- 수입검사라인_ID
              ,INADEQ_LINE_ID        -- 품질판정라인_ID
              ,STOCK_TRANSIT_NO      -- 이동지시번호
              ,STOCK_TRANSIT_TYPE    -- 이동지시유형_KB
              ,REGIST_DATE           -- 등록일자
              ,REGIST_USER_ID        -- 담당자_ID
              ,REQUEST_STATUS        -- 요청상태
              ,FROM_YARDNO           -- FROM_창고번호
              ,FROM_LOCCD            -- FROM_적재위치코드
              ,FROM_LOT_NO           -- FROM_로트번호
              ,FROM_PALLET_NO        -- FROM_팔레트번호
              ,FROM_BOX_NO           -- FROM_박스번호
              ,PARTNO                -- 생산품번
              ,JOB_TYPE              -- 업무유형
              ,ITEM_TYPE             -- 폼목유형
              ,VINCD                 -- 차종
              ,PROCCD                -- 공정코드
              ,TRANSIT_ORD_QTY       -- 이동지시수량
              ,TO_YARDNO             -- TO_창고번호
              ,TO_LOCCD              -- TO_저장위치
              ,TO_LOT_NO             -- TO_로트번호
              ,TO_PALLET_NO          -- TO_팔레트번호
              ,TO_BOX_NO             -- TO_박스번호
              ,MES_SEND_FLAG         -- MES전송여부
              ,INTERFACE_ID          -- 인터페이스_ID
              ,REMARK                -- 비고
              ,INPUT_USER_ID         -- 최초등록자
              ,INPUT_DATE            -- 최초등록일
              ,EDIT_USER_ID          -- 최종등록자
              ,EDIT_DATE             -- 최종등록일
              ,OTHER_LINE_ID         -- 기타입출고라인ID
        )
        VALUES(
               V_STOCK_TRANSIT_ID    -- 이동지시_ID
              ,V_CORCD               -- 법인코드
              ,V_BIZCD               -- 사업장코드
              ,V_IQC_LINE_ID         -- 수입검사라인_ID
              ,V_INADEQ_LINE_ID      -- 품질판정라인_ID
              ,V_STOCK_TRANSIT_NO    -- 이동지시번호
              ,V_STOCK_TRANSIT_TYPE  -- 이동지시유형_KB
              ,V_REGIST_DATE         -- 등록일자
              ,V_REGIST_USER_ID      -- 담당자_ID
              ,V_REQUEST_STATUS      -- 요청상태
              ,V_FROM_YARDNO         -- FROM_창고번호
              ,V_FROM_LOCCD          -- FROM_적재위치코드
              ,V_FROM_LOT_NO         -- FROM_로트번호
              ,V_FROM_PALLET_NO      -- FROM_팔레트번호
              ,V_FROM_BOX_NO         -- FROM_박스번호
              ,V_PARTNO              -- 생산품번
              ,V_JOB_TYPE            -- 업무유형
              ,V_ITEM_TYPE           -- 폼목유형
              ,V_VINCD               -- 차종
              ,V_PROCCD              -- 공정코드
              ,V_TRANSIT_ORD_QTY     -- 이동지시수량
              ,V_TO_YARDNO           -- TO_창고번호
              ,V_TO_LOCCD            -- TO_저장위치
              ,V_TO_LOT_NO           -- TO_로트번호
              ,V_TO_PALLET_NO        -- TO_팔레트번호
              ,V_TO_BOX_NO           -- TO_박스번호
              ,V_MES_SEND_FLAG       -- MES전송여부
              ,V_INTERFACE_ID        -- 인터페이스_ID
              ,V_REMARK              -- 비고
              ,V_TXN_USE_ID          -- 최초등록자
              ,IN_NOW_DATE            -- 최초등록일
              ,V_TXN_USE_ID          -- 최종등록자
              ,IN_NOW_DATE            -- 최종등록일
              ,IN_OTHER_LINE_ID      -- 기타입출고라인ID
        );

        -- ------------------------------------------------------------------------
        -- MES전송여부에 따라 컬럼 값을 HANDLING.
        -- MES전송여부가 Y인 경우 INTERFACE 작업 수행.
        -- 업무간소화를 위해 우선 DIRECT MES 전송작업을 수행함.
        -- 추후 요청/승인 형태로 업무가 변경되면 수정처리 함.
        -- ---------------------------------------------------------------------
        SAVE_IMM4070P_INTERFACE(IN_CORCD            => V_CORCD
                               ,IN_BIZCD            => V_BIZCD
                               ,IN_STOCK_TRANSIT_ID => V_STOCK_TRANSIT_ID
                               ,IN_TXN_USER_ID      => V_TXN_USE_ID
                               ,IN_TXN_DATE         => V_SYS_DATE
                               ,IN_DATE_TYPE        => IN_DATE_TYPE
                               ,OUT_RETURN_CODE     => V_RUN_CODE
                               ,OUT_RETURN_MSG      => V_RUN_MSG
                               );
        IF (V_RUN_CODE != 'S') THEN
            OPEN OUT_CURSOR FOR
            SELECT 'MM-ERR-0001'
            FROM   DUAL
            UNION ALL
            SELECT 'INTERFACE SENDING ERROR = ' || V_RUN_MSG
            FROM   DUAL;
            RETURN;
        END IF;

        -- ---------------------------------------------------------------------
        V_RUN_CODE := 'CD00-0000';
        V_RUN_MSG  := 'SUCCESS TXN FOR SD2025_I';
        -- ---------------------------------------------------------------------
        OPEN OUT_CURSOR FOR
            SELECT V_RUN_CODE FROM DUAL
            UNION ALL
            SELECT V_RUN_MSG  FROM DUAL;
    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

    END SAVE_MM4075_MOVE_ORDER;

    PROCEDURE SAVE_MM4070_MOVE_ACT(
        IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_IN_OUT_TYPE            IN  VARCHAR2    -- 입출고유형
       ,IN_TRANSIT_TYPE           IN  VARCHAR2    -- 이동유형
       ,IN_TRANSIT_TYPE_SUB       IN  VARCHAR2    -- 이동유형상세코드
       ,IN_TRANSIT_TYPE_NO        IN  VARCHAR2    -- 이동유형지시번호
       ,IN_YARDNO                 IN  VARCHAR2      -- 창고번호
       ,IN_LOCCD                  IN  VARCHAR2    -- 적재위치코드
       ,IN_LOT_NO                 IN  VARCHAR2    -- 로트번호
       ,IN_PALLET_NO              IN  VARCHAR2    -- 팔레트번호
       ,IN_BOX_NO                 IN  VARCHAR2    -- 박스번호
       ,IN_ITEM_TYPE              IN  VARCHAR2    -- 폼목유형
       ,IN_PARTNO                 IN  VARCHAR2    -- 생산품번
       ,IN_TO_YARDNO              IN  VARCHAR2    -- TO_창고번호
       ,IN_TRANSIT_DATE           IN  VARCHAR2    -- 이동일자
       ,IN_TRANSIT_QTY            IN  NUMBER      -- 이동수량
       ,IN_TRANSIT_STATUS         IN  VARCHAR2    -- 자재이동상태
       ,IN_INTERFACE_ID           IN  VARCHAR2    -- 인터페이스_ID
       ,IN_REMARK                 IN  VARCHAR2    -- 비고
       ,IN_OTHER_LINE_ID          IN  VARCHAR2    -- 품질판정라인 ID
       ,IN_TXN_USER_ID            IN  VARCHAR2    -- 작업자
       ,IN_TXN_DATE               IN  VARCHAR2    -- 작업일
       ,IN_MES_SEND_FLAG          IN  VARCHAR2    -- MES 인터페이스 플래그
       -------------------------------------------------------------------------
      ,OUT_CURSOR  OUT REF_CURSOR
      ,OUT_RETURN_CODE           OUT VARCHAR2  -- 처리결과코드
      ,OUT_RETURN_MSG            OUT VARCHAR2  -- 처리메시지코드
    )
    AS
        -- ---------------------------------------------------------------------
        -- 변수 선언
        -- ---------------------------------------------------------------------
        V_TRANSIT_ID           MM4070.TRANSIT_ID%TYPE; -- 재고이동ID
        V_ROW_COUNT            NUMBER;
        V_DIFF_QTY             NUMBER;
        -- ---------------------------------------------------------------------
        -- EXCEPTION
        -- ---------------------------------------------------------------------
        V_RUN_CODE             VARCHAR2(50);
        V_RUN_MSG              VARCHAR2(250);
        V_RUN_ERROR            EXCEPTION;               -- 예외상황
        V_VALID_ERROR          EXCEPTION;               -- 예외상황
    BEGIN
        -- ---------------------------------------------------------------------
        -- 재고이동 처리(MM4070)
        -- - 기 데이터 존재여부 확인.
        -- - 미존재시 INSERT 작업.
        -- - 존재시 UPDATE 작업.
        -- 상기 작업은 SP_TXN_MM4070 에서 처리함.
        -- ---------------------------------------------------------------------
        -- 기 데이터 존재여부 확인.
        -- ---------------------------------------------------------------------

        BEGIN
              SELECT COUNT(*)
              INTO   V_ROW_COUNT
              FROM   MM4070 MM
              WHERE  MM.TRANSIT_TYPE     = IN_TRANSIT_TYPE
              AND    NVL(MM.TRANSIT_TYPE_SUB,'N') = NVL(IN_TRANSIT_TYPE_SUB,'N')
              AND    NVL(MM.TRANSIT_TYPE_NO,0)  = NVL(IN_TRANSIT_TYPE_NO,0);

              IF (IN_MES_SEND_FLAG = 'N') THEN
                  V_TRANSIT_ID := SEQ_MM4070.NEXTVAL;
                  V_ROW_COUNT  := 0;
              ELSE
                  IF (V_ROW_COUNT = 0) THEN
                      -- -------------------------------------------------------------
                      -- 재고이동 ID 수집
                      -- -------------------------------------------------------------
                      V_TRANSIT_ID := SEQ_MM4070.NEXTVAL;
                  ELSE
                      SELECT MM.TRANSIT_ID
                      INTO   V_TRANSIT_ID
                      FROM   MM4070 MM
                      WHERE  MM.TRANSIT_TYPE              = IN_TRANSIT_TYPE
                      AND    NVL(MM.TRANSIT_TYPE_SUB,'N') = NVL(IN_TRANSIT_TYPE_SUB,'N')
                      AND    NVL(MM.TRANSIT_TYPE_NO,0)  = NVL(IN_TRANSIT_TYPE_NO,0)
                      AND    ROWNUM = 1;
                  END IF;
              END IF;
        EXCEPTION

          WHEN OTHERS THEN
              V_RUN_CODE := 'CD00-XXXA';
              V_RUN_MSG  := 'SQLCODE : ' || SQLCODE || CHR(13)
                         || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
              OUT_RETURN_CODE := V_RUN_CODE;
              OUT_RETURN_MSG := V_RUN_MSG;
              -- -----------------------------------------------------------------
              OPEN OUT_CURSOR FOR
                  SELECT V_RUN_CODE FROM DUAL
                  UNION ALL
                  SELECT V_RUN_MSG  FROM DUAL;

       END;

        -- ---------------------------------------------------------------------
        -- OUT에 따른 재고이동 처리.
        -- ---------------------------------------------------------------------
        IF (IN_IN_OUT_TYPE IN ('O', 'ERO')) THEN
            -- -----------------------------------------------------------------
            -- 기 데이터 미존재시 INSERT 작업
            -- -----------------------------------------------------------------
            IF (V_ROW_COUNT = 0) THEN
                -- -------------------------------------------------------------
                -- 재고이동 출고 데이터 등록(MM4070).
                -- -------------------------------------------------------------
                INSERT
                INTO   MM4070
                      (TRANSIT_ID                     -- 재고이동_ID
                      ,CORCD                          -- 법인코드
                      ,BIZCD                          -- 사업장코드
                      ,TRANSIT_TYPE                   -- 이동유형
                      ,TRANSIT_TYPE_SUB               -- 이동유형상세코드
                      ,TRANSIT_TYPE_NO                -- 이동유형지시번호
                      ,YARDNO                         -- 창고번호
                      ,LOCCD                          -- 적재위치코드
                      ,LOT_NO                         -- 로트번호
                      ,PALLET_NO                      -- 팔레트번호
                      ,BOX_NO                         -- 박스번호
                      ,ITEM_TYPE                      -- 폼목유형
                      ,PARTNO                         -- 생산품번
                      ,YARDNO_TO                      -- TO창고번호
                      ,TRANSIT_DATE                   -- 이동일자
                      ,TRANSIT_QTY                    -- 이동수량
                      ,TRANSIT_STATUS                 -- 자재이동상태
                      ,INTERFACE_ID                   -- 인터페이스_ID
                      ,REMARK                         -- 비고
                      ,START_DATE                     -- 사용시작일
                      ,END_DATE                       -- 사용종료일
                      ,USE_FLAG                       -- 사용여부
                      ,OTHER_LINE_ID                  --품질판정ID
                      ,INPUT_USER_ID                  -- 최초등록자
                      ,INPUT_DATE                     -- 최초등록일
                      ,EDIT_USER_ID                   -- 최종등록자
                      ,EDIT_DATE                      -- 최종등록일
                    )
                    VALUES(
                       V_TRANSIT_ID                   -- 재고이동_ID
                      ,IN_CORCD                       -- 법인코드
                      ,IN_BIZCD                       -- 사업장코드
                      ,IN_TRANSIT_TYPE                -- 이동유형
                      ,IN_TRANSIT_TYPE_SUB            -- 이동유형상세코드
                      ,IN_TRANSIT_TYPE_NO             -- 이동유형지시번호
                      ,IN_YARDNO                      -- 창고번호
                      ,IN_LOCCD                       -- 적재위치코드
                      ,IN_LOT_NO                      -- 로트번호
                      ,IN_PALLET_NO                   -- 팔레트번호
                      ,IN_BOX_NO                      -- 박스번호
                      ,IN_ITEM_TYPE                   -- 폼목유형
                      ,IN_PARTNO                      -- 생산품번
                      ,IN_TO_YARDNO                   -- TO 창고번호
                      ,IN_TRANSIT_DATE                -- 이동일자
                      ,IN_TRANSIT_QTY                 -- 이동수량
                      ,IN_TRANSIT_STATUS              -- 자재이동상태
                      ,IN_INTERFACE_ID                -- 인터페이스_ID
                      ,IN_REMARK                      -- 비고
                      ,NULL                           -- 사용시작일
                      ,NULL                           -- 사용종료일
                      ,'Y'                            -- 사용여부
                      ,IN_OTHER_LINE_ID               -- 품질판정ID
                      ,IN_TXN_USER_ID                 -- 등록담당자
                      ,IN_TXN_DATE                    -- 등록일자
                      ,IN_TXN_USER_ID                 -- 수정담당자
                      ,IN_TXN_DATE                    -- 수정일자
                    );
            ELSE
                -- -------------------------------------------------------------
                -- 재고이동 출고 데이터 수정(MM4070).
                -- MES에서 동일 데이터를 반복적으로 전송하므로 인해서 해당 UPDATE가 발생 됨.
                -- -------------------------------------------------------------
                UPDATE MM4070
                SET    YARDNO           = IN_YARDNO                            -- 창고번호
                      ,LOCCD            = IN_LOCCD                             -- 적재위치코드
                      ,LOT_NO           = IN_LOT_NO                            -- 로트번호
                      ,PALLET_NO        = IN_PALLET_NO                         -- 팔레트번호
                      ,BOX_NO           = IN_BOX_NO                            -- 박스번호
                      ,ITEM_TYPE        = IN_ITEM_TYPE                         -- 폼목유형
                      ,PARTNO           = IN_PARTNO                            -- 생산품번
                      ,YARDNO_TO        = IN_TO_YARDNO                         -- TO창고번호
                      ,TRANSIT_DATE     = IN_TRANSIT_DATE                      -- 이동일자
                      ,TRANSIT_QTY      = NVL(TRANSIT_QTY, 0) + IN_TRANSIT_QTY -- 이동수량
                      ,TRANSIT_STATUS   = IN_TRANSIT_STATUS                    -- 자재이동상태
                      ,INTERFACE_ID     = IN_INTERFACE_ID                      -- 인터페이스_ID
                      ,REMARK           = IN_REMARK                            -- 비고
                      ,EDIT_USER_ID     = IN_TXN_USER_ID                       -- 최종등록자
                      ,EDIT_DATE        = IN_TXN_DATE                          -- 최종등록일
                WHERE  TRANSIT_ID       = V_TRANSIT_ID;
            END IF;
            -- -----------------------------------------------------------------
            -- IN에 따른 재고이동 처리.
            -- -----------------------------------------------------------------
        ELSIF (IN_IN_OUT_TYPE IN ('I', 'ERI')) THEN
            -- -----------------------------------------------------------------
            -- 기 데이터 미존재시 INSERT 작업
            -- -----------------------------------------------------------------
            IF (V_ROW_COUNT = 0) THEN
                -- -------------------------------------------------------------
                -- 재고이동 출고 데이터 등록(MM4070).
                -- -------------------------------------------------------------
                INSERT
                INTO   MM4070
                      (TRANSIT_ID                     -- 재고이동_ID
                      ,CORCD                          -- 법인코드
                      ,BIZCD                          -- 사업장코드
                      ,TRANSIT_TYPE                   -- 이동유형
                      ,TRANSIT_TYPE_SUB               -- 이동유형상세코드
                      ,TRANSIT_TYPE_NO                -- 이동유형지시번호
                      ,YARDNO                         -- 창고번호
                      ,LOCCD                          -- 적재위치코드
                      ,LOT_NO                         -- 로트번호
                      ,PALLET_NO                      -- 팔레트번호
                      ,BOX_NO                         -- 박스번호
                      ,ITEM_TYPE                      -- 폼목유형
                      ,PARTNO                         -- 생산품번
                      ,YARDNO_TO                      -- TO창고번호
                      ,TRANSIT_DATE                   -- 이동일자
                      ,TRANSIT_QTY                    -- 이동수량
                      ,TRANSIT_STATUS                 -- 자재이동상태
                      ,INTERFACE_ID                   -- 인터페이스_ID
                      ,REMARK                         -- 비고
                      ,START_DATE                     -- 사용시작일
                      ,END_DATE                       -- 사용종료일
                      ,USE_FLAG                       -- 사용여부
                      ,OTHER_LINE_ID                  --품질판정ID
                      ,INPUT_USER_ID                  -- 최초등록자
                      ,INPUT_DATE                     -- 최초등록일
                      ,EDIT_USER_ID                   -- 최종등록자
                      ,EDIT_DATE                      -- 최종등록일
                    )
                    VALUES(
                       V_TRANSIT_ID                   -- 재고이동_ID
                      ,IN_CORCD                       -- 법인코드
                      ,IN_BIZCD                       -- 사업장코드
                      ,IN_TRANSIT_TYPE                -- 이동유형
                      ,IN_TRANSIT_TYPE_SUB            -- 이동유형상세코드
                      ,IN_TRANSIT_TYPE_NO             -- 이동유형지시번호
                      ,IN_YARDNO                      -- 창고번호
                      ,IN_LOCCD                       -- 적재위치코드
                      ,IN_LOT_NO                      -- 로트번호
                      ,IN_PALLET_NO                   -- 팔레트번호
                      ,IN_BOX_NO                      -- 박스번호
                      ,IN_ITEM_TYPE                   -- 폼목유형
                      ,IN_PARTNO                      -- 생산품번
                      ,IN_TO_YARDNO                   -- TO 창고번호
                      ,IN_TRANSIT_DATE                -- 이동일자
                      ,IN_TRANSIT_QTY                 -- 이동수량
                      ,IN_TRANSIT_STATUS              -- 자재이동상태
                      ,IN_INTERFACE_ID                -- 인터페이스_ID
                      ,IN_REMARK                      -- 비고
                      ,NULL                           -- 사용시작일
                      ,NULL                           -- 사용종료일
                      ,'Y'                            -- 사용여부
                      ,IN_OTHER_LINE_ID               -- 품질판정ID
                      ,IN_TXN_USER_ID                 -- 등록담당자
                      ,IN_TXN_DATE                    -- 등록일자
                      ,IN_TXN_USER_ID                 -- 수정담당자
                      ,IN_TXN_DATE                    -- 수정일자
                    );

            ELSE
                  -- -----------------------------------------------------------------
                  -- 재고이동 입고 데이터 등록(MM4070).
                  -- -----------------------------------------------------------------
                  UPDATE MM4070
                  SET    CORCD_TO       = IN_CORCD                         -- TO_법인코드
                        ,BIZCD_TO       = IN_BIZCD                         -- TO_사업장코드
                        ,YARDNO_TO      = IN_TO_YARDNO                     -- TO_창고번호
                        ,LOCCD_TO       = IN_LOCCD                         -- TO_저장위치
                        ,LOT_NO_TO      = IN_LOT_NO                        -- TO_로트번호
                        ,PALLET_NO_TO   = IN_PALLET_NO                     -- TO_팔레트번호
                        ,BOX_NO_TO      = IN_BOX_NO                        -- TO_박스번호
                        ,IN_DATE        = IN_TRANSIT_DATE                  -- 입고일자
                        ,IN_QTY         = NVL(IN_QTY, 0) + IN_TRANSIT_QTY  -- 입고수량
                        ,TRANSIT_STATUS = IN_TRANSIT_STATUS                -- 자재이동상태
                        ,INTERFACE_ID   = IN_INTERFACE_ID                  -- 인터페이스_ID
                        ,REMARK         = IN_REMARK                        -- 비고
                        ,EDIT_USER_ID   = IN_TXN_USER_ID                   -- 최종등록자
                        ,EDIT_DATE      = IN_TXN_DATE                      -- 최종등록일
                  WHERE  TRANSIT_ID     = V_TRANSIT_ID;                    -- 재고이동_ID

                  -- -----------------------------------------------------------------
                  -- 출고대비 입고 수량 확인.
                  -- -----------------------------------------------------------------
                  SELECT NVL(TRANSIT_QTY, 0) - NVL(IN_QTY, 0)
                  INTO   V_DIFF_QTY
                  FROM   MM4070
                  WHERE  TRANSIT_ID = V_TRANSIT_ID; -- 재고이동_ID
                  -- -----------------------------------------------------------------
                  -- 입고잔량 존재 시 상태코드 UPDATE.
                  -- -----------------------------------------------------------------
                  IF (V_DIFF_QTY > 0) THEN
                      UPDATE MM4070
                      SET    TRANSIT_STATUS = 'A'                         -- 자재이동상태(A:이동중)
                      WHERE  TRANSIT_ID     = V_TRANSIT_ID;               -- 재고이동_ID

                   END IF;
            END IF;
        ELSE
           RAISE V_RUN_ERROR;
        END IF;

        -- ---------------------------------------------------------------------
        -- RETURN 처리
        -- ---------------------------------------------------------------------
           OUT_RETURN_CODE := 0;
           OPEN OUT_CURSOR FOR
            SELECT 'CD00-0055'               FROM DUAL
            UNION ALL
            SELECT TO_CHAR(V_TRANSIT_ID ) FROM DUAL;
    EXCEPTION
        WHEN V_VALID_ERROR THEN
            V_RUN_CODE   := 'E1';
            V_RUN_MSG    := 'ERROR';
             OUT_RETURN_CODE := V_RUN_CODE;
             OUT_RETURN_MSG := V_RUN_MSG;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN V_RUN_ERROR THEN
            V_RUN_CODE   := 'E2';
            V_RUN_MSG    := 'CAN NOT FIND IN_OUT_TYPE. IN_OUT_TYPE : ' || IN_IN_OUT_TYPE;
             OUT_RETURN_CODE := V_RUN_CODE;
             OUT_RETURN_MSG := V_RUN_MSG;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;
        WHEN OTHERS THEN
            V_RUN_CODE   := 'E';
            V_RUN_MSG    := 'SQLCODE : ' || SQLCODE || ' | '
                              || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
             OUT_RETURN_CODE := V_RUN_CODE;
             OUT_RETURN_MSG := V_RUN_MSG;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

    END SAVE_MM4070_MOVE_ACT;

    -- -------------------------------------------------------------------------
    -- 업체반송 TXN
    -- -------------------------------------------------------------------------
    PROCEDURE SAVE_MM2030_RETURN(
        IN_CORCD              IN  VARCHAR2    -- 법인
       ,IN_BIZCD              IN  VARCHAR2    -- 사업장
       ,IN_MAT_RTN_DIV        IN  VARCHAR2    -- 반송구분
       ,IN_RTN_DATE           IN  VARCHAR2    -- 반송일자
       ,IN_VENDCD             IN  VARCHAR2    -- 업체코드
       ,IN_VENDORCD           IN  VARCHAR2    -- 업체코드
       ,IN_YARDNO             IN  VARCHAR2    -- 창고
       ,IN_PARTNO             IN  VARCHAR2    -- 품번
       ,IN_RTN_QTY            IN  VARCHAR2    -- 반송수량
       ,IN_UNIT               IN  VARCHAR2    -- 단위
       ,IN_ORDNO              IN  VARCHAR2    -- 영업오더번호
       ,IN_ORDNO_SEQ          IN  VARCHAR2    -- 영업오더순번
       ,IN_REMARK             IN  VARCHAR2    -- 비고
       ,IN_MAT_TYPE           IN  VARCHAR2    -- 자재유형
       ,IN_MAT_RTN_TYPE       IN  VARCHAR2    -- 반송유형
       ,IN_PROCCD             IN  VARCHAR2    -- 공정코드
       ,IN_OTHER_LINE_ID      IN  VARCHAR2    -- 기타입출고 라인 ID
       -- ----------------------------------------------------------------------
       ,IN_TXN_USER_ID        IN  VARCHAR2    -- 사용자 ID
       -- ----------------------------------------------------------------------
       ,OUT_CURSOR  OUT REF_CURSOR
       ,OUT_RETURN_CODE           OUT VARCHAR2  -- 처리결과코드
       ,OUT_RETURN_MSG            OUT VARCHAR2  -- 처리결과코드
    ) AS
        V_RETURN_NO           NUMBER;
        V_RETURN_COUNT        NUMBER;
        V_RTN_DATE            VARCHAR2(20);  -- 반송일자
        -- ---------------------------------------------------------------------
        V_RUN_EXCEPTION       EXCEPTION;
        V_RUN_CODE            VARCHAR2(20);
        V_RUN_MSG             VARCHAR2(500);
        V_SAP_DOC_NO          VARCHAR2(30);
    BEGIN

        V_RTN_DATE := TO_CHAR(SYSDATE, 'YYYY-MM-DD');
        -- ---------------------------------------------------------------------
        -- 반품번호 생성
        -- ---------------------------------------------------------------------
        BEGIN
            SELECT NVL(MAX(MM.RTNNO), 0) + 1
            INTO   V_RETURN_NO
            FROM   MM2030  MM
            WHERE  MM.CORCD = IN_CORCD
            AND    MM.BIZCD = IN_BIZCD
            ;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                V_RETURN_NO := IN_BIZCD || SUBSTR(V_RTN_DATE,1,4) || SEQ_MM2030.NEXTVAL;
            WHEN OTHERS THEN
                V_RUN_CODE := 'CD00-XXXX';
                V_RUN_MSG  := 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
                OUT_RETURN_CODE := V_RUN_CODE;
                OUT_RETURN_MSG := V_RUN_MSG;
                RAISE V_RUN_EXCEPTION;
        END;
        -- ---------------------------------------------------------------------
        SELECT TO_CHAR(SYSDATE, 'YYYYMMDD') || LPAD(SUBSTR(SEQ_MM2030.NEXTVAL, LENGTH(SEQ_MM2030.NEXTVAL)-3, 4),4,0)
        INTO V_SAP_DOC_NO
        FROM  DUAL;
        -- ---------------------------------------------------------------------
        -- 반품차수 생성
        -- ---------------------------------------------------------------------
        SELECT NVL(MAX(MM.RTN_CNT), 1000) + 1
        INTO   V_RETURN_COUNT
        FROM   MM2030   MM
        WHERE  MM.CORCD     = IN_CORCD
        AND    MM.BIZCD     = IN_BIZCD
        AND    MM.RTN_DATE  = V_RTN_DATE
        ;
        -- ---------------------------------------------------------------------
        -- INSERT TXN
        -- ---------------------------------------------------------------------
        BEGIN
            INSERT INTO MM2030(
                CORCD              -- 법인
               ,BIZCD              -- 사업장
               ,RTNNO              -- 반송번호
               ,RTN_CNT            -- 반송차수
               ,MAT_RTN_DIV        -- 반송구분
               ,RTN_DATE           -- 반송일자
               ,VENDCD             -- 업체코드
               ,VENDORCD           -- 업체코드
               ,YARDNO             -- 창고
               ,PARTNO             -- 품번
               ,RTN_QTY            -- 반송수량
               ,UNIT               -- 단위
               ,ORDNO              -- 영업오더번호
               ,ORDNO_SEQ          -- 영업오더순번
               ,REMARK             -- 비고
               ,MAT_TYPE           -- 자재유형
               ,MAT_RTN_TYPE       -- 반송유형
               ,PROCCD             -- 공정코드
               ,OTHER_LINE_ID      -- 품질판정라인ID
               ,INSERT_DATE        -- 등록일
               ,INSERT_ID          -- 등록담당
               ,UPDATE_DATE        -- 수정일
               ,UPDATE_ID          -- 수정담당
            )
            VALUES(
                IN_CORCD           -- 법인
               ,IN_BIZCD           -- 사업장
               ,V_RETURN_NO        -- 반송번호
               ,V_RETURN_COUNT     -- 반송차수
               ,IN_MAT_RTN_DIV     -- 반송구분
               ,IN_RTN_DATE        -- 반송일자
               ,IN_VENDCD          -- 업체코드
               ,IN_VENDORCD        -- 업체코드
               ,IN_YARDNO          -- 창고
               ,IN_PARTNO          -- 품번
               ,IN_RTN_QTY         -- 반송수량
               ,IN_UNIT            -- 단위
               ,IN_ORDNO           -- 영업오더번호
               ,IN_ORDNO_SEQ       -- 영업오더순번
               ,IN_REMARK          -- 비고
               ,IN_MAT_TYPE        -- 자재유형
               ,IN_MAT_RTN_TYPE    -- 반송유형
               ,IN_PROCCD          -- 공정코드
               ,IN_OTHER_LINE_ID   -- 품질판정라인ID
               ,SYSDATE            -- 등록일
               ,IN_TXN_USER_ID     -- 등록담당
               ,SYSDATE            -- 수정일
               ,IN_TXN_USER_ID     -- 수정담당
            );
            OUT_RETURN_CODE := 0;
            OPEN OUT_CURSOR FOR
            SELECT 'CD00-0055'               FROM DUAL
            UNION ALL
            SELECT TO_CHAR(V_RETURN_NO ) FROM DUAL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            V_RUN_CODE   := 'E1';
            V_RUN_MSG    := 'ERROR';
             OUT_RETURN_CODE := V_RUN_CODE;
             OUT_RETURN_MSG := V_RUN_MSG;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

        WHEN OTHERS THEN
            V_RUN_CODE   := 'E';
            V_RUN_MSG    := 'SQLCODE : ' || SQLCODE || ' | '
                              || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
           OUT_RETURN_CODE := V_RUN_CODE;
           OUT_RETURN_MSG := V_RUN_MSG;
            OPEN OUT_CURSOR FOR
                SELECT V_RUN_CODE FROM DUAL
                UNION ALL
                SELECT V_RUN_MSG  FROM DUAL;

        END;


    END SAVE_MM2030_RETURN;
*/

    PROCEDURE SAVE_IMM4070P_INTERFACE(
        IN_CORCD                IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                IN  VARCHAR2    -- 사업장코드
       ,IN_STOCK_TRANSIT_ID     IN  NUMBER      -- 이동지시_ID
       -------------------------------------------------------------------------
       ,IN_TXN_USER_ID          IN  VARCHAR2    -- 작업자
       ,IN_TXN_DATE             IN  DATE        -- 작업일
       ,IN_DATE_TYPE            IN  VARCHAR2    -- 날짜포멧
       -------------------------------------------------------------------------
       ,OUT_RETURN_CODE         OUT VARCHAR2    -- 리턴코드
       ,OUT_RETURN_MSG          OUT VARCHAR2    -- 리턴메세지
    )
    AS
        -- ---------------------------------------------------------------------
        -- 변수 선언
        -- ---------------------------------------------------------------------
        V_SYS_DATE             DATE  ;         -- SYSDATE
        V_INTERFACE_ID         NUMBER;         -- 인터페이스_ID
        V_MES_SEND_FLAG        VARCHAR2(10) ;  -- MES전송여부
        V_AUTO_RCV_FLAG        VARCHAR2(10) ;  -- 자동입고적용여부
        -- ---------------------------------------------------------------------
        --V_REQUIRED_LOC_CD      VARCHAR2(50) ;  -- LOCATION 필수여부
        V_REQUIRED_LOT_NO      VARCHAR2(50) ;  -- LOT NO 필수여부
        V_REQUIRED_PALLET_NO   VARCHAR2(50) ;  -- PALLET NO 필수여부
        V_DEFAULT_LOC_CD       VARCHAR2(50) ;  -- DEFAULT LOCATION
        V_DEFAULT_LOT_NO       VARCHAR2(50) ;  -- DEFAULT LOT NO
        V_DEFAULT_PALLET_NO    VARCHAR2(50) ;  -- DEFAULT PALLET NO
        -- ---------------------------------------------------------------------
        V_FROM_LOCCD           MM4075.FROM_LOCCD    %TYPE;  -- FROM_적재위치코드
        V_FROM_LOT_NO          MM4075.FROM_LOT_NO   %TYPE;  -- FROM_로트번호
        V_FROM_PALLET_NO       MM4075.FROM_PALLET_NO%TYPE;  -- FROM_팔레트번호
        V_TO_LOCCD             MM4075.TO_LOCCD      %TYPE;  -- TO_저장위치
        V_TO_LOT_NO            MM4075.TO_LOT_NO     %TYPE;  -- TO_로트번호
        V_TO_PALLET_NO         MM4075.TO_PALLET_NO  %TYPE;  -- TO_팔레트번호
        -- ---------------------------------------------------------------------
        -- EXCEPTION
        -- ---------------------------------------------------------------------
        V_RUN_ERROR            EXCEPTION;   -- 예외상황
    BEGIN
        -- ---------------------------------------------------------------------
        -- 필수값 체크
        -- ---------------------------------------------------------------------
        IF (IN_DATE_TYPE IS NULL OR IN_TXN_DATE IS NULL) THEN
            OUT_RETURN_CODE := 'E';
            OUT_RETURN_MSG  := 'CAN NOT FOUND DATE FORMAT!';
            RETURN;
        END IF;

        -- ---------------------------------------------------------------------
        -- 변수 치환
        -- ---------------------------------------------------------------------
        V_SYS_DATE           := SYSDATE;

        -- ---------------------------------------------------------------------
        -- VALIDATION
        -- 기 MES전송여부를 확인하여 ERROR 처리.
        -- ---------------------------------------------------------------------
        SELECT NVL(MM.MES_SEND_FLAG, 'N')
        INTO   V_MES_SEND_FLAG
        FROM   MM4075 MM
        WHERE  MM.STOCK_TRANSIT_ID = IN_STOCK_TRANSIT_ID;

        IF (V_MES_SEND_FLAG = 'Y') THEN
            OUT_RETURN_CODE := 'E';
            OUT_RETURN_MSG  := 'ALREADY INTERFACE THIS DATA!';
            RETURN;
        END IF;

        -- ---------------------------------------------------------------------
        -- I/F 관련 기본 데이터 설정.
        -- ---------------------------------------------------------------------
        -- 자동입고여부 수집
        -- ---------------------------------------------------------------------
        V_AUTO_RCV_FLAG := PKG_SD_COMMON.GET_AUTO_RCV_FLAG(IN_CORCD, IN_BIZCD);
        -- ---------------------------------------------------------------------
        -- 사업장별 설정 추출.
        -- DEFAULT LOCATION, LOT_NO, PALLET_NO 수집
        -- ---------------------------------------------------------------------
        --V_REQUIRED_LOC_CD    := PKG_SD_COMMON.GET_REQ_LOC_FLAG   (IN_CORCD, IN_BIZCD); -- LOCATION 필수여부
        V_REQUIRED_LOT_NO    := PKG_SD_COMMON.GET_REQ_LOT_FLAG   (IN_CORCD, IN_BIZCD); -- LOT NO 필수여부
        V_REQUIRED_PALLET_NO := PKG_SD_COMMON.GET_REQ_PALLET_FLAG(IN_CORCD, IN_BIZCD); -- PALLET NO 필수여부
        V_DEFAULT_LOC_CD     := PKG_SD_COMMON.GET_DEF_LOC_NO     (IN_CORCD, IN_BIZCD); -- DEFAULT LOCATION
        V_DEFAULT_LOT_NO     := PKG_SD_COMMON.GET_DEF_LOT_NO     (IN_CORCD, IN_BIZCD); -- DEFAULT LOT NO
        V_DEFAULT_PALLET_NO  := PKG_SD_COMMON.GET_DEF_PALLET_NO  (IN_CORCD, IN_BIZCD); -- DEFAULT PALLET NO
        -- ---------------------------------------------------------------------
        -- 창고관련 정보지정
        -- ---------------------------------------------------------------------
        SELECT NVL(MM.FROM_LOCCD    , V_DEFAULT_LOC_CD   )  -- 적재위치코드
              ,NVL(MM.FROM_LOT_NO   , V_DEFAULT_LOT_NO   )  -- 로트번호
              ,NVL(MM.FROM_PALLET_NO, V_DEFAULT_PALLET_NO)  -- 팔레트번호
              ,NVL(MM.TO_LOCCD      , V_DEFAULT_LOC_CD   )  -- 적재위치코드
              ,NVL(MM.TO_LOT_NO     , V_DEFAULT_LOT_NO   )  -- 로트번호
              ,NVL(MM.TO_PALLET_NO  , V_DEFAULT_PALLET_NO)  -- 팔레트번호
        INTO   V_FROM_LOCCD
              ,V_FROM_LOT_NO
              ,V_FROM_PALLET_NO
              ,V_TO_LOCCD
              ,V_TO_LOT_NO
              ,V_TO_PALLET_NO
        FROM   MM4075 MM
        WHERE  MM.STOCK_TRANSIT_ID = IN_STOCK_TRANSIT_ID;
        -- ---------------------------------------------------------------------
        -- 창고관련 정보지정(LOCATION, LOT NO, PALLET NO)
        -- - 필수여부가 N인 경우는 강제로 DEFAULT VALUE 설정.
        -- ---------------------------------------------------------------------
/*
        IF (V_REQUIRED_LOC_CD    = 'N') THEN
            V_FROM_LOCCD := V_DEFAULT_LOC_CD;
            V_TO_LOCCD   := V_DEFAULT_LOC_CD;
        END IF;
*/
        IF (V_REQUIRED_LOT_NO = 'N') THEN
            V_FROM_LOT_NO := V_DEFAULT_LOT_NO;
            V_TO_LOT_NO   := V_DEFAULT_LOT_NO;
        END IF;
        IF (V_REQUIRED_PALLET_NO = 'N') THEN
            V_FROM_PALLET_NO := V_DEFAULT_PALLET_NO;
            V_TO_PALLET_NO   := V_DEFAULT_PALLET_NO;
        END IF;

        -- ---------------------------------------------------------------------
        -- I/F 처리(SEND)
        -- 1.INTERFACE ID 채번.
        -- 2.창고간이동지시 I/F전송(SNDE)
        -- 3.창고간이동지시 TABLE I/F 관련 값 변경
        -- ---------------------------------------------------------------------
        -- 1.INTERFACE ID 채번.
        -- ---------------------------------------------------------------------
        V_INTERFACE_ID := SEQ_IMM4070_P.NEXTVAL;
        -- ---------------------------------------------------------------------
        -- 2.창고간이동지시 I/F전송(SNDD)
        -- ---------------------------------------------------------------------
        INSERT
        INTO   IMM4070_P A
              (INTERFACE_ID           -- 인터페이스_ID
              ,CORCD                  -- 법인코드
              ,BIZCD                  -- 사업장코드
              ,REG_DTM                -- 등록일시
              ,TRANSACTION_CODE       -- 트랜젝션코드
              ,INTERFACE_TYPE         -- 인터페이스유형
              ,INTERFACE_NO           -- 인터페이스번호
              ,INTERFACE_USER_ID      -- 인터페이스담당
              ,INTERFACE_DATE         -- 인터페이스일자
              ,PARTNO                 -- 생산품번
              ,INTERFACE_QTY          -- 인터페이스수량
              ,YARDNO                 -- 창고번호
              ,LOCCD                  -- 적재위치코드
              ,LOT_NO                 -- 로트번호
              ,PALLET_NO              -- 팔레트번호
              ,YARDNO_TO              -- TO_창고번호
              ,LOCCD_TO               -- TO_적재위치코드
              ,LOT_NO_TO              -- TO_로트번호
              ,PALLET_NO_TO           -- TO_팔레트번호
              ,INTERFACE_FLAG         -- 인터페이스처리여부
              ,AUTO_RCV_FLAG          -- 자동입고여부
              ,WORK_SEQ_NO            -- 작업일련번호
              ,USE_YN                 -- 사용여부
              ,REMARK                 -- 비고
              ,IUD                    -- IUD
              ,IF1_YN                 -- IF유무1
              ,IF2_YN                 -- IF유무2
              ,IF3_YN                 -- IF유무3
              ,IF4_YN                 -- IF유무4
              ,IF5_YN                 -- IF유무5
              ,INPUT_USER_ID          -- 등록담당자
              ,INPUT_DATE             -- 등록일자
              ,UPDATE_USER_ID         -- 수정담당자
              ,UPDATE_DATE            -- 수정일자
        )
        SELECT V_INTERFACE_ID                           -- 인터페이스_ID
              ,IN_CORCD                                 -- 법인코드
              ,IN_BIZCD                                 -- 사업장코드
              ,TO_CHAR(V_SYS_DATE, 'YYYYMMDDHH24MISS')  -- 등록일시
              ,'SNDE'                                   -- 트랜젝션코드(창고간이동지시:SNDE)
              ,MM.STOCK_TRANSIT_TYPE                    -- 인터페이스유형
              ,MM.STOCK_TRANSIT_NO                      -- 인터페이스번호(이동지시번호)
              ,IN_TXN_USER_ID                           -- 인터페이스담당
              ,TO_CHAR(V_SYS_DATE, 'YYYYMMDD')          -- 인터페이스일자
              ,MM.PARTNO                                -- 생산품번
              ,MM.TRANSIT_ORD_QTY                       -- 인터페이스수량
              ,MM.FROM_YARDNO                           -- 창고번호
              ,V_FROM_LOCCD                             -- 적재위치코드
              ,V_FROM_LOT_NO                            -- 로트번호
              ,V_FROM_PALLET_NO                         -- 팔레트번호
              ,MM.TO_YARDNO                             -- TO_창고번호
              ,V_TO_LOCCD                               -- TO_적재위치코드
              ,V_TO_LOT_NO                              -- TO_로트번호
              ,V_TO_PALLET_NO                           -- TO_팔레트번호
              ,'N'                                      -- 인터페이스처리여부
              ,V_AUTO_RCV_FLAG                          -- 자동입고여부
              ,MM.STOCK_TRANSIT_ID                      -- 작업일련번호
              ,'Y'                                      -- 사용여부
              ,MM.REMARK                                -- 비고
              ,'I'                                      -- IUD
              ,'N'                                      -- IF유무1
              ,'N'                                      -- IF유무2
              ,'N'                                      -- IF유무3
              ,'N'                                      -- IF유무4
              ,'N'                                      -- IF유무5
              ,IN_TXN_USER_ID                           -- 등록담당자
              ,V_SYS_DATE                               -- 등록일자
              ,IN_TXN_USER_ID                           -- 수정담당자
              ,V_SYS_DATE                               -- 수정일자
        FROM   MM4075 MM
        WHERE  MM.STOCK_TRANSIT_ID = IN_STOCK_TRANSIT_ID;
        -- ---------------------------------------------------------------------
        -- 3.창고간이동지시 TABLE I/F 관련 값 변경
        -- ---------------------------------------------------------------------
        UPDATE MM4075 MM
        SET    MM.MES_SEND_FLAG    = 'Y'                  -- MES인터페이스
              ,MM.INTERFACE_ID     = V_INTERFACE_ID       -- 인터페이스_ID
              ,MM.EDIT_USER_ID     = IN_TXN_USER_ID       -- 수정담당자
              ,MM.EDIT_DATE        = V_SYS_DATE           -- 수정일자
        WHERE  MM.STOCK_TRANSIT_ID = IN_STOCK_TRANSIT_ID; -- 이동지시번호

        -- ---------------------------------------------------------------------
        -- RETURN 처리
        -- ---------------------------------------------------------------------
        OUT_RETURN_CODE   := 'S';
        OUT_RETURN_MSG    := NULL;
    EXCEPTION
        WHEN OTHERS THEN
            OUT_RETURN_CODE   := 'E';
            OUT_RETURN_MSG    := 'SQLCODE : ' || SQLCODE || ' | '
                              || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
    END SAVE_IMM4070P_INTERFACE;

    PROCEDURE PROCESS_MASTER(
        IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_IN_OUT_ORDER_NO        IN  VARCHAR2    -- 기타입출고계획헤더_ID
       ,IN_PROC_DATE              IN  VARCHAR2    -- 처리일자
       ,IN_USER_ID                IN  VARCHAR2    -- 작업자
       ,IN_DATE_TYPE              IN  VARCHAR2    -- 날짜포멧
       ------------------------------------------------
       --,OUT_CURSOR                OUT REF_CURSOR  -- OUT CURSOR
    )
    AS
        V_PROC_TYPE               VARCHAR2(20);

        v_doc_no                  NUMBER;
        v_rtnno                   NUMBER;
        v_rtn_cnt                 NUMBER;
        v_next_id                 NUMBER;
        v_next_no                 NUMBER;

        V_SO_BKZ                  VARCHAR2(1);
        V_ORDNO                   VARCHAR2(30);
        V_SEQNO                   VARCHAR2(10);

        V_RUN_EXCEPTION           EXCEPTION;
        V_RUN_CODE                VARCHAR2(20);
        V_RUN_MSG                 VARCHAR2(500);

        V_PO_UNIT         		    VARCHAR2(20) ;
        V_CONV_UNIT    						VARCHAR2(20) ;
        v_conv_move_value					number ;

 				/* Added by SKJIN (2025/10/21) : 공정수불부-불량폐기 데이터 I/F */
				V_CNT 										NUMBER;
				V_MES_DOC      						VARCHAR2(16);  -- MES자재문서번호
				V_VENDCD        					VARCHAR2(10);  -- 업체정보
				V_LINECD 									VARCHAR2(10);  -- 작업장코드
				V_WORKORDER               VARCHAR2(10);	 -- 작업지시번호
				V_BUDAT 									VARCHAR2(8);	 -- 전기일자(YYYYMMDD)
				V_SERIALNO								VARCHAR2(20);	 -- 시리얼번호
				V_TRAN_TMK    						VARCHAR2(20);	 -- 트랜잭션타임키
				V_ROOTL										VARCHAR2(10);	 -- 원인공정(Z1 ~ Z9) 또는 귀책업체
        /* End of Add (2025/10/21) */

      CURSOR CUR_ORDER IS
          SELECT mmh.corcd              AS corcd        -- 법인코드
               , mmh.bizcd              AS bizcd        -- 사업장코드
               , NVL(IN_PROC_DATE,TO_CHAR(SYSDATE,IN_DATE_TYPE))
                                        AS proc_date    -- 처리일자
               , TO_CHAR(mmd.yardno)    AS yard         -- FR 창고
               , mmd.partno             AS partno       -- 품번
               , mmh.bizcd              AS bizcd_to     -- 사업장코드(TO)
               , TO_CHAR(mmd.yardno_to) AS yard_to      -- TO 창고
               , mmd.partno             AS partno_to    -- 품번(TO)
               --, mmd.appr_qty           AS qty          -- 이동수량
               , SUM(mml.req_qty)       AS qty          -- 이동수량
               , 'EA'                   AS unit         -- 단위
               , IN_USER_ID             AS user_id      -- 등록자
               , NVL(IN_PROC_DATE,TO_CHAR(SYSDATE,IN_DATE_TYPE))
                                        AS msp_date     -- 전기일자
               , mmd.vendcd             AS vendcd
               --, mmd.inadeq_line_id     AS INADEQ_LINE_ID
               , mml.inadeq_line_id     AS INADEQ_LINE_ID
            FROM mm4090_h mmh
               , mm4090_d mmd
               , mm4090_l mml
           WHERE mmh.corcd           = IN_CORCD
             AND mmh.bizcd           = IN_BIZCD
             AND mmh.in_out_order_no = IN_IN_OUT_ORDER_NO
             AND mmd.corcd           = mmh.corcd
             AND mmd.bizcd           = mmh.bizcd
             AND mmd.other_header_id = mmh.other_header_id
             AND mml.corcd           = mmd.corcd
             AND mml.bizcd           = mmd.bizcd
             AND mml.other_line_id   = mmd.other_line_id
             /* Added by SKJIN (2025/08/31) : 유효한 이동지시 & 이동미처리 건만 FILTERING */
             AND MMH.USE_FLAG = 'Y'
             AND MML.USE_FLAG = 'Y'
             AND MML.RESULT_QTY = 0
             /* End of Add (2025/08/31) */
           GROUP BY
           mmh.corcd, mmh.bizcd, IN_PROC_DATE,TO_CHAR(mmd.yardno),mmd.partno
               , mmh.bizcd, TO_CHAR(mmd.yardno_to), mmd.vendcd, mml.inadeq_line_id
             ;
    BEGIN
        SELECT MAX(mmh.etc_reasoncd)
        INTO   V_PROC_TYPE
        FROM   mm4090_h mmh
        WHERE  mmh.in_out_order_no = IN_IN_OUT_ORDER_NO
        ;

        IF V_PROC_TYPE IN ('O50','O80','O90') THEN

            FOR C1 IN CUR_ORDER LOOP
                -- -----------------------------------------------------------------
                -- 특별재고 지시자
                -- -----------------------------------------------------------------
                PKG_QS07300.GET_ORDERNO(C1.CORCD, C1.BIZCD, C1.INADEQ_LINE_ID, C1.PARTNO, V_SO_BKZ, V_ORDNO, V_SEQNO);

                -- -----------------------------------------------------------------
                -- 창고간 재고이동 MES DOC 번호 생성
                -- -----------------------------------------------------------------
                SELECT seq_mm4093.nextval
                INTO   v_doc_no
                FROM   DUAL;

								-- -----------------------------------------------------------------
                -- 단위확인
                -- -----------------------------------------------------------------
				        BEGIN
				        	SELECT A.MEINS
				            INTO V_PO_UNIT
				            FROM CD0050 A
				            WHERE A.BUKRS = IN_CORCD
				              AND A.WERKS = IN_BIZCD
				              AND A.MATNR = C1.partno
				              ;
								EXCEPTION WHEN OTHERS THEN
                     V_PO_UNIT := NULL;
				        END;

								IF (V_PO_UNIT = 'G') THEN
		                v_conv_unit := 'G';
		                v_conv_move_value := TO_NUMBER(NVL(C1.qty ,0)) * 1000;
		            ELSE
		            		v_conv_unit := V_PO_UNIT;
		                v_conv_move_value := TO_NUMBER(NVL(C1.qty ,0));
		            END IF;


                BEGIN
                    INSERT INTO mm4093(
                           corcd          -- 1
                          ,bizcd          -- 2
                          ,mes_docno      -- 3
                          ,mov_div        -- 4
                          ,work_date      -- 5
                          ,fr_yardno      -- 6
                          ,fr_partno      -- 7
                          ,to_bizcd       -- 8
                          ,to_yardno      -- 9
                          ,to_partno
                          ,work_qty       -- 10
                          ,fr_work_qty
                          ,to_work_qty
                          ,unit           -- 11
                          -- ----------------------------------------------------------
                          ,msp_date
                          ,time_zonecd
                          -- ----------------------------------------------------------
                          ,insert_date
                          ,insert_id
                          ,so_bkz
                          ,fr_ordno
                          ,fr_seq
                          ,to_ordno
                          ,to_seq
                          -- ----------------------------------------------------------
                          ,org_unit
                          ,org_to_qty
                          )
                   VALUES(
                           C1.corcd                  -- 법인코드
                          ,C1.bizcd                  -- 사업장코드
                          ,v_doc_no                  -- MESDOC 번호
                          ,'311'                     -- SAP 이동유형
                          ,C1.proc_date              -- 처리일자
                          ,C1.yard                 -- FR 창고
                          ,C1.partno                 -- 품번
                          ,C1.bizcd                  -- 사업장코드(TO)
                          ,C1.yard_to              -- TO 창고
                          ,C1.partno                 -- 품번(TO)
                          -- ,C1.qty                    -- 이동수량
                          , v_conv_move_value
                          , v_conv_move_value
                          , v_conv_move_value
                         -- ,C1.unit                   -- 단위
                         , v_conv_unit
                          -- ----------------------------------------------------------
                          ,C1.msp_date              --
                          ,''                        --
                          -- ----------------------------------------------------------
                          ,SYSDATE                   -- 처리일자
                          ,IN_USER_ID                -- 등록자
                          ,v_so_bkz
                          ,v_ordno
                          ,v_seqno
                          ,''
                          ,''
                          ,'EA'
                          ,C1.qty
                          );
                END;
            END LOOP;
        ELSIF V_PROC_TYPE = 'O70' THEN

            FOR C1 IN CUR_ORDER LOOP
                -- -----------------------------------------------------------------
                -- 특별재고 지시자 -- 반품의 경우 해당x
                -- -----------------------------------------------------------------
                PKG_QS07300.GET_ORDERNO(C1.CORCD, C1.BIZCD, C1.INADEQ_LINE_ID, C1.PARTNO, V_SO_BKZ, V_ORDNO, V_SEQNO);


                -- -----------------------------------------------------------------
                -- 반품번호 생성
                -- -----------------------------------------------------------------
                SELECT NVL(MAX(mm.rtnno), 0) + 1
                INTO   v_rtnno
                FROM   mm2030  mm
                WHERE  1=1  -- 2019-12-30
                -- AND     mm.corcd = IN_CORCD  -- 2019-12-30
                -- AND    mm.bizcd = IN_BIZCD   -- 2019-12-30
                ;

                -- -----------------------------------------------------------------
                -- 반품차수 생성
                -- -----------------------------------------------------------------
                SELECT NVL(MAX(mm.rtn_cnt), 1000) + 1
                INTO   v_rtn_cnt
                FROM   mm2030   mm
                WHERE  mm.corcd     = IN_CORCD
                AND    mm.bizcd     = IN_BIZCD
                AND    mm.rtn_date  = IN_PROC_DATE--IN_TXN_DATE
                ;

								-- -----------------------------------------------------------------
                -- 단위확인
                -- -----------------------------------------------------------------
				        BEGIN
				        	SELECT A.MEINS
				            INTO V_PO_UNIT
				            FROM CD0050 A
				            WHERE A.BUKRS = IN_CORCD
				              AND A.WERKS = IN_BIZCD
				              AND A.MATNR = C1.partno
				              ;
								EXCEPTION WHEN OTHERS THEN
                     V_PO_UNIT := NULL;
				        END;

								IF (V_PO_UNIT = 'G') THEN
		                v_conv_unit := 'G';
		                v_conv_move_value := TO_NUMBER(NVL(C1.qty ,0)) * 1000;
		            ELSE
		            		v_conv_unit := V_PO_UNIT;
		                v_conv_move_value := TO_NUMBER(NVL(C1.qty ,0));
		            END IF;

                BEGIN
                INSERT INTO mm2030 (
                       corcd                  -- 1
                      ,bizcd                  -- 2
                      ,rtnno                  -- 3
                      ,rtn_cnt
                      ,mat_rtn_div            -- 4
                      ,rtn_date               -- 5
                      ,vendcd                 -- 6
                      ,vendorcd
                      ,yardno                 -- 7
                      ,partno                 -- 8
                      ,rtn_qty                -- 9
                      ,unit                   -- 10
                      ,ordno                  -- 11
                      ,ordno_seq              -- 12
                      ,remark                 -- 13
                      ,mat_type
                      ,mat_rtn_type
                      ,proccd
                      -- ----------------------------------------------------------
                      ,msp_date
                      ,time_zonecd
                      -- ---------------------------------------------------------------
                      ,mov_div
                      ,insert_date
                      ,insert_id
                      -- --------------------------------------------------------------
                      ,org_unit
                      ,org_to_qty

                    )
                    VALUES(
                       C1.corcd               -- 1
                      ,C1.bizcd               -- 2
                      ,v_rtnno                -- 3
                      ,v_rtn_cnt
                      ,'161'                  -- IN_SAP_MOVE_DIV        -- 4
                      ,C1.proc_date           -- IN_TXN_DATE            -- 5
                      ,C1.vendcd              -- 6
                      ,C1.vendcd
                      ,C1.yard                -- 7
                      ,C1.partno              -- 8
                      -- ,C1.qty                 -- 9
                      , v_conv_move_value
                     -- ,C1.unit                -- v_conv_unit            -- 10
                      , v_conv_unit
                      ,''                     -- IN_ORDER_NO            -- 11
                      ,''                     -- IN_ORDER_SEQ           -- 12
                      ,''                     -- 13
                      ,'EAM'
                      ,'EHA'                  -- v_rtn_class
                      ,'ZZ'
                      -- ----------------------------------------------------------
                      ,C1.msp_date            -- v_msp_date
                      ,''                     -- IN_TIME_ZONECD
                      -- ---------------------------------------------------------------
                      ,'161'                  -- IN_SAP_MOVE_DIV
                      ,SYSDATE
                      ,C1.user_id
                       -- --------------------------------------------------------------
                      ,'EA'                   --IN_UNIT
                      ,C1.qty
                    );
                END;
            END LOOP;

        ELSIF V_PROC_TYPE = 'O20' THEN

            FOR C1 IN CUR_ORDER LOOP
                -- -----------------------------------------------------------------
                -- 특별재고 지시자
                -- -----------------------------------------------------------------
                PKG_QS07300.GET_ORDERNO(C1.CORCD, C1.BIZCD, C1.INADEQ_LINE_ID, C1.PARTNO, V_SO_BKZ, V_ORDNO, V_SEQNO);

                -- ---------------------------------------------------------------------
                -- 1. 기타입출고번호 생성
                -- ---------------------------------------------------------------------
                SELECT NVL(MAX(mm.etc_transno), 0) + 1
                INTO   v_next_id
                FROM   mm2040    mm
                WHERE  1=1
                -- AND    mm.corcd  = IN_CORCD  -- 2019-12-30
                -- AND    mm.bizcd  = IN_BIZCD  -- 2019-12-30
                ;

                -- ---------------------------------------------------------------------
                -- 2. 기타입출고차수 생성
                -- ---------------------------------------------------------------------
                SELECT NVL(MAX(m2.trans_cnt), 0) + 1
                INTO   v_next_no
                FROM   mm2040        m2
                WHERE  m2.corcd      = IN_CORCD
                AND    m2.bizcd      = IN_BIZCD
                --AND    m2.trans_date = IN_TXN_DATE
                ;

                -- ---------------------------------------------------------------------
                -- MES DOC NO 생성
                -- ---------------------------------------------------------------------

                SELECT seq_mm4093.nextval
                INTO   v_doc_no
                FROM   DUAL;

								-- -----------------------------------------------------------------
                -- 단위확인
                -- -----------------------------------------------------------------
				        BEGIN
				        	SELECT A.MEINS
				            INTO V_PO_UNIT
				            FROM CD0050 A
				            WHERE A.BUKRS = IN_CORCD
				              AND A.WERKS = IN_BIZCD
				              AND A.MATNR = C1.partno
				              ;
								EXCEPTION WHEN OTHERS THEN
                     V_PO_UNIT := NULL;
				        END;

								IF (V_PO_UNIT = 'G') THEN
		                v_conv_unit := 'G';
		                v_conv_move_value := TO_NUMBER(NVL(C1.qty ,0)) * 1000;
		            ELSE
		            		v_conv_unit := V_PO_UNIT;
		                v_conv_move_value := TO_NUMBER(NVL(C1.qty ,0));
		            END IF;

                -- ---------------------------------------------------------------------
                -- 폐기 처리
                -- ---------------------------------------------------------------------
                BEGIN
                    INSERT INTO mm2040(
                        corcd                      -- 1
                       ,bizcd                      -- 2
                       ,etc_transno                -- 3
                       ,trans_cnt                  -- 4
                       ,io_div                     -- 5
                       ,mes_doc_no                 -- 6
                       ,mov_div                    -- 7
                       ,etc_reasoncd               -- 8
                       ,trans_date                 -- 9
                       ,cost_center                -- 10
                       ,yardno                     -- 11
                       ,partno                     -- 12
                       ,mat_type                   -- 13
                       ,out_qty                    -- 14
                       ,unit                       -- 15
                       ,vincd                      -- 16
                       ,proccd                     -- 17
                       -- ----------------------------------------------------------
                       ,msp_date                   -- 18
                       ,time_zonecd                -- 19
                       -- ----------------------------------------------------------
                       ,so_bkzf
                       ,sale_ordno
                       ,sale_seqno
                       -- --------------------------------------------------------------
                       ,insert_date                -- 20
                       ,insert_id                  -- 21
                       ,update_date
                       ,update_id
                       -- --------------------------------------------------------------
                       ,org_unit
                       ,org_to_qty
                    )
                    VALUES(
                        C1.CORCD                   -- 1
                       ,C1.BIZCD                   -- 2
                       ,v_next_id                  --
                       ,v_next_no                  --
                       ,'ERI'                      --
                       ,v_doc_no                   --
                       ,'551'                      --
                       ,'551'                      --
                       ,C1.proc_date               --
                       ,''                         --
                       ,C1.yard                    --
                       ,C1.partno                  --
                       ,'EAM'                      --
                       -- ,C1.qty                     --
                       ,v_conv_move_value
                       --,C1.unit                    --
                       ,v_conv_unit
                       ,NVL('','ETC')
                       ,'ZZ'
                       -- ----------------------------------------------------------
                       ,C1.msp_date
                       ,''                         -- IN_TIME_ZONECD
                       -- ----------------------------------------------------------
                       ,v_so_bkz
                       ,v_ordno
                       ,v_seqno
                       -- --------------------------------------------------------------
                       ,SYSDATE
                       ,C1.user_id
                       ,SYSDATE
                       ,C1.user_id
                       -- --------------------------------------------------------------
                       ,C1.unit
                       ,C1.qty
                    );
                END;

        				/* Added by SKJIN (2025/10/21) : 공정수불부-불량폐기 데이터 I/F */
								------------------------------------------------------------------------
								-- 공정수불부 - 불량폐기 데이터 I/F
								-- 후공정 반입건(IPQC) 판정 중 폐기판정건에 한해서 I/F
								------------------------------------------------------------------------

								V_VENDCD := NULL;
								V_WORKORDER := NULL;
								V_LINECD := NULL;
								V_SERIALNO := NULL;
								V_TRAN_TMK := NULL;
								V_ROOTL := NULL;

								-- IPQC (후공정반입에 의한 불량등록) 인지 확인
								SELECT COUNT(*), MAX(QL.VENDCD), MAX(QL.WORKORDER), MAX(QL.LINECD), MAX(QL.RESERVE11), MAX(QL.RESERVE10)
								INTO V_CNT, V_VENDCD, V_WORKORDER, V_LINECD, V_SERIALNO, V_TRAN_TMK
						 		FROM QS5060 QD  -- 품질판정 DETAIL
						 		   , QS5070 QH  -- 품질판정 HEADER
								   , QS4160 QL  -- 공정불량
								WHERE QD.INADEQ_LINE_ID = C1.INADEQ_LINE_ID
								  AND QD.USE_FLAG = 'Y'
								  AND QH.INADEQ_ID = QD.INADEQ_ID
								  AND QH.STAT_FLAG = 'B'  -- 판정완료
								  AND QH.USE_FLAG = 'Y'
								  AND QL.WIP_DEFECT_ID = QD.WIP_DEFECT_ID
								  AND QL.USE_FLAG = 'Y'
								  AND QL.RESERVE09 = 'B' -- IPQC (후공정반입에 의한 불량등록)
							  --GROUP BY QD.INADEQ_LINE_ID
								;

								-- IPQC 불량 등록 아니면 건너뛰기
								IF V_CNT = 0 THEN
										CONTINUE;
								END IF;

								-- 귀책구분 = '당사'인 경우 불량 원인공정 찾기
						    SELECT MIN(M1.RESERVE03)
						    INTO V_ROOTL
				        FROM QS5210 M1
				           , QS5230 M2
				        WHERE M1.INADEQ_LINE_ID = C1.INADEQ_LINE_ID
				          AND M1.PARTNO = C1.PARTNO
				          AND M1.USE_YN = 'Y'
				          AND M2.SETTLE_FAULT_ID = M1.SETTLE_FAULT_ID
				          AND M2.USE_YN = 'Y'
				          AND (M2.RESERVE02 IS NULL OR TO_NUMBER(REPLACE(M2.RESERVE02, ',', '')) <= C1.QTY)
				          AND M1.RESERVE01 = 'L'  -- 귀책구분('L' : 당사, 'V' : 업체)
				          AND EXISTS (SELECT *
				          						FROM XD0410 -- 유형코드 상세
				          						WHERE CLASS_ID = '69'  -- 라인그룹 CLASS
				          						  AND TYPECD = M1.RESERVE03
				          						  AND USE_YN = 'Y')
				        ;

				        -- 불량원인공정을 못 찾았고, 귀책구분 = '업체' 인 경우 귀책업체 찾기
				        IF V_ROOTL IS NULL THEN
								    SELECT MIN(M1.RESERVE04)
								    INTO V_ROOTL
						        FROM QS5210 M1
						           , QS5230 M2
						        WHERE M1.INADEQ_LINE_ID = C1.INADEQ_LINE_ID
						          AND M1.PARTNO = C1.PARTNO
						          AND M1.USE_YN = 'Y'
						          AND M2.SETTLE_FAULT_ID = M1.SETTLE_FAULT_ID
						          AND M2.USE_YN = 'Y'
						          AND (M2.RESERVE02 IS NULL OR TO_NUMBER(REPLACE(M2.RESERVE02, ',', '')) <= C1.QTY)
						          AND M1.RESERVE01 = 'V'  -- 귀책구분('L' : 당사, 'V' : 업체)
						        ;
				        END IF;

								IF V_TRAN_TMK IS NOT NULL THEN
									V_TRAN_TMK := V_TRAN_TMK || '000000';
								END IF;

								-- MES자재문서번호 생성
								V_MES_DOC :=  TO_CHAR(SYSDATE, 'YYYY') || LPAD(IF12.SEQ_ZPPT20110.NEXTVAL, 12, '0');

								INSERT INTO IF12.ZPPT20110
						    (  BUKRS  -- 법인코드
						     , WERKS  -- 사업장 코드
						     , MES_DOC  -- MES 자재문서번호
						     , IF_DATE
						     , IF_TIME
						     , BWART  -- 이동유형 (T551: 불량폐기)
						     , BUDAT  -- 전기일(YYYYMMDD)
						     , BKTXT  -- 문서헤더텍스트
						     , KOSTL	-- 코스트센터
						     , LGORT  -- FROM 저장위치(창고)
						     , LOCAT_O -- FROM 로케이션(라인그룹코드. Z1 ~ Z9)
						     , LIFNR_O  -- FROM 공급업체 코드 (외주업체에서 입고된 품번인 경우만 입력)
						     , MATNR  -- 자재번호
						     , SOBKZ	-- 특별재고지시자
						     , UMWRK	-- TO 플랜트
						     , UMLGO, LOCAT_I, LIFNR_I, UMMAT
						     , ROOTL	-- 발생LOCATION
						     , GRUND	-- 이동사유
						     , SGTXT	-- 텍스트
						     , PLNUM	-- 작업지시
						     , MENGE	-- 폐기수량
						     , MEINS	-- 기본단위
						     , EBELN	-- 구매오더번호
						     , EBELP	-- 구매오더 SEQ
						     , ZRSLT_SAP, ZMSG_SAP, ZDATE_SAP, ZTIME_SAP, ZDATE_PO
						     , ETC2  -- IN_IN_OUT_ORDER_NO
						     , ETC3  -- IN_ADEQ_LINE_ID
						    )
								VALUES
								(  C1.CORCD  -- 법인코드
								 , C1.BIZCD  -- 사업장코드
								 , V_MES_DOC  -- MES 자재문서번호
								 , TO_CHAR(SYSDATE, 'YYYYMMDD')  -- IF일자(YYYYMMDD)
								 , TO_CHAR(SYSDATE, 'HH24MISS')  -- IF시간(HH24MISS)
								 --, 'T551'  -- 이동유형
								 , DECODE(FN_GET_PROC_REP_LINE('1', C1.CORCD, V_LINECD), V_ROOTL, 'T551', 'T553')
								 , TO_CHAR(TO_DATE(C1.PROC_DATE, IN_DATE_TYPE), 'YYYYMMDD')
								 , 'SCRAP'  -- 문서 헤더 텍스트
								 , NULL -- 코스트센터
								 , FN_GET_YARDNO(C1.CORCD, C1.BIZCD, V_LINECD)  -- FROM 저장위치 (창고)
								 , FN_GET_PROC_REP_LINE('1', C1.CORCD, V_LINECD) -- FROM 로케이션 (라인그룹코드. Z1 ~ Z9)
								 , V_VENDCD -- FROM 공급업체 코드 (외주업체에서 입고된 경우만 값 입력)
								 , C1.PARTNO  -- 자재번호
								 , NULL -- 특별재고지시자
								 , C1.BIZCD  -- TO 플랜트
								 , NULL, NULL, NULL, NULL
								 , V_ROOTL -- 발생LOCATION
                 , NULL  -- 이동사유
                 , NULL -- 텍스트
                 , V_WORKORDER -- 작업지시
     						 , V_CONV_MOVE_VALUE  -- 폐기수량
                 , V_CONV_UNIT	-- 기본단위
                 , NULL -- 구매오더번호
                 , NULL -- 구매오더 SEQ
                 , NULL, NULL, NULL, NULL, NULL
                 , IN_IN_OUT_ORDER_NO
                 , TO_CHAR(C1.INADEQ_LINE_ID)
                )
								;
								/* End Of Add (2025/10/21) : 공정수불부-불량폐기 데이터 I/F */

            END LOOP;
        END IF;

        /*-- ----------------------------------------------------------------------------
        -- 기타입출고계획헤더 USE_FLAG = 'N'
        -- ----------------------------------------------------------------------------
        UPDATE MM4090_H MMH
        SET    MMH.USE_FLAG = 'N',
               MMH.EDIT_USER_ID = IN_USER_ID,
               MMH.EDIT_DATE = SYSDATE
        WHERE  MMH.CORCD = IN_CORCD
        AND    MMH.BIZCD = IN_BIZCD
        AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO;*/


        -- ----------------------------------------------------------------------------
        -- 기타입출고계획라인 실적처리
        -- ----------------------------------------------------------------------------
        UPDATE MM4090_L MML
        SET    MML.RESULT_QTY = MML.REQ_QTY
        WHERE  MML.OTHER_LINE_ID
        IN (SELECT MMD.OTHER_LINE_ID
            FROM   MM4090_H MMH
                 , MM4090_D MMD
            WHERE  MMH.CORCD = IN_CORCD
            AND    MMH.BIZCD = IN_BIZCD
            AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO
            AND    MMD.CORCD = MMH.CORCD
            AND    MMD.BIZCD = MMH.BIZCD
            AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID);

        -- ----------------------------------------------------------------------------
        -- 기타입출고계획헤더 USE_FLAG = 'N'  MES 지시서 스캔 X
        -- ----------------------------------------------------------------------------
        UPDATE imm4070_p mmp
        SET    mmp.interface_flag = 'N',
               mmp.use_yn         = 'N',
               mmp.iud            = 'U',
               mmp.if1_yn         = 'N',
               mmp.if2_yn         = 'N',
               mmp.if3_yn         = 'N',
               mmp.if4_yn         = 'N',
               mmp.if5_yn         = 'N',
               mmp.update_user_id = IN_USER_ID,
               mmp.update_date    = SYSDATE,
               mmp.reg_dtm        = TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
        WHERE  mmp.corcd = IN_CORCD
        AND    mmp.bizcd = IN_BIZCD
        AND    mmp.interface_no = IN_IN_OUT_ORDER_NO;

    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
            NULL;
        WHEN OTHERS THEN
        		--ROLLBACK;
            NULL;
    END PROCESS_MASTER;

    PROCEDURE REMOVE_MASTER(
        IN_CORCD                  IN  VARCHAR2    -- 법인코드
       ,IN_BIZCD                  IN  VARCHAR2    -- 사업장코드
       ,IN_IN_OUT_ORDER_NO        IN  VARCHAR2    -- 기타입출고계획헤더_ID
       ,IN_USER_ID                IN  VARCHAR2    -- 작업자
       ,IN_DATE_TYPE              IN  VARCHAR2    -- 날짜포멧
       ------------------------------------------------
       --,OUT_CURSOR                OUT REF_CURSOR  -- OUT CURSOR
    )
    AS
        -- ----------------------------------------------------------------------------
        -- 변수 선언
        -- ----------------------------------------------------------------------------
        -- ----------------------------------------------------------------------------
        -- EXCEPTION
        -- ---------------------------------------------------------------------
        V_RUN_EXCEPTION           EXCEPTION;
        V_RUN_CODE                VARCHAR2(20);
        V_RUN_MSG                 VARCHAR2(500);
    BEGIN
        -- ----------------------------------------------------------------------------
        -- 기타입출고계획라인 USE_FLAG = 'N'.
        -- ----------------------------------------------------------------------------
        /*UPDATE MM4090_D MMD
        SET    MMD.USE_FLAG = 'N',
               MMD.EDIT_USER_ID = IN_USER_ID,
               MMD.EDIT_DATE = SYSDATE
        WHERE  MMD.CORCD = IN_CORCD
        AND    MMD.BIZCD = IN_BIZCD
        AND    MMD. = IN_IN_OUT_ORDER_NO;*/

        -- ----------------------------------------------------------------------------
        -- 기타입출고계획헤더 USE_FLAG = 'N'
        -- ----------------------------------------------------------------------------
        UPDATE MM4090_H MMH
        SET    MMH.USE_FLAG = 'N',
               MMH.EDIT_USER_ID = IN_USER_ID,
               MMH.EDIT_DATE = SYSDATE
        WHERE  MMH.CORCD = IN_CORCD
        AND    MMH.BIZCD = IN_BIZCD
        AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO;

        -- ----------------------------------------------------------------------------
        -- 기타입출고실적라인 USE_FLAG = 'N'.
        -- ----------------------------------------------------------------------------
        UPDATE MM4090_L MML
        SET    MML.USE_FLAG = 'N'
        WHERE  MML.OTHER_LINE_ID
        IN (SELECT MMD.OTHER_LINE_ID
            FROM   MM4090_H MMH
                 , MM4090_D MMD
            WHERE  MMH.CORCD = IN_CORCD
            AND    MMH.BIZCD = IN_BIZCD
            AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO
            AND    MMD.CORCD = MMH.CORCD
            AND    MMD.BIZCD = MMH.BIZCD
            AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID);

        -- ----------------------------------------------------------------------------
        -- 기타입출고계획헤더 USE_FLAG = 'N'
        -- ----------------------------------------------------------------------------
        UPDATE imm4070_p mmp
        SET    mmp.interface_flag = 'N',
               mmp.use_yn         = 'N',
               mmp.iud            = 'D',
               mmp.if1_yn         = 'N',
               mmp.if2_yn         = 'N',
               mmp.if3_yn         = 'N',
               mmp.if4_yn         = 'N',
               mmp.if5_yn         = 'N',
               mmp.update_user_id = IN_USER_ID,
               mmp.update_date    = SYSDATE
        WHERE  mmp.corcd = IN_CORCD
        AND    mmp.bizcd = IN_BIZCD
        AND    mmp.interface_no = IN_IN_OUT_ORDER_NO;
    EXCEPTION
        WHEN V_RUN_EXCEPTION THEN
            NULL;
        WHEN OTHERS THEN
            NULL;
    END REMOVE_MASTER;

    PROCEDURE INQUERY_PRINT_HEADER
    (
        IN_CORCD             IN VARCHAR2,
        IN_BIZCD             IN VARCHAR2,
        IN_IN_OUT_ORDER_NO   IN VARCHAR2,
        IN_EMPNO             IN VARCHAR2,
        IN_LANG_SET          IN VARCHAR2,
        OUT_CURSOR           OUT REF_CURSOR
    )
    IS
    V_CORNM   VARCHAR2(100);
    BEGIN

    SELECT T.CORNM
    INTO V_CORNM
    FROM XD2000 T
    WHERE T.CORCD = IN_CORCD
    ;

    OPEN OUT_CURSOR FOR
        SELECT  TO_CHAR(SYSDATE, 'DD/MM/YYYY')                  AS PRINT_DATE,
                TO_CHAR(SYSDATE, 'HH24:MI:SS')                  AS PRINT_TIME,
                MAX(I.USERNAME)                                 AS USERNM,
                V_CORNM                                         AS CORNM
        FROM    XD1120 I
        WHERE   I.USERID = IN_EMPNO;

    END INQUERY_PRINT_HEADER;

    -- -------------------------------------------------------------------------
    -- 출고지시서 조회 : 이동, 폐기, 업체
    -- 출고 유형 : O47A:부적합이동, O47B:폐기출고, O47C:업체반송, O47D:부적합입고
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_PRINT_TARGET(
        IN_CORCD              IN VARCHAR2 -- 법인
       ,IN_BIZCD              IN VARCHAR2 -- 사업장
       ,IN_PARTNO             IN VARCHAR2 -- 품번
       ,IN_DEPT               IN VARCHAR2 -- 부서
       ,IN_PROPOSAL_NO        IN VARCHAR2 -- 품의번호
       ,IN_YARDNO             IN VARCHAR2 -- 창고
       ,IN_FOR_DIV            IN VARCHAR2 -- 출고유형
       ,IN_INOUT_DATE_FR      IN VARCHAR2 -- 입출고일 FROM
       ,IN_INOUT_DATE_TO      IN VARCHAR2 -- 입출고일 TO
       ,IN_DATE_TYPE          IN VARCHAR2 -- 날짜유형
       ,IN_LANG_SET           IN VARCHAR2 -- 언어코드
       ,OUT_CURSOR           OUT REF_CURSOR
    ) AS
    BEGIN

    OPEN OUT_CURSOR FOR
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
                                       AS MEASURE_DATE     -- 판정일          --     ,
               ,NULL                   AS FORO_DIV     -- 사용X
               ,MH.ETC_REASONCD        AS IN_OUT_TYPE
               ,QL.IMPUTATION_DEPT     AS IMPUTATION_DEPT
               ,MD.PARTNO              AS PARTNO
               ,MD.PNO                 AS PNO
               ,FN_GET_PARTNM(MD.CORCD, MD.PARTNO, IN_LANG_SET)--IN_LANG_SET)
                                       AS PARTNAME         -- 품명
               ,MD.VINCD               AS VINCD
               ,FN_GET_ITEMNM_SAP(MD.CORCD, MD.PARTNO, IN_LANG_SET)
                                       AS ITEMCD        -- 품목
               ,MD.YARDNO              AS ST_YARDNO
               ,MD.YARDNO              AS ST_YARDNM
               ,MD.YARDNO_TO           AS ED_YARDNO
               ,MD.YARDNO_TO           AS ED_YARDNM
               ,MD.LOCCD               AS LOCCD
               ,MD.LOT_NO              AS LOT_NO
               ,MD.PALLET_NO           AS PALLET_NO
               ,MD.BOX_NO              AS BOX_NO
               --,NULL                   AS MOVE_QTY
               ,MD.PLAN_QTY            AS REQ_QTY
               ,ML.RESULT_QTY          AS RESULT_QTY
               ,MH.JOB_TYPE            AS JOB_TYPE
               ,NULL                   AS CUSTCD
               ,QL.INADEQ_LINE_ID      AS INADEQ_LINE_ID
               ,MD.ITEM_TYPE           AS ITEM_TYPE
               ,MD.PROCCD              AS PROCCD
          --------------------------------------------------------------------------------
               ,MD.VENDCD              AS VENDCD
               ,NULL                   AS SETTLE_FAULT_ID
               ,NULL                   AS SETTLE_RETURN_ID
               ,QL.IQC_LINE_ID         AS IQC_LINE_ID        -- 수입검사 ID
               ,QL.QC_ITEMREQ_LINE_ID  AS QC_ITEMREQ_LINE_ID -- 자재품질판정의뢰라인 ID
               ,QL.WIP_DEFECT_ID       AS WIP_DEFECT_ID      -- 공정자재불량 ID
               ,QL.PM_QC_REQ_LINE_ID   AS PM_QC_REQ_LINE_ID   -- 생산품질판정의뢰라인 ID
               ,QL.QC_FINAL_ID         AS QC_FINAL_ID        -- 최종검사 ID
      ------------------------------------------------------------------------------------
               ,MD.MES_IF_FLAG         AS MES_IF_FLAG        -- MES 인터페이스 여부
               ,MH.PROPOSAL_NO         AS PROPOSAL_NO   -- 품의번호
          FROM MM4090_H MH
             , MM4090_D MD
             , MM4090_L ML
             , QS5070   QH
             , QS5060   QL
         WHERE MH.OTHER_HEADER_ID = MD.OTHER_HEADER_ID
           AND MD.OTHER_LINE_ID   = ML.OTHER_LINE_ID
           AND ML.INADEQ_LINE_ID  = QL.INADEQ_LINE_ID
           AND QL.INADEQ_ID       = QH.INADEQ_ID
         ORDER BY MH.IN_OUT_ORDER_NO, QH.INADEQ_CD
         ;

    END INQUIRY_PRINT_TARGET;


    -- -------------------------------------------------------------------------
    -- 출고지시서 발행 : 이동, 폐기, 업체
    -- 출고 유형 : O47A:부적합이동, O47B:폐기출고, O47C:업체반송
    -- -------------------------------------------------------------------------
    PROCEDURE INQUIRY_PRINT(
        IN_CORCD                   IN VARCHAR2 -- 법인
       ,IN_BIZCD                   IN VARCHAR2 -- 사업장
       ,IN_IN_OUT_ORDER_NO            IN VARCHAR2 -- 기타출고번호
       ,IN_LANG_SET                IN VARCHAR2 -- 언어코드
       -- ----------------------------------------------------------------------
       ,OUT_CURSOR                OUT REF_CURSOR
    ) AS
    BEGIN
        OPEN OUT_CURSOR FOR
        
        WITH FORO AS ( -- 고객반송입고번호 추가 20260403 HJM
				    SELECT
				        M1.OTHER_LINE_ID,
				        MAX(Q1.FORO_NO) AS FORO_NO
				    FROM MM4090_L M1
				    JOIN QS5060 Q3
				      ON Q3.INADEQ_LINE_ID = M1.INADEQ_LINE_ID
				    JOIN SD4080_D Q1
				      ON Q1.QC_PRODREQ_LINE_ID = Q3.QC_PRODREQ_LINE_ID
				    GROUP BY M1.OTHER_LINE_ID
				)
        SELECT ROW_NUMBER() OVER(PARTITION BY B.CORCD,B.BIZCD,B.IN_OUT_ORDER_NO ORDER BY B.OTHER_HEADER_ID DESC) AS SEQ
               --ROWNUM                        AS SEQ           -- 순번
             , C.PARTNO                      AS PARTNO        -- 품번
             , TO_CHAR(C.INPUT_DATE,'YYYY-MM-DD')
                                             AS TRANS_DATE
             , FN_GET_PARTNM(C.CORCD, C.PARTNO, IN_LANG_SET)
                                             AS PARTNM        -- 품명
             , pkg_mm_common.get_yard_name(C.CORCD,C.BIZCD,C.YARDNO) AS ST_YARDNM
             
--             , pkg_mm_common.get_yard_name(C.CORCD,C.BIZCD,C.YARDNO_TO) AS ED_YARDNM
             ,NVL(
					        NULLIF(TRIM(pkg_mm_common.get_yard_name(C.CORCD,C.BIZCD,C.YARDNO_TO)), ''),
					        F.FORO_NO
					   ) AS ED_YARDNM -- 고객반송입고번호 추가 20260403 HJM
             
             , C.VENDCD                      AS VENDCD
             , C.PLAN_QTY                    AS QTY
             , B.IN_OUT_ORDER_NO             AS ORDERNO
             , 'P' || B.IN_OUT_ORDER_NO      AS ORDERNO_BAR
             , (SELECT S.OBJECT_NM
                  FROM XD0511 S
                 WHERE S.OBJECT_ID = C.RESERVE01
                   AND S.LANG_SET = IN_LANG_SET)
                                             AS MEASURE_TYPE
             , (SELECT MAX(E.ETC_REASONNM)
                     FROM CD3070 E
                    WHERE E.ETC_REASONCD = B.ETC_REASONCD)
                                             AS IN_OUT_TYPE
        FROM (SELECT TRIM(X.COLUMN_VALUE.EXTRACT('e/text()')) IN_OUT_ORDER_NO
                FROM TABLE (XMLSEQUENCE(XMLTYPE(    '<e><e>'
                || REPLACE( IN_IN_OUT_ORDER_NO, '^', '</e><e>')
                || '</e></e>').EXTRACT('e/e'))) X) A
           , MM4090_H B
           , MM4090_D C
           , FORO F -- 고객반송입고번호 추가 20260403 HJM
       WHERE 1=1
         AND A.IN_OUT_ORDER_NO = B.IN_OUT_ORDER_NO
         AND B.CORCD = C.CORCD
         AND B.BIZCD = C.BIZCD
         AND B.OTHER_HEADER_ID = C.OTHER_HEADER_ID
         AND C.OTHER_LINE_ID = F.OTHER_LINE_ID (+) -- 고객반송입고번호 추가 20260403 HJM
        ;

    END INQUIRY_PRINT;

    /*
    ** ****************************************************************************
    **
    ** Program ID      : send_interface
    ** Program Name    : 기타입출고계획 Interface Sending.
    ** Funcion         :
    ** Refereneced By  :
    ** History
    ** ----------------------------------------------------------------------------
    ** Date          Version   Written By         Descritpion
    ** ----------------------------------------------------------------------------
    ** 2015-11-26    v1.0      Kim YongChul       Initial
    **
    ** ****************************************************************************
    */
    PROCEDURE send_interface(in_corcd                  IN  VARCHAR2    -- 법인코드
                            ,in_bizcd                  IN  VARCHAR2    -- 사업장코드
                            ,in_other_line_id          IN  NUMBER      -- 기타입출고계획라인_ID
                            ,in_transaction_code       IN  VARCHAR2    -- 트랜젝션코드
                             -------------------------------------------------
                            ,in_txn_user_id            IN  VARCHAR2    -- 작업자
                            ,in_txn_date               IN  DATE        -- 작업일
                            ,in_date_type              IN  VARCHAR2    -- 날짜포멧
                            -------------------------------------------------
                            ,out_return_code           OUT VARCHAR2    -- 리턴코드
                            ,out_return_msg            OUT VARCHAR2    -- 리턴메세지
                            )
    AS
        -- ----------------------------------------------------------------------------
        -- 변수 선언
        -- ----------------------------------------------------------------------------
        v_interface_id         NUMBER;  -- 인터페이스_ID
        v_rowchk               NUMBER;  -- 데이터중복확인
        -- ----------------------------------------------------------------------------
        v_default_lot_no       VARCHAR2(50) ;          -- Default Lot No
        v_default_pallet_no    VARCHAR2(50) ;          -- Default Pallet No
        --v_required_lot_no      VARCHAR2(50) ;          -- Lot No 필수여부
        --v_required_pallet_no   VARCHAR2(50) ;          -- Pallet No 필수여부
        -- ----------------------------------------------------------------------------
        -- Exception
        -- ----------------------------------------------------------------------------
        v_run_error            EXCEPTION;               -- 예외상황
    BEGIN
        -- -------------------------------------------------------------------------
        -- 필수값 체크
        -- -------------------------------------------------------------------------
        IF (in_date_type IS NULL) THEN
            out_return_code := 'E';
            out_return_msg  := 'Can not found Date Format!';
            RETURN;
        END IF;
        -- ----------------------------------------------------------------------------
        -- 사업장별 설정 추출.
        -- Default Lot_No, Pallet_No 수집
        -- ----------------------------------------------------------------------------
        v_default_lot_no     := PKG_SD_COMMON.get_def_lot_no     (in_corcd, in_bizcd); -- Default Lot No
        v_default_pallet_no  := PKG_SD_COMMON.get_def_pallet_no  (in_corcd, in_bizcd); -- Default Pallet No
        --v_required_lot_no    := PKG_SD_COMMON.get_req_lot_flag   (in_corcd, in_bizcd); -- Lot No 필수여부
        --v_required_pallet_no := PKG_SD_COMMON.get_req_pallet_flag(in_corcd, in_bizcd); -- Pallet No 필수여부
        -- ----------------------------------------------------------------------------
        -- I/F 처리(Send)
        -- 1.Interface ID 채번.
        -- 2.기타입고 I/F전송
        -- ----------------------------------------------------------------------------
        -- ----------------------------------------------------------------------------
        -- 1.Interface ID 채번.
        -- ----------------------------------------------------------------------------
        v_interface_id := SEQ_IMM4070_P.NEXTVAL;
        -- ----------------------------------------------------------------------------
        -- 2.중복 체크
        -- ----------------------------------------------------------------------------
        SELECT count(*)
        INTO   v_rowchk
        FROM   imm4070_p mmp
        WHERE  mmp.work_seq_no   = in_other_line_id;
        -- ----------------------------------------------------------------------------
        -- 3.기타입고 I/F전송
        -- ----------------------------------------------------------------------------
        IF v_rowchk > 0 THEN

            INSERT
            INTO   imm4070_p a
                  (interface_id           -- 인터페이스_ID
                  ,corcd                  -- 법인코드
                  ,bizcd                  -- 사업장코드
                  ,reg_dtm                -- 등록일시
                  ,transaction_code       -- 트랜젝션코드
                  ,sap_trancd             -- SAP 이동유형
                  ,interface_type         -- 인터페이스유형
                  ,interface_no           -- 인터페이스번호
                  ,interface_user_id      -- 인터페이스담당
                  ,interface_date         -- 인터페이스일자
                  ,interface_qty          -- 인터페이스수량
                  ,yardno                 -- 창고번호
                  ,yardno_to              -- TO_창고번호
                  ,loccd                  -- 적재위치코드
                  ,lot_no                 -- 로트번호
                  ,pallet_no              -- 팔레트번호
                  ,box_no                 -- 박스번호
                  ,job_type               -- 업무유형
                  ,partno                 -- 생산품번
                  ,vendcd                 -- 업체코드(입고처)
                  ,interface_flag         -- 인터페이스처리여부
                  ,interface_err_desc     -- 인터페이스에러내역
                  ,work_seq_no            -- 작업일련번호
                  ,use_yn                 -- 사용여부
                  ,remark                 -- 비고
                  ,iud                    -- IUD
                  ,if1_yn                 -- IF유무1
                  ,if2_yn                 -- IF유무2
                  ,if3_yn                 -- IF유무3
                  ,if4_yn                 -- IF유무4
                  ,if5_yn                 -- IF유무5
                  ,input_user_id          -- 등록담당자
                  ,input_date             -- 등록일자
                  ,update_user_id         -- 수정담당자
                  ,update_date            -- 수정일자
            )
            SELECT v_interface_id                           -- 인터페이스_ID
                  ,in_corcd                                 -- 법인코드
                  ,in_bizcd                                 -- 사업장코드
                  ,TO_CHAR(SYSDATE, 'yyyymmddhh24miss')     -- 등록일시
                  ,in_transaction_code                      -- 트랜젝션코드(기타입고(출고)지시서)
                  ,DECODE(mmh.etc_reasoncd,'O50','311'      -- 재작업이동
                                          ,'080','311'      -- 양품이동->불량창고
                                          ,'090','311'      -- 불량이동->양품창고
                                          ,'020','551'      -- 폐기
                                          ,'070','161')     -- 업체반송
                  ,mmh.etc_reasoncd                         -- 인터페이스유형(발생사유)
                  ,mmh.in_out_order_no                      -- 인터페이스번호(입출고지시번호)
                  ,in_txn_user_id                           -- 인터페이스담당
                  ,TO_CHAR(in_txn_date, 'yyyymmdd')         -- 인터페이스일자
                  ,mmd.appr_qty                             -- 인터페이스수량
                  ,mmd.yardno                               -- 창고번호
                  ,mmd.yardno_to                            -- TO_창고번호
                  ,mmd.loccd                                -- 적재위치코드
                  ,NVL(mmd.lot_no   , v_default_lot_no   )  -- 로트번호
                  ,NVL(mmd.pallet_no, v_default_pallet_no)  -- 팔레트번호
                  ,mmd.box_no                               -- 박스번호
                  ,mmh.job_type                             -- 업무유형
                  ,mmd.partno                               -- 생산품번
                  ,mmd.vendcd                               -- 입고업체
                  ,'N'                                      -- 인터페이스처리여부
                  ,NULL                                     -- 인터페이스에러내역
                  ,in_other_line_id                         -- 작업일련번호
                  ,'Y'                                      -- 사용여부
                  ,NULL                                     -- 비고
                  ,'U'                                      -- IUD
                  ,'N'                                      -- IF유무1
                  ,'N'                                      -- IF유무2
                  ,'N'                                      -- IF유무3
                  ,'N'                                      -- IF유무4
                  ,'N'                                      -- IF유무5
                  ,in_txn_user_id                           -- 등록담당자
                  ,in_txn_date                              -- 등록일자
                  ,in_txn_user_id                           -- 수정담당자
                  ,in_txn_date                              -- 수정일자
            FROM   mm4090_h mmh
                  ,mm4090_d mmd
            WHERE  mmd.other_line_id   = in_other_line_id
            AND    mmd.other_header_id = mmh.other_header_id;

        ELSE

            INSERT
            INTO   imm4070_p a
                  (interface_id           -- 인터페이스_ID
                  ,corcd                  -- 법인코드
                  ,bizcd                  -- 사업장코드
                  ,reg_dtm                -- 등록일시
                  ,transaction_code       -- 트랜젝션코드
                  ,sap_trancd             -- SAP 이동유형
                  ,interface_type         -- 인터페이스유형
                  ,interface_no           -- 인터페이스번호
                  ,interface_user_id      -- 인터페이스담당
                  ,interface_date         -- 인터페이스일자
                  ,interface_qty          -- 인터페이스수량
                  ,yardno                 -- 창고번호
                  ,yardno_to              -- TO_창고번호
                  ,loccd                  -- 적재위치코드
                  ,lot_no                 -- 로트번호
                  ,pallet_no              -- 팔레트번호
                  ,box_no                 -- 박스번호
                  ,job_type               -- 업무유형
                  ,partno                 -- 생산품번
                  ,vendcd                 -- 업체코드(입고처)
                  ,interface_flag         -- 인터페이스처리여부
                  ,interface_err_desc     -- 인터페이스에러내역
                  ,work_seq_no            -- 작업일련번호
                  ,use_yn                 -- 사용여부
                  ,remark                 -- 비고
                  ,iud                    -- IUD
                  ,if1_yn                 -- IF유무1
                  ,if2_yn                 -- IF유무2
                  ,if3_yn                 -- IF유무3
                  ,if4_yn                 -- IF유무4
                  ,if5_yn                 -- IF유무5
                  ,input_user_id          -- 등록담당자
                  ,input_date             -- 등록일자
                  ,update_user_id         -- 수정담당자
                  ,update_date            -- 수정일자
            )
            SELECT v_interface_id                           -- 인터페이스_ID
                  ,in_corcd                                 -- 법인코드
                  ,in_bizcd                                 -- 사업장코드
                  ,TO_CHAR(SYSDATE, 'yyyymmddhh24miss')     -- 등록일시
                  ,in_transaction_code                      -- 트랜젝션코드(기타입고(출고)지시서)
                  ,DECODE(mmh.etc_reasoncd,'O50','311'      -- 재작업이동
                                          ,'080','311'      -- 양품이동->불량창고
                                          ,'090','311'      -- 불량이동->양품창고
                                          ,'020','551'      -- 폐기
                                          ,'070','161')     -- 업체반송
                  ,mmh.etc_reasoncd                         -- 인터페이스유형(발생사유)
                  ,mmh.in_out_order_no                      -- 인터페이스번호(입출고지시번호)
                  ,in_txn_user_id                           -- 인터페이스담당
                  ,TO_CHAR(in_txn_date, 'yyyymmdd')         -- 인터페이스일자
                  ,mmd.appr_qty                             -- 인터페이스수량
                  ,mmd.yardno                               -- 창고번호
                  ,mmd.yardno_to                            -- TO_창고번호
                  ,mmd.loccd                                -- 적재위치코드
                  ,NVL(mmd.lot_no   , v_default_lot_no   )  -- 로트번호
                  ,NVL(mmd.pallet_no, v_default_pallet_no)  -- 팔레트번호
                  ,mmd.box_no                               -- 박스번호
                  ,mmh.job_type                             -- 업무유형
                  ,mmd.partno                               -- 생산품번
                  ,mmd.vendcd                               -- 입고업체
                  ,'N'                                      -- 인터페이스처리여부
                  ,NULL                                     -- 인터페이스에러내역
                  ,in_other_line_id                         -- 작업일련번호
                  ,'Y'                                      -- 사용여부
                  ,NULL                                     -- 비고
                  ,'I'                                      -- IUD
                  ,'N'                                      -- IF유무1
                  ,'N'                                      -- IF유무2
                  ,'N'                                      -- IF유무3
                  ,'N'                                      -- IF유무4
                  ,'N'                                      -- IF유무5
                  ,in_txn_user_id                           -- 등록담당자
                  ,in_txn_date                              -- 등록일자
                  ,in_txn_user_id                           -- 수정담당자
                  ,in_txn_date                              -- 수정일자
            FROM   mm4090_h mmh
                  ,mm4090_d mmd
            WHERE  mmd.other_line_id   = in_other_line_id
            AND    mmd.other_header_id = mmh.other_header_id;

        END IF;

        -- ----------------------------------------------------------------------------
        -- Return 처리
        -- ----------------------------------------------------------------------------
        out_return_code   := 'S';
        out_return_msg    := NULL;
    EXCEPTION
        -- ----------------------------------------------------------------------------
        -- 예외 처리
        -- ----------------------------------------------------------------------------
        WHEN OTHERS THEN
            out_return_code   := 'E';
            out_return_msg    := 'SQLCODE : ' || SQLCODE || ' | '
                              || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
    END send_interface;


    /*
    ** ****************************************************************************
    **
    ** Program ID      : save_mm4020
    ** Program Name    : 기타수불 등록, 현재고 조정.
    ** Funcion         :
    ** Refereneced By  :
    ** History
    ** ----------------------------------------------------------------------------
    ** Date          Version   Written By         Descritpion
    ** ----------------------------------------------------------------------------
    ** 2015-11-26    v1.0      Kim YongChul       Initial
    ** 2015-12-28    v1.1      Kim YongChul       (20151228)자재현재고관리 추가.
    **
    ** ****************************************************************************
    */
    PROCEDURE save_mm4020(in_corcd                  IN  VARCHAR2    -- 법인코드
                         ,in_bizcd                  IN  VARCHAR2    -- 사업장코드
                         ,in_other_line_id          IN  NUMBER      -- 기타입출고계획라인_ID
                         ,in_trans_cnt              IN  NUMBER      -- 수불차수
                         -------------------------------------------------
                         ,in_txn_user_id            IN  VARCHAR2    -- 작업자
                         ,in_txn_date               IN  DATE        -- 작업일
                         ,in_date_type              IN  VARCHAR2    -- 날짜포멧
                         -------------------------------------------------
                         ,out_trans_cnt             OUT NUMBER      -- 수불차수
                         ,out_return_code           OUT VARCHAR2    -- 리턴코드
                         ,out_return_msg            OUT VARCHAR2    -- 리턴메세지
                         )
    AS
        -- ----------------------------------------------------------------------------
        -- 변수 선언
        -- ----------------------------------------------------------------------------
        v_etc_transno          mm2040.etc_transno  %TYPE; -- 기타수불번호
        v_trans_cnt            mm2040.trans_cnt    %TYPE; -- 수불차수
        v_in_out_type          mm4090_h.in_out_type%TYPE; -- 입출고구분
        v_trans_date           mm2040.trans_date   %TYPE; -- 수불일자
        --v_row_count            NUMBER;
        -- ----------------------------------------------------------------------------
        v_default_loc_cd       VARCHAR2(50) ;          -- Default 적재위치
        v_default_lot_no       VARCHAR2(50) ;          -- Default Lot No
        v_default_pallet_no    VARCHAR2(50) ;          -- Default Pallet No
        --v_required_lot_no      VARCHAR2(50) ;          -- Lot No 필수여부
        --v_required_pallet_no   VARCHAR2(50) ;          -- Pallet No 필수여부
        -- ----------------------------------------------------------------------------
        -- Exception
        -- ----------------------------------------------------------------------------
        v_run_error            EXCEPTION;               -- 예외상황
    BEGIN
        -- ----------------------------------------------------------------------------
        -- 사업장별 설정 추출.
        -- Default Lot_No, Pallet_No 수집
        -- ----------------------------------------------------------------------------
        v_default_loc_cd     := PKG_SD_COMMON.get_def_loc_no     (in_corcd, in_bizcd); -- Default 적재위치
        v_default_lot_no     := PKG_SD_COMMON.get_def_lot_no     (in_corcd, in_bizcd); -- Default Lot No
        v_default_pallet_no  := PKG_SD_COMMON.get_def_pallet_no  (in_corcd, in_bizcd); -- Default Pallet No
        --v_required_lot_no    := PKG_SD_COMMON.get_req_lot_flag   (in_corcd, in_bizcd); -- Lot No 필수여부
        --v_required_pallet_no := PKG_SD_COMMON.get_req_pallet_flag(in_corcd, in_bizcd); -- Pallet No 필수여부
        -- ----------------------------------------------------------------------------
        -- 기타수불번호 수집.
        -- ----------------------------------------------------------------------------
        PKG_MM_QS_IF.sp_get_etc_transno(in_corcd        => in_corcd
                                       ,in_bizcd        => in_bizcd
                                       ,out_etc_transno => v_etc_transno
                                       ,out_return_code => out_return_code
                                       ,out_return_msg  => out_return_msg
                                       );

        IF (out_return_code != 'S') THEN
            RAISE v_run_error;
        END IF;

        -- -------------------------------------------------------------------------
        -- 수불일자 수집
        -- -------------------------------------------------------------------------
        SELECT TO_CHAR(nvl(max(mmh.trans_date),max(mmd.appr_date)), in_date_type)
        INTO   v_trans_date
        FROM   mm4090_d mmd
             , mm4090_h mmh
        WHERE  mmd.other_line_id = in_other_line_id
        AND    mmh.other_header_id = mmd.other_header_id;

        -- -------------------------------------------------------------------------
        -- 수불차수 수집
        -- -------------------------------------------------------------------------
        IF (in_trans_cnt IS NULL) THEN
            v_trans_cnt := PKG_MM_QS_IF.fn_get_trans_cnt(pi_company_code => in_corcd
                                                        ,pi_biz_code     => in_bizcd
                                                        ,pi_trans_date   => v_trans_date
                                                        );
        ELSE
            v_trans_cnt := in_trans_cnt;
        END IF;

        -- ----------------------------------------------------------------------------
        -- 수불이력 생성(mm2040)
        -- ----------------------------------------------------------------------------
        INSERT
        INTO   mm2040
              (corcd                      -- 법인코드
              ,bizcd                      -- 사업장코드
              ,etc_transno                -- 기타수불번호
              ,trans_date                 -- 수불일자
              ,trans_cnt                  -- 수불차수
              ,io_div                     -- 입출고구분
              ,yardno                     -- 창고번호
              ,partno                     -- 생산품번
              ,mat_type                   -- 자재유형
              ,vincd                      -- 차종코드
              ,linecd                     -- 라인코드
              ,vendorcd                   -- 거래처_고객코드
              ,trans_qty                  -- 수불수량
              ,etc_reasoncd               -- 발생사유코드
              ,money_settle_yn            -- 대금정산여부
              ,job_type                   -- 업무유형
              ,lotno                      -- LOT NO
              ,trans_empno                -- 수불담당자
              ,vendcd                     -- 입고업체코드
              ,reqt_vendcd                -- 신청업체
              ,reqt_linecd                -- 신청부서
              ,reqt_man                   -- 신청자이름
              ,remark                     -- 비고
              ,transcd                    -- 수불유형코드
              ,rcv_yn                     -- 입고처리여부
              ,pid                        -- HEPS연동KEY
              ,inv_inspectno              -- 실사재고번호
              ,update_date                -- 최종수정일
              ,update_id                  -- 최종수정자
              ,proccd                     -- 공정코드
              ,ucost                      -- 반품단가
              ,cost                       -- 반품금액
              ,cost_input_div             -- 단가등록구분
              ,insert_date                -- 최초등록일
              ,insert_id                  -- 최초등록자
              ,qa_yn                      -- QAIF여부
              ,out_no                     -- 출고번호
              ,out_date                   -- 출고일자
              ,workorder                  -- 작업지시번호
              ,loccd                      -- 적재위치코드
              ,out_remark                 -- 출고_비고
              ,out_qty                    -- 출고_수량
              ,reqt_date                  -- 출고_요청일
              ,reqt_vend_name             -- 출고_거래처명
              ,reqt_vend_man              -- 출고_거래처담당자
              ,other_line_id              -- 기타입출고계획라인_ID
              ,pallet_no                  -- 팔레트번호
              ,box_no                     -- 박스번호
        )
        SELECT in_corcd                                                             -- 법인코드
              ,in_bizcd                                                             -- 사업장코드
              ,v_etc_transno                                                        -- 기타수불번호
              ,v_trans_date                                                         -- 수불일자
              ,v_trans_cnt                                                          -- 수불차수
              ,mmh.in_out_type                                                      -- 입출고구분
              ,mmd.yardno                                                           -- 창고번호
              ,mmd.partno                                                           -- 생산품번
              ,mmd.item_type                                                        -- 자재유형
              ,nvl(mmd.vincd, 'A3ZZ')                                               -- 차종코드
              ,mmh.linecd                                                           -- 라인코드
              ,mmh.vendorcd                                                         -- 거래처_고객코드
              ,mmd.appr_qty                                                         -- 수불수량(승인수량)
              ,mmh.etc_reasoncd                                                     -- 발생사유코드
              ,mmd.money_settle_yn                                                  -- 대금정산여부
              ,mmh.job_type                                                         -- 업무유형
              ,NVL(mmd.lot_no, v_default_lot_no)                                    -- LOT NO
              ,mmd.in_out_user_id                                                   -- 수불담당자
              ,mmd.vendcd                                                           -- 입고업체코드
              ,mmh.request_vend                                                     -- 신청업체
              ,mmh.request_dept                                                     -- 신청부서
              ,mmh.request_user_id                                                  -- 신청자이름
              ,mmd.txn_remark                                                       -- 비고
              ,m70.transcd                                                          -- 수불유형코드
              ,'N'                                                                  -- 입고처리여부
              ,NULL                                                                 -- HEPS연동KEY
              ,NULL                                                                 -- 실사재고번호
              ,in_txn_date                                                          -- 최종수정일
              ,in_txn_user_id                                                       -- 최종수정자
              ,mmd.proccd                                                           -- 공정코드
              ,mmd.ucost                                                            -- 반품단가
              ,mmd.cost                                                             -- 반품금액
              ,mmd.cost_input_div                                                   -- 단가등록구분
              ,in_txn_date                                                          -- 최초등록일
              ,in_txn_user_id                                                       -- 최초등록자
              ,mmd.qa_yn                                                            -- QAIF여부
              ,NULL                                                                 -- 출고번호
              ,NULL                                                                 -- 출고일자
              ,NULL                                                                 -- 작업지시번호
              ,NVL(mmd.loccd, v_default_loc_cd)                                     -- 적재위치코드
              ,NULL                                                                 -- 출고_비고
              ,NULL                                                                 -- 출고_수량
              ,NULL                                                                 -- 출고_요청일
              ,NULL                                                                 -- 출고_거래처명
              ,NULL                                                                 -- 출고_거래처담당자
              ,mmd.other_line_id                                                    -- 기타입출고계획라인_ID
              ,NVL(mmd.pallet_no, v_default_pallet_no)                              -- 팔레트번호
              ,mmd.box_no                                                           -- 박스번호
        FROM   mm4090_h mmh
              ,mm4090_d mmd
              ,cd3070   m70
        WHERE  mmd.other_line_id   = in_other_line_id
        AND    mmd.other_header_id = mmh.other_header_id
        AND    mmh.corcd           = m70.corcd
        AND    mmh.etc_reasoncd    = m70.etc_reasoncd;

        -- ========================================================================
        -- (20151228)자재현재고관리 추가 Start --20180510 사용안함.
        -- ========================================================================
        /*SELECT mmh.in_out_type -- 입출고구분
        INTO   v_in_out_type
        FROM   mm4090_h mmh    -- 기타입출고계획헤더
              ,mm4090_d mmd    -- 기타입출고계획라인
        WHERE  mmd.other_line_id   = in_other_line_id
        AND    mmd.other_header_id = mmh.other_header_id
        AND    ROWNUM = 1;

        pkg_mm_stock.txn_mm4060(out_return_code => out_return_code
                               ,out_return_msg  => out_return_msg
                               ,in_txn_user     => in_txn_user_id
                               ,in_txn_date     => in_txn_date
                               ,in_date_format  => in_date_type
                               ,in_corcd        => in_corcd
                               ,in_bizcd        => in_bizcd
                               ,in_io_type      => v_in_out_type
                               ,in_io_table     => 'MM2040'
                               ,in_key01_col    => v_etc_transno
                               );

        IF (out_return_code != 'S') THEN
            RAISE v_run_error;
        END IF;*/
        -- ========================================================================
        -- (20151228)자재현재고관리 추가 End
        -- ========================================================================

        -- ----------------------------------------------------------------------------
        -- Return 처리
        -- ----------------------------------------------------------------------------
        out_trans_cnt     := v_trans_cnt;
        out_return_code   := 'S';
        out_return_msg    := NULL;
    EXCEPTION
        -- ----------------------------------------------------------------------------
        -- 예외 처리
        -- ----------------------------------------------------------------------------
        WHEN v_run_error THEN
            out_trans_cnt     := NULL;
            out_return_code   := out_return_code;
            out_return_msg    := out_return_msg ;
        -- ----------------------------------------------------------------------------
        -- 예외 처리
        -- ----------------------------------------------------------------------------
        WHEN OTHERS THEN
            out_trans_cnt     := NULL;
            out_return_code   := 'E';
            out_return_msg    := 'SQLCODE : ' || SQLCODE || ' | '
                              || 'SQLERRM : ' || SUBSTR(SQLERRM, 1, 255);
    END save_mm4020;

    -- ----------------------------------------------------------------------------
    -- 특별재고지시자
    -- ----------------------------------------------------------------------------
    PROCEDURE GET_ORDERNO(in_corcd                  IN  VARCHAR2    -- 법인코드
                         ,in_bizcd                  IN  VARCHAR2    -- 사업장코드
                         ,in_inadeq_line_id         IN  NUMBER      -- 기타입출고계획라인_ID
                         ,in_partno                 IN  VARCHAR2    -- 수불차수
                         -------------------------------------------------
                         ,out_so_bkz                OUT VARCHAR2    -- 특별재고지시자
                         ,out_ordno                 OUT VARCHAR2    -- 오더번호
                         ,out_seqno                 OUT VARCHAR2    -- 오더순번
                         )
     AS
       v_so_bkz VARCHAR2(100);
     BEGIN
       SELECT MAX(CASE WHEN E.ORDNO_PM1110 IS NOT NULL THEN 'E' ELSE '' END) AS SO_BKZ
            , MAX(E.ORDNO_PM1110) AS ORDNO
            , MAX(E.SEQNO_PM1110) AS SEQNO
         INTO out_so_bkz
            , out_ordno
            , out_seqno
         FROM QS5060 B
            , QS5100 C
            , QS4160 D
            , PM1700 E
        WHERE E.CORCD = IN_CORCD
          AND E.BIZCD = IN_BIZCD
          AND B.INADEQ_LINE_ID = IN_INADEQ_LINE_ID
          AND B.QC_REQ_LINE_ID = C.QC_REQ_LINE_ID
          AND C.WIP_DEFECT_ID = D.WIP_DEFECT_ID
          AND D.CORCD = E.CORCD
          AND D.BIZCD = E.BIZCD
          AND D.WORKORDER = E.WORKORDER
          AND E.PARTNO = IN_PARTNO
          ;

     IF (out_so_bkz IS NULL OR LENGTH(out_so_bkz) = 0) THEN
       SELECT MAX(CASE WHEN E.ORDNO_PM1110 IS NOT NULL THEN 'E' ELSE '' END) AS SO_BKZ
            , MAX(E.ORDNO_PM1110) AS ORDNO
            , MAX(E.SEQNO_PM1110) AS SEQNO
         INTO out_so_bkz
            , out_ordno
            , out_seqno
         FROM QS5060 B
            , QS5090 D
            , PM1700 E
        WHERE E.CORCD = IN_CORCD
          AND E.BIZCD = IN_BIZCD
          AND B.INADEQ_LINE_ID = IN_INADEQ_LINE_ID
          AND D.QC_FINAL_ID   = B.QC_FINAL_ID
          AND D.WORKORDER = E.WORKORDER
          AND E.PARTNO = IN_PARTNO
          ;
     END IF;

     EXCEPTION
       WHEN OTHERS THEN
            out_so_bkz := '';
            out_ordno  := '';
            out_seqno  := '';

     END GET_ORDERNO;

    -- ----------------------------------------------------------------------------
    -- 창고
    -- ----------------------------------------------------------------------------
    FUNCTION GET_YARDNO(in_corcd                  IN  VARCHAR2    -- 법인코드
                       ,in_bizcd                  IN  VARCHAR2    -- 사업장코드
                       ,in_linecd                 IN  VARCHAR2    -- 라인코드
                       )RETURN VARCHAR2
     AS
        V_YARDNO VARCHAR2(10);
     BEGIN
       SELECT MAX(F.ALORT)
         INTO V_YARDNO
         FROM IF12.ZPPT0070 F
        WHERE F.BUKRS = IN_CORCD
          AND F.WERKS = IN_BIZCD
          AND F.ARBPL = IN_LINECD
          ;

          RETURN V_YARDNO;

     EXCEPTION
       WHEN OTHERS THEN
         RETURN NULL;
     END GET_YARDNO;


    -- ----------------------------------------------------------------------------
    -- 라벨 공정정보 조회 (모베이스베트남/인도 전용)
    -- ----------------------------------------------------------------------------
		FUNCTION GET_PROG_CD(IN_OPT  							IN  VARCHAR2    -- 옵션
											  ,IN_CORCD              IN  VARCHAR2    -- 법인코드
		                    ,IN_BIZCD              IN  VARCHAR2    -- 사업장코드
		                    ,IN_SERIALNO           IN  VARCHAR2    -- 라인코드
		                    ,IN_TRAN_TMK           IN  VARCHAR2  DEFAULT NULL  -- 트랜잭션타임키 (YYYYMMDDHH24MISS)
		                    )RETURN VARCHAR2
		AS
		  V_CNT    NUMBER;
			V_RETURN VARCHAR2(4) := NULL;
		BEGIN

			IF IN_OPT = '1' THEN -- 현재의 라인그룹 정보 조회

				SELECT MAX(ACT_PROG_CD)
				INTO V_RETURN
				FROM SYMES.PD3010 PD
				WHERE PD.CORCD = IN_CORCD
				  AND PD.BIZCD = IN_BIZCD
				  AND PD.SERIALNO = IN_SERIALNO
				;

			ELSIF IN_OPT = '2' THEN  -- 이전공정으로 BACK 된 경우 처음 BACK된 공정이 어디인지 조회

				SELECT MAX(ACT_PROG_CD)
				INTO V_RETURN
				FROM SYMES.PD3011 PH
				WHERE PH.CORCD = IN_CORCD
				  AND PH.BIZCD = IN_BIZCD
				  AND PH.SERIALNO = IN_SERIALNO
				  AND PH.TRAN_TMK <= IN_TRAN_TMK
				  AND PH.ACT_PROG_CD IS NOT NULL
				;

			ELSIF IN_OPT = '3' THEN  -- 이전공정으로 BACK 된 경우 최종 목적 공정이 어디인지 조회

				SELECT MIN(ACT_PROG_CD)
				INTO V_RETURN
				FROM SYMES.PD3011 PH
				WHERE PH.CORCD = IN_CORCD
				  AND PH.BIZCD = IN_BIZCD
				  AND PH.SERIALNO = IN_SERIALNO
				  AND PH.TRAN_TMK <= IN_TRAN_TMK
				  AND PH.ACT_PROG_CD IS NOT NULL
				;

			END IF;

			RETURN V_RETURN;

		EXCEPTION
			WHEN OTHERS THEN
					RETURN NULL;
		END GET_PROG_CD;

END PKG_QS07300;