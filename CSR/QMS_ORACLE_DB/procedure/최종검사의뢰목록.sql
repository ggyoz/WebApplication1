PROCEDURE INQUERY_INPUT_TOTAL
    (
          IN_CORCD                  IN  VARCHAR2    --법인코드
        , IN_BIZCD                  IN  VARCHAR2    --사업장코드
        , IN_LINECD                 IN  VARCHAR2    --
        , IN_CAR_MODEL_CD           IN  VARCHAR2    --차종코드
        , IN_ITEMCD                 IN  VARCHAR2    --품목코드
        , IN_PARTNO                 IN  VARCHAR2    --생산품번
        , IN_START_PROD_DATE        IN  VARCHAR2    --생산일자시작일
        , IN_END_PROD_DATE          IN  VARCHAR2    --생산일자종료일
        , IN_WORKORDER_FR           IN  VARCHAR2    --작업지시번호
        , IN_WORKORDER_TO           IN  VARCHAR2    --작업지시번호
        , IN_DEFECT_REG_TYPE        IN  VARCHAR2    --불량등록구분
        , IN_QC_USER_ID             IN  VARCHAR2
        , IN_LANG_SET               IN  VARCHAR2    --언어코드
        , IN_DATE_TYPE              IN  VARCHAR2
        , IN_WO_STATUS              IN  VARCHAR2    -- 작업지시상태 : 221128 HSK 추가
        , OUT_CURSOR                OUT REF_CURSOR
    ) AS
    BEGIN
        OPEN OUT_CURSOR FOR
            WITH W1 AS
            (
            SELECT DISTINCT A.CORCD
                 , A.BIZCD
                 , A.WORKORDER
            FROM   PM1700 A
            WHERE  A.CORCD = IN_CORCD
            AND    A.BIZCD = IN_BIZCD
            AND   (SUBSTR(A.PRD_STDT,1,8)   >= TO_CHAR(TO_DATE(IN_START_PROD_DATE, IN_DATE_TYPE),'YYYYMMDD') OR LENGTH(IN_START_PROD_DATE) IS NULL)
            -- AND   (SUBSTR(NVL(A.PRD_EDDT,'99981231'),1,8)   <=  TO_CHAR(TO_DATE(IN_END_PROD_DATE, IN_DATE_TYPE),'YYYYMMDD') OR LENGTH(IN_END_PROD_DATE) IS NULL)
            AND   (NVL(SUBSTR(A.PRD_EDDT,1,8),'0')   <=  TO_CHAR(TO_DATE(IN_END_PROD_DATE, IN_DATE_TYPE),'YYYYMMDD') OR LENGTH(IN_END_PROD_DATE) IS NULL)
            )
            , MES_SERIAL AS
            (
              SELECT DISTINCT C.CORCD, C.BIZCD, C.SERIALNO
              FROM   SYMES.PD3011 C
              WHERE  (C.CORCD, C.BIZCD, C.WRKORDNO) IN (SELECT D.CORCD, D.BIZCD, D.WORKORDER
                                                        FROM   W1 D
                                                       )
            )
            , C1 AS
            ( SELECT B.CORCD
                   , B.BIZCD
                   , B.WRKORDNO
                   , SUM(C.CHK_QTY) AS CHK_QTY   -- 검사대기
                   , SUM(C.OK_QTY) AS OK_QTY   -- 검사대기
                   , SUM(C.NG_QTY) AS NG_QTY   -- 검사대기
                   , SUM(C.ETC6) AS REWORK_QTY
              FROM   SYMES.PD1010 A
                   , SYMES.PD3010 B
                   , SYMES.PD3025 C
              WHERE  A.CORCD = B.CORCD
              AND    A.BIZCD = B.BIZCD
              AND    A.SERIALNO = B.SERIALNO
              AND    B.CORCD = C.CORCD(+)
              AND    B.BIZCD = C.BIZCD(+)
              AND    B.SERIALNO = C.SERIALNO(+)
              AND    (B.CORCD,B.BIZCD,B.SERIALNO) IN (SELECT C.CORCD,C.BIZCD,C.SERIALNO FROM MES_SERIAL C)
              GROUP BY B.CORCD
                     , B.BIZCD
                     , B.WRKORDNO
            )
            SELECT
                 A.CORCD
                ,A.BIZCD
                ,A.WORKORDER       --작업지시번호
                ,A.WO_TYPE         --오더유형
                -- ,A.WO_STATUS       --WO 상태 : 221129 HSK 주석처리
                ,DECODE(A.WO_STATUS,'611','계획생성' --WO 상태 : 221129 HSK WO 상태 DECODE 변형
                ,'612','MES/IF'
                ,'613','일시정지'
                ,'614','작업중'
                ,'615','정상완료'
                ,'616','ERM취소') AS WO_STATUS
                ,A.WO_LINECD       --라인코드
                ,FN_GET_LINENM(A.CORCD ,A.WO_LINECD,IN_LANG_SET) AS WO_LINENM
                ,A.PROCCD          --공정코드
                ,A.PARENT_PARTNO   --PARENT 제품
                ,A.PARTNO          --대동제품코드
                 ,FN_GET_PARTNM(A.CORCD,a.PARTNO,IN_LANG_SET) AS PARTNM
                ,A.OUTSIDE_FLAG    --내작/외주구분
                ,A.PLAN_QTY        --생산계획수량
                ,A.WO_QTY          --지시수량
                ,A.INPUT_QTY       --작업수량
                ,A.SCRAP_QTY       --스크랩수량
                ,A.COMPLETED_QTY   --생산완료수량
                ,A.SAL_QTY         --영업입고수량
                ,B.LINECD          --라인코드
                ,B.VINCD           --모델코드(차종)
                ,FN_GET_OBJECTNM (B.VINCD,IN_LANG_SET) AS VINNM  --차종
                ,I.B_CLASS    AS ITEMCD                          --품목코드
                ,I.B_CLASS_NM AS ITEMNM
                ,B.COST_CENT       --코스트 센터
                ,NVL(C.PROCCD,'ZZ') AS PROCCD         --공정번호
                ,C.PROCNM          --공정명
                ,C.OUTSIDE_YN      --외주공정
                ,C.OPT_TYPE        --공정유형
                ,D.VENDCD          --업체코드
                ,FN_MM_VENDNM(D.VENDCD) AS IMPUT_VENDNM
                ,D.QC_FINAL_ID     --최종검사_ID
                ,D.QC_FINAL_CD     --불량번호
                ,D.DEFECT_DATE     --불량발생일
                ,D.INSPECTOR_ID    --검사자_ID
                ,FN_GET_QS_TEST_USER_NAME(D.INSPECTOR_ID)  AS INSPECTOR_NAME
                ,FN_GET_QS_TEST_USER_EMPNO(D.INSPECTOR_ID) as TEST_USER_EMPNO
                ,D.IN_OUT_DIV      --내외작구분
                ,D.DEFECT_REG_TYPE --불량등록구분
              --,NVL(D.IMPUTE_TYPE,'L') AS  IMPUTE_TYPE  --귀책구분
                ,D.IMPUTE_TYPE     --귀책구분
                ,D.CAR_MODEL       --차종
                ,D.ITEM_NO         --품목
                ,D.ASSY_ITEM_NO    --조립품번
                ,FN_GET_PARTNM(A.CORCD,D.ASSY_ITEM_NO,IN_LANG_SET) AS ASSY_ITEM_NM
                --,D.DEFECT_QTY      --불량수량
                ,NVL(NVL(D.DEFECT_QTY,L.NG_QTY),0) AS DEFECT_QTY -- 불량수량 MES 불량수량
                ,D.CHILD_ITEM_NO   --자품번
                ,FN_GET_PARTNM(A.CORCD,d.CHILD_ITEM_NO,IN_LANG_SET) AS CHILD_ITEM_NM
                ,D.USAGE           --USAGE
                ,D.DEFECT_DESC     --불량상세내역
                ,D.REMARK          --비고
                --,NVL2(NVL(D.INSPECT_QTY,0),A.COMPLETED_QTY,D.INSPECT_QTY) AS INSPECT_QTY -- 검사수량
                ,NVL(NVL(NVL(D.INSPECT_QTY,D.OK_QTY + D.DEFECT_QTY),L.CHK_QTY),0) AS INSPECT_QTY -- 검사수량 MES 검사수량
              --,nvl(D.INSPECT_QTY, PKG_QS_COMMON.FN_GET_SAMPLE_QTY(IN_CORCD,IN_BIZCD,A.PARTNO,A.COMPLETED_QTY)) AS INSPECT_QTY-- 검사수량
                --,D.OK_QTY          --합격수량
                ,NVL(NVL(D.OK_QTY,L.OK_QTY),0) AS OK_QTY -- 합격수량 MES 합격수량
                ,K.QC_USER_ID
                ,DECODE(SYSADM.FN_GET_PART_INSPECT_OQC(A.CORCD,A.BIZCD,A.PARTNO,'',A.SCH_PLNDT),'X','X : 미승인','A','A : 전수', 'S','S : 샘플링') AS QC_DIV
                --조승준 QC팀요청 추가
                ,(SELECT T.OBJECT_NM FROM XD0411 T WHERE T.OBJECT_ID = a.WO_STATUS AND T.LANG_SET= IN_LANG_SET) AS WO_STATENM  -- 작업상태명 추가
                ,a.SCH_PLNDT --작업지시일자
                ,L.REWORK_QTY
            FROM PM1700 A, CD0080 B, PM0107 C, QS5090 D, CD0010 G, CD6000 I, QS1120 J, QS2040 K, C1 L
            WHERE 1=1
            AND   A.WO_LINECD     = B.LINECD
            AND   A.CORCD         = B.CORCD
            AND   A.CORCD         = C.CORCD(+)
            AND   A.PROCCD        = C.PROCCD(+)
            AND   A.WORKORDER     = D.WORKORDER(+)
            AND   A.CORCD         = G.CORCD
            AND   A.PARTNO        = G.PARTNO
            AND   A.CORCD         = J.CORCD(+)
            AND   A.PARTNO        = J.PARTNO(+)
            AND   D.USE_FLAG(+)   ='Y'
            AND   G.ITEMCD        = I.ITEMCD(+)
            AND   J.QC_DIV(+)        = 'B'
            --AND   J.QC_HEAD_ITEM_ID = K.QC_HEAD_ITEM_ID(+)
            --AND   NVL(J.QC_PARENT_ITEM_ID, J.QC_HEAD_ITEM_ID) = K.QC_HEAD_ITEM_ID
            AND   NVL(J.QC_PARENT_ITEM_ID, J.QC_HEAD_ITEM_ID) = K.QC_HEAD_ITEM_ID(+) -- 20190121 조회 안되는 작업지시로 인해 추
            AND   J.CORCD(+)        = IN_CORCD
            AND   J.BIZCD(+)        = IN_BIZCD
            AND   J.USE_FLAG(+)        = 'Y'    -- add jhkim@20160708 -- 품목 중복조회로 조건추가됨
            AND   (K.QC_USER_ID   = upper(IN_QC_USER_ID) or LENGTH(IN_QC_USER_ID) IS NULL)
            AND   K.USE_FLAG(+)      = 'Y'
            AND   A.CORCD         = IN_CORCD
            AND   A.BIZCD         = IN_BIZCD
            AND   (A.WO_LINECD  = upper(IN_LINECD) or LENGTH(IN_LINECD) IS NULL)
            AND   (G.VINCD      = upper(IN_CAR_MODEL_CD) or LENGTH(IN_CAR_MODEL_CD) IS NULL)
            AND   (I.B_CLASS    = upper(IN_ITEMCD) or LENGTH(IN_ITEMCD) IS NULL)
            AND   (A.PARTNO     = upper(IN_PARTNO) or LENGTH(IN_PARTNO) IS NULL)
            AND   (A.WORKORDER    >= IN_WORKORDER_FR or LENGTH(IN_WORKORDER_FR) IS NULL)
            AND   (A.WORKORDER    <= IN_WORKORDER_TO or LENGTH(IN_WORKORDER_TO) IS NULL)
            AND   (SUBSTR(A.PRD_STDT,1,8)   >= TO_CHAR(TO_DATE(IN_START_PROD_DATE, IN_DATE_TYPE),'YYYYMMDD') OR LENGTH(IN_START_PROD_DATE) IS NULL)
            -- AND   (SUBSTR(NVL(A.PRD_EDDT,'99981231'),1,8)   <=  TO_CHAR(TO_DATE(IN_END_PROD_DATE, IN_DATE_TYPE),'YYYYMMDD') OR LENGTH(IN_END_PROD_DATE) IS NULL)
            AND   (NVL(SUBSTR(A.PRD_EDDT,1,8),'0')   <=  TO_CHAR(TO_DATE(IN_END_PROD_DATE, IN_DATE_TYPE),'YYYYMMDD') OR LENGTH(IN_END_PROD_DATE) IS NULL)
            --상태값 (A 미등록 B 등록...
            AND (LENGTH(IN_DEFECT_REG_TYPE) IS NULL OR
            (IN_DEFECT_REG_TYPE='A' AND d.QC_FINAL_CD IS NULL ) OR
            (IN_DEFECT_REG_TYPE='B' AND d.QC_FINAL_CD IS NOT NULL ) )
            AND    A.COMPLETED_QTY > 0
            AND    A.CORCD = L.CORCD(+)
            AND    A.BIZCD = L.BIZCD(+)
            AND    A.WORKORDER = L.WRKORDNO(+)
            ORDER BY A.WORKORDER   DESC, A.WO_LINECD ASC
            ;

    END INQUERY_INPUT_TOTAL;