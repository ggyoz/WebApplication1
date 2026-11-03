SELECT 
    wdf.wip_defect_id    as wip_defect_id     -- 자재공정불량 ID
    ,wdf.corcd            as corcd             -- 법인코드
    ,wdf.bizcd            as bizcd             -- 사업장코드
    ,TO_CHAR(wdf.defect_date, in_date_type) as defect_date       -- 불량발생일자
    ,wdf.defect_no        as defect_no     -- 불량발생번호
    ,wdf.settlement_type  as settle_type       -- 상태 : 판정여부
    ,wdf.defect_partno    as defect_partno     -- 불량품번
    ,PKG_QS_COMMON.FN_GET_PART_NAME(wdf.corcd,wdf.defect_partno,in_lang_set) as defect_partname   -- 불량품명
    ,REPLACE(itm.vincd,'A3','')    as vincd          -- 불량발생차종
    ,FN_GET_OBJECTNM(itm.vincd, in_lang_set) as vinnm     -- 불량발생차종명
    ,I.B_CLASS_NM as itemnm
    ,wdf.proccd           as proccd          -- 공정코드
    ,wip.procnm           as procnm          -- 공정명
    ,wdf.linecd           as linecd         -- 라인코드
    ,lne.linenm           as linenm         -- 라인명
    ,wdf.defect_qty       as defect_qty    -- 불량수량
    ,wdf.vendcd           as vendcd       -- 업체코드
    ,vnd.vendnm           as vendnm       -- 업체명
    ,wdf.partno           as partno            -- 생산품번
    ,PKG_QS_COMMON.FN_GET_PART_NAME(wdf.corcd,wdf.partno,in_lang_set)
                        as partname         -- 생산품명
    ,wdf.workorder        as workorder      -- 작업지시번호
    ,wdf.inspect_type     as inspect_type      -- 검사구분
    ,wdf.imputation_type  as imputation_type   -- 귀책구분
    ,req.request_status   as settle_type
    ,REPLACE(defect_dept,'6Y','')		as RCV_DEPT
    ,FN_GET_LINENM(wdf.corcd, wdf.defect_dept, in_lang_set) AS defect_deptnm
    ,dfi.defect_cd           as defect_code       -- 불량코드
    ,dfi.defect_name         as defect_name       -- 불량명
    ,PKG_QS_COMMON.FN_GET_PART_NAME(wdf.corcd,wdf.defect_partno, in_lang_set)
                        as defect_partname   		-- 불량품명
    ,stl.DEFECT_REASON
    ,stl.vendcd           as imput_vendcd      -- 귀책업체코드
    ,(SELECT vendnm FROM CD007SL WHERE stl.vendcd = vendcd  AND lang_set = in_lang_set) as imput_vendnm       -- 귀책업체명
    -- 생산불량 POP-UP 기준 비고로 변경
    
    ,wdf.remark              as remark              -- 비고
    ,FN_GET_QS_TEST_USER_NAME(wdf.inspect_empno) as inspect_empnm
    ,lin.BAN_EMPNO AS ban_empno
    ,stl.action_description AS action_description
    ,(SELECT MIN(B.USERNAME) FROM XD1120 B WHERE lin.BAN_EMPNO = B.EMPNO) AS ban_empnm
        ,dfi.RESERVE01 AS INSPECT_DIV
    ,(CASE WHEN dfc.defect_class_level = '1' THEN
            dfc.defect_class_name
            WHEN dfc.defect_class_level = '2' THEN
            (select q.defect_class_name from QS1060 q where q.defect_class_id = dfc.parent_class_id)
            WHEN dfc.defect_class_level = '3' THEN
            (select qq.defect_class_name from QS1060 qq where qq.defect_class_id =
                (select q.parent_class_id from QS1060 q where q.defect_class_id = dfc.parent_class_id)
            )
    END )     as level1 --대분류명

    ,(CASE WHEN dfc.defect_class_level = '1' THEN
            (select q.defect_class_name from QS1060 q where q.defect_class_id = dfc.parent_class_id)
            WHEN dfc.defect_class_level = '2' THEN
            dfc.defect_class_name
            WHEN dfc.defect_class_level = '3' THEN
            null
    END )   as level2   --중분류명

    ,(CASE WHEN dfc.defect_class_level = '1' THEN
            NULL
            WHEN dfc.defect_class_level = '2' THEN
            NULL
            WHEN dfc.defect_class_level = '3' THEN
            dfc.defect_class_name
    END )   as level3   --소분류명
    FROM   QS4160    wdf        -- 자재공정불량
            ,CD0010    itm        -- 생산품번
            ,CD0010    itm1       -- 생산품번
            ,CD0080    lin
            ,CD0080L   lne        -- 라인
            ,PM0107L   wip        -- 공정
            ,CD007SL   vnd        -- 거래처
            ,CD6000    I           --품목
            ,QS5100   req          -- req
            ,QS4170    wdi         -- 자재공정불량항목
            ,QS1070    dfi         -- 불량코드
            ,QS5100    qrl        -- 판정의뢰 line
            ,QS5070    sth           -- 품질판정헤더
            ,QS5060    stl           -- 품질판정라인
            ,QS1060    dfc        -- 불량유형
    WHERE  wdf.corcd            = in_corp_code
    AND    wdf.bizcd            = in_biz_code

    AND   (REPLACE(wdf.defect_dept,'6Y','')      = in_defect_dept       or LENGTH(in_defect_dept) IS NULL) --            
    AND   (wdf.proccd           = in_wip_code          or LENGTH(in_wip_code) IS NULL) --
    AND   (wdf.linecd           = in_line_code         or LENGTH(in_line_code) IS NULL) --
    
    AND   (wdf.partno           = in_part_no           or LENGTH(in_part_no) IS NULL) -- 품번
    AND   (wdf.defect_partno    = in_defect_partno     or LENGTH(in_defect_partno) IS NULL) -- 불량품번            

    AND   (wdf.defect_date     >= TO_DATE(in_defect_date_from, in_date_type) or LENGTH(in_defect_date_from) IS NULL) --
    AND   (wdf.defect_date     <= TO_DATE(in_defect_date_to, in_date_type)+(1-1/84600)   or LENGTH(in_defect_date_to) IS NULL)

    AND    wdf.corcd            = itm.corcd(+)
    AND    wdf.defect_partno    = itm.partno(+)
    AND    wdf.corcd            = lin.corcd
    AND    wdf.linecd           = lin.linecd
    AND    wdf.corcd            = lne.corcd
    AND    wdf.linecd           = lne.linecd
    AND    lne.lang_set         = in_lang_set
    AND    wdf.corcd            = wip.corcd
    AND    wdf.proccd           = wip.proccd            
    AND    wip.lang_set         = in_lang_set
    AND    wdf.vendcd           = vnd.vendcd (+)
    AND    vnd.lang_set(+)      = in_lang_set
    AND    wdf.corcd            = itm1.corcd
    AND    wdf.partno           = itm1.partno
    AND    itm1.ITEMCD          = I.ITEMCD(+)
    AND    wdf.wip_defect_id    = req.wip_defect_id(+)
    AND    wdf.wip_defect_id    = wdi.wip_defect_id(+)
    and    wdf.use_flag 	 = 'Y'
    and    wdi.use_flag (+)= 'Y'
    and    (wdi.inadeq_flag (+) IS NULL OR wdi.inadeq_flag(+) != 'Y')
    AND    wdi.defect_id        = dfi.defect_id(+)
    AND    wdf.wip_defect_id    = qrl.wip_defect_id
    AND    qrl.qc_req_line_id   = stl.qc_req_line_id(+)
    AND    stl.inadeq_id        = sth.inadeq_id(+)
    AND    dfi.defect_class_id  = dfc.defect_class_id(+)
    AND    (itm1.vincd          = in_vincd   OR LENGTH(in_vincd) IS NULL)--차종
    AND    (I.B_CLASS           = in_itemcd  OR LENGTH(in_itemcd) IS NULL)   ----품목코드
    AND    (lin.ban_empno       = in_ban_empno  OR LENGTH(in_ban_empno) IS NULL)   ----반장
    ORDER BY defect_date DESC ,defect_no DESC ;