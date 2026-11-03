   PROCEDURE GET_PM01050P7_G1 (A_CORCD               IN VARCHAR2
                             , A_BIZCD               IN VARCHAR2
                             , A_LANG                IN VARCHAR2
                             , A_RESERVE01           IN VARCHAR2
                             , A_LINECD              IN VARCHAR2
                             , N_RETURN             OUT NUMBER
                             , V_RETURN             OUT VARCHAR2
                             , C_RETURN             OUT SYS_REFCURSOR ) IS

    /********************************************************************************************
      이름 : GET_DEF_L
      기능 : 불량코드 중 대분류 내역을 가져온다
      인수 :
      1)   A_PARTNO          : 품번
      2)   A_INSP_DIV        : 검사 구분
      2)   N_RETURN          : ERROR CODE
      3)   V_RETURN          : ERROR MESSAGE
      4)   C_RETURN          : 불량 코드 내역

      이력 :
      1) 2017.06.07          김한겸        최초 생성
    *********************************************************************************************/
    V_ETC01      VARCHAR2(100);

    BEGIN


--    SELECT T1.DEFECT_CD AS DEFCD, T1.DEFECT_NAME AS DEFNM
--      FROM IQS1070 T1
--     WHERE T1.RESERVE01 = A_RESERVE01
--       AND T1.DEFECT_CLASS_LEVEL ='1'
-- GROUP BY T1.DEFECT_CD, T1.DEFECT_NAME
-- ORDER BY T1.DEFECT_CD;

--    SELECT DISTINCT  DECODE(T1.DEFECT_CLASS_LEVEL, 1, T1.DEFECT_CD , NULL ) AS DEFCD, T1.TYPECD_A_NM AS  DEFNM, T1.TYPECD_A AS TAG
--    FROM IQS1070 T1
--       , SYSADM.CD0080 T2
--    WHERE T1.RESERVE01  = A_RESERVE01
--      AND T2.LINECD     = A_LINECD
--      AND T1.RESERVE02  IN (T2.V_ETC01, 'LL012') --LL012 공통코드
--      ;

--
--    SELECT DISTINCT  DECODE(T1.DEFECT_CLASS_LEVEL, 1, T1.DEFECT_CD , NULL ) AS DEFCD, T3.OBJECT_NM AS  DEFNM, T1.TYPECD_A AS TAG
--    FROM IQS1070 T1
--       , SYSADM.CD0080 T2
--       , IXD0410 T3
--    WHERE T1.RESERVE01  = A_RESERVE01
--      AND T2.LINECD     = A_LINECD
--      AND T1.RESERVE02  IN (T2.V_ETC01, 'LL012') --LL012 공통코드
--      AND T3.OBJECT_ID = T1.RESERVE03
--      ORDER BY DEFCD DESC
--      ;

--    SELECT DISTINCT  DECODE(T11.DEFECT_CLASS_LEVEL, 1, T1.DEFECT_CD , NULL ) AS DEFCD, T3.OBJECT_NM AS  DEFNM, T1.RESERVE03 AS TAG
--    FROM SYSADM.QS1070 T1 INNER JOIN SYSADM.QS1060 T11 ON (T11.DEFECT_CLASS_ID = T1.DEFECT_CLASS_ID)
--       , SYSADM.CD0080 T2
--       , SYSADM.XD0411 T3
--    WHERE T1.RESERVE01  = A_RESERVE01
--      AND T2.LINECD     = A_LINECD
--      AND T1.RESERVE02  IN (T2.V_ETC01, 'LL012') --LL012 공통코드
--      AND T3.OBJECT_ID  = T1.RESERVE03
--      AND T3.LANG_SET   = A_LANG
--      AND T1.CORCD      = A_CORCD
--      ORDER BY DEFCD DESC
--      ;

   N_STEP := 10;
  SELECT T.V_ETC01
      INTO V_ETC01
     FROM SYSADM.CD0080 T
    WHERE T.CORCD = A_CORCD
       AND T.BIZCD = A_BIZCD
       AND T.LINECD = A_LINECD;

    N_STEP := 20;
    OPEN C_RETURN FOR
    SELECT DISTINCT  DECODE(T11.DEFECT_CLASS_LEVEL, 1, T1.DEFECT_CD , NULL ) AS DEFCD
            , T3.OBJECT_NM AS  DEFNM
            , T1.RESERVE03 AS TAG
    FROM SYSADM.QS1070 T1 INNER JOIN SYSADM.QS1060 T11 ON (T11.DEFECT_CLASS_ID = T1.DEFECT_CLASS_ID)
           , SYSADM.XD0411 T3
    WHERE  T1.CORCD = A_CORCD
      AND T1.RESERVE01  = A_RESERVE01
      AND T1.RESERVE02  IN (V_ETC01, 'LL012') --LL012 공통코드
      AND T1.USE_FLAG ='Y'
      AND T3.OBJECT_ID = T1.RESERVE03
      AND T3.LANG_SET = A_LANG
      ORDER BY DEFCD DESC
      ;

      V_RETURN := 'SUCCESS';
      N_RETURN := 0;

    EXCEPTION

      WHEN OTHERS THEN
        V_RETURN := SQLERRM;
        N_RETURN := N_STEP;

  END GET_PM01050P7_G1;
