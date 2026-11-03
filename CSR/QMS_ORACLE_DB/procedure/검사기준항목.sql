PROCEDURE INQUERY_ITEM_LIST   -- 불량유형
(
      IN_CORCD                  IN  VARCHAR2    --법인코드
    , IN_BIZCD                  IN  VARCHAR2
    , IN_QC_ITEM_CD             IN  VARCHAR2    --검사항목코드
    , IN_QC_ITEM_NAME           IN  VARCHAR2    --검사항목명
    , IN_QC_ITEM_ORDER          IN  VARCHAR2    --출력순서
    , IN_QC_PROC_TYPE           IN  VARCHAR2    --관리구분
    , IN_QC_ITEM_TYPE           IN  VARCHAR2    --항목구분
    , IN_GAGE_ID                IN  VARCHAR2    --측정게이지ID
    , IN_QC_BASE_DIV             IN  VARCHAR2    --점사구분
    , IN_LANG_SET               IN  VARCHAR2    --언어코드
    , IN_DATE_TYPE              IN  VARCHAR2
    , OUT_CURSOR                OUT REF_CURSOR
) AS
BEGIN
            -- 공정완성검사, 내작
    OPEN OUT_CURSOR FOR
        SELECT
                    'false' AS CHK --2015.11.05 추가 SJY
            , a.QC_ITEM_ID --검사항목코드
            , a.QC_ITEM_CD --검사항목코드
            , a.QC_ITEM_NAME --검사항목명
            , a.QC_ITEM_ORDER --출력순서
            , a.QC_PROC_TYPE --관리구분
            , a.QC_ITEM_TYPE --항목구분
            , TO_CHAR(a.GAGE_ID) AS GAGE_ID --측정게이지ID
            , b.gage_cd
            , b.gage_name
            , a.QC_BASE_DIV
            --, a.cavity
            , '' AS CRUD
        FROM    QS1030 A, QS1050 B
        WHERE   1=1
        AND     A.CORCD     = IN_CORCD
        AND     A.BIZCD     = IN_BIZCD

        AND     A.gage_id     = b.gage_id(+)

        AND     A.USE_FLAG  = 'Y'
        --AND     NVL(A.QC_BASE_DIV,'A') =  IN_QC_BASE_DIV  --데이터 없음 임시 주석 2015.11.05 SJY
        AND     (A.QC_ITEM_CD    LIKE IN_QC_ITEM_CD || '%'    OR LENGTH(IN_QC_ITEM_CD) IS NULL)
        AND     (A.QC_ITEM_NAME  LIKE  IN_QC_ITEM_NAME || '%'  OR LENGTH(IN_QC_ITEM_NAME) IS NULL)
        AND     (A.QC_PROC_TYPE   =  IN_QC_PROC_TYPE  OR LENGTH(IN_QC_PROC_TYPE ) IS NULL)
        AND     (A.QC_ITEM_TYPE   =  IN_QC_ITEM_TYPE  OR LENGTH(IN_QC_ITEM_TYPE ) IS NULL)
        ORDER BY A.QC_ITEM_ORDER ASC
        ;

END INQUERY_ITEM_LIST;