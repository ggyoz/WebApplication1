
PROCEDURE MOV_IN_OUT_QMS(IN_CORCD            IN VARCHAR2  -- 법인
                        ,IN_BIZCD            IN VARCHAR2  -- 사업장
                        ,IN_TXN_DATE         IN VARCHAR2  -- TXN 일자
                        ,IN_SAP_MOVE_DIV     IN VARCHAR2  -- 이동유형
                        ,IN_YARDNO           IN VARCHAR2  -- 창고번호
                        ,IN_PARTNO           IN VARCHAR2  -- 품번
                        ,IN_TO_BIZCD         IN VARCHAR2  -- TO 사업장
                        ,IN_TO_YARDNO        IN VARCHAR2  -- TO 창고
                        ,IN_TO_TXN_DATE      IN VARCHAR2  -- TO TXN 일자
                        ,IN_TXN_QTY          IN VARCHAR2  -- 수량
                        ,IN_UNIT             IN VARCHAR2  -- 단위
                        ,IN_USER_ID          IN VARCHAR2  -- FROM 담당자
                        ,IN_TO_USER_ID       IN VARCHAR2  -- TO 담당자
                        ,IN_ORDER_NO         IN VARCHAR2  -- 오더번호
                        ,IN_ORDER_SEQ        IN VARCHAR2  -- 오더항번
                        ,IN_TO_ORDER_NO      IN VARCHAR2  -- TO 오더번호
                        ,IN_TO_ORDER_SEQ     IN VARCHAR2  -- TO 오더항번
                        -- -----------------------------------------------------
                        ,IN_TIME_ZONECD			 IN VARCHAR2	-- 입고 타임존
                        ,IN_TIME_ZONECD2		 IN VARCHAR2	-- 출고 타임존
                        -- -----------------------------------------------------
                        ,IN_PO_UNIT					 IN VARCHAR2	-- PO단위
                        ,IN_CONV_UNIT				 IN VARCHAR2	-- 구매단위
                        ,IN_CONV_VALUE			 IN VARCHAR2	-- 환산단위
                        -- -----------------------------------------------------
                        ,IN_QMS_FLAG        IN VARCHAR2   -- QMS 판정에 의한 이동여부
                        -- -----------------------------------------------------
                        ,OUT_DOC_NO         OUT VARCHAR2  -- 문서번호
                        ,OUT_RETURN_CODE    OUT VARCHAR2  -- 처리결과코드
                        ,OUT_RETURN_MSG     OUT VARCHAR2  -- 처리결과메시지
                        )
    IS
        v_doc_no             		VARCHAR2(20);
        v_header_text        		VARCHAR2(200);
        v_mes_doc_gi         		VARCHAR2(200);
        v_special_indi       		VARCHAR2(20);
        -- 전기일자 관련
        v_fr_msp_date 			 		VARCHAR2(20);
        v_to_msp_date 			 		VARCHAR2(20);
        -- 환산단위 관련
        v_conv_unit          		VARCHAR2(20);
        v_conv_move_value    		NUMBER(18,3);
        -- return 값 관련
        v_return_code        		VARCHAR2(20);
        v_return_msg         		VARCHAR2(500);
        v_run_exception      		EXCEPTION;

        v_valid_error           EXCEPTION;               -- 검사에러
        v_run_error             EXCEPTION;               -- 예외상황
        v_interface_err_desc    VARCHAR2(500);           -- Interface 에러메세지
        v_qc_itemreq_id         MM4080_H.QC_ITEMREQ_ID%TYPE     ;  -- 품질판정의뢰헤더_ID_품목
        v_qc_itemreq_line_id    MM4080_D.QC_ITEMREQ_LINE_ID%TYPE;  -- 품질판정의뢰라인_ID_품목
        v_item_type             MM4080_D.ITEM_TYPE%TYPE         ;  -- 자재유형
        v_qc_req_no             MM4080_H.QC_REQ_NO%TYPE         ;  -- 품질판정의뢰번호
        v_def_loccd             VARCHAR2(30)  := NULL;   -- Default 적재위치코드
        v_def_lot_no            VARCHAR2(30)  := NULL;   -- Default 로트번호
        v_def_pallet_no         VARCHAR2(30)  := NULL;   -- Default 팔레트번호
        v_loccd                 VARCHAR2(30)  := NULL;   -- 적재위치코드
        v_lot_no                VARCHAR2(30)  := NULL;   -- 로트번호
        v_pallet_no             VARCHAR2(30)  := NULL;   -- 팔레트번호
        v_box_no                VARCHAR2(30)  := NULL;   -- 박스번호

        v_default_end_date   		VARCHAR2(20);

    BEGIN

        -- 전기일자(실적일자) 계산
        BEGIN

          v_fr_msp_date := IN_TXN_DATE;
          v_to_msp_date := IN_TO_TXN_DATE;

        	IF IN_TIME_ZONECD <= 'C007T' THEN
          	v_fr_msp_date := TO_CHAR(TO_DATE(IN_TXN_DATE, 'YYYY-MM-DD') -1, 'yyyy-mm-dd');
          ELSE
          	v_fr_msp_date := IN_TXN_DATE;
          END IF;

          IF IN_TIME_ZONECD2 <= 'C007T' THEN
          	v_to_msp_date := TO_CHAR(TO_DATE(IN_TO_TXN_DATE, 'YYYY-MM-DD') -1, 'yyyy-mm-dd');
          ELSE
          	v_to_msp_date := IN_TO_TXN_DATE;
          END IF;

        EXCEPTION
        	WHEN OTHERS THEN
            v_fr_msp_date := IN_TXN_DATE;
          	v_to_msp_date := IN_TO_TXN_DATE;

          	v_return_code := pkg_mm_common.gc_others_exception;
            v_return_msg  := 'SQLCODE : ' || SQLCODE || chr(13) ||
                             'SQLERRM : ' || SUBSTR(SQLERRM,1,255);
        END;

        -- 단위 환산
        v_conv_unit := IN_UNIT;
        v_conv_move_value := TO_NUMBER(IN_TXN_QTY);

        IF (IN_PO_UNIT = 'AQ10') THEN
          v_conv_unit := FUNC_GET_CONV_UNIT(IN_UNIT			=> IN_CONV_UNIT
                                            ,IN_LANG_SET	=> 'KO');
          v_conv_move_value := TO_NUMBER(NVL(IN_TXN_QTY,0)) * TO_NUMBER(NVL(IN_CONV_VALUE,1));
        END IF;

        -- 특별재고지시자 생성 (판매오더가 있을 경우 E 설정)
        IF (IN_ORDER_NO IS NOT NULL) THEN
            v_special_indi := 'E';
        END IF;

        IF (IN_SAP_MOVE_DIV = '301') THEN

           -- MES DOC NO 생성
           SELECT --IN_BIZCD || SUBSTR(IN_TXN_DATE,1,4) ||seq_mm4093.nextval
           				seq_mm4093.nextval
           INTO   v_doc_no
           FROM   DUAL;

           -- 공장간 이동출고
           v_header_text := 'PLANT간 재고이동';

           -- TO 사업장 확인
           IF (IN_TO_BIZCD IS NULL) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'TO 사업장이 없습니다';
               raise v_run_exception;
           END IF;

           -- 사업장 확인 : From / To 사업장이 틀려야 함
           IF (IN_BIZCD = IN_TO_BIZCD) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'From 사업장과 To 사업장이 동일 합니다';
               raise v_run_exception;
           END IF;

           -- 공장간 이동 TXN 실행
           BEGIN
               INSERT INTO mm4092(
                   corcd            -- 1
                  ,bizcd            -- 2
                  ,mes_doc_gi       -- 3
                  ,partno           -- 4
                  ,mov_div          -- 5
                  ,hd_text          -- 6
                  ,fr_std_date      -- 7
                  ,fr_yardno        -- 8
                  ,fr_user_id       -- 9
                  ,mes_doc_gr       -- 10
                  ,to_std_date      -- 11
                  ,to_bizcd         -- 12
                  ,to_yardno        -- 13
                  ,to_user_id       -- 14
                  ,fr_po_qty        -- 15
                  ,po_qty
                  ,unit             -- 16
                  -- ----------------------------------------------------------
                  ,msp_date
                  ,to_msp_date
                  ,time_zonecd
                  -- ----------------------------------------------------------
                  ,insert_date
                  ,insert_user_id
                  -- ----------------------------------------------------------
                  ,org_unit
                  ,org_to_qty
               )
               VALUES (
                   IN_CORCD             -- 1
                  ,IN_BIZCD             -- 2
                  ,v_doc_no             -- 3
                  ,IN_PARTNO            -- 4
                  ,IN_SAP_MOVE_DIV      -- 5
                  ,v_header_text        -- 6
                  ,REPLACE(IN_TXN_DATE,'-','')          -- 7
                  ,IN_YARDNO            -- 8
                  ,IN_USER_ID           -- 9
                  ,v_doc_no             -- 10
                  ,REPLACE(IN_TO_TXN_DATE,'-','')       -- 11
                  ,IN_TO_BIZCD          -- 12
                  ,IN_TO_YARDNO         -- 13
                  ,IN_TO_USER_ID        -- 14
                  ,v_conv_move_value           -- 15
                  ,v_conv_move_value
                  ,v_conv_unit              -- 16
                  -- ----------------------------------------------------------
                  ,v_fr_msp_date
                  ,v_to_msp_date
                  ,IN_TIME_ZONECD
                  -- ----------------------------------------------------------
                  ,SYSDATE
                  ,IN_USER_ID
                  -- ----------------------------------------------------------
                  ,IN_UNIT        -- 10
                  ,IN_TXN_QTY           -- 11
              	);

           EXCEPTION
               WHEN OTHERS THEN
                   v_return_code := pkg_mm_common.gc_others_exception;
                   v_return_msg  := 'SQLCODE : ' || SQLCODE || chr(13) ||
                                    'SQLERRM : ' || SUBSTR(SQLERRM,1,255);
                   raise v_run_exception;
           END;

       ELSIF (IN_SAP_MOVE_DIV IN ('311','312','321','322','343','344','349','350',
                                  '309','310','411','412','413','414')) THEN

           -- 창고간 재고이동 MES DOC 번호 생성
           SELECT --IN_BIZCD || SUBSTR(IN_TXN_DATE,1,4) ||seq_mm4093.nextval
           			seq_mm4093.nextval
           INTO   v_doc_no
           FROM   DUAL;

           -- -----------------------------------------------------------------
           -- 창고간 이동 처리
           -- -------------
           -- 311 / 312 : 양품 창고간 이동 / 취소
           -- 321 / 322 : 양품 불량 창고간 이동 / 취소
           -- -----------------------------------------------------------------
           -- 불량창고 확인
           -- ----------
           -- 자재불량창고 : 1910
           -- 영업불량창고 : 3920
           -- -----------------------------------------------------------------
           IF (IN_TO_YARDNO IS NULL) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'To 창고정보가 없습니다';
               raise v_run_exception;
           END IF;
           -- -----------------------------------------------------------------
           IF (IN_SAP_MOVE_DIV IN ('321','322','343','344','349','350') AND (IN_YARDNO =  IN_TO_YARDNO)) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'From 창고와 To 창고가 동일합니다';
               raise v_run_exception;
           END IF;
           -- -----------------------------------------------------------------
           IF (IN_SAP_MOVE_DIV IN ('411','412') AND (IN_ORDER_NO IS NULL)) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'From 오더번호가 없습니다';
               raise v_run_exception;
           END IF;
           -- -----------------------------------------------------------------
           IF (IN_SAP_MOVE_DIV IN ('411','412') AND (IN_ORDER_SEQ IS NULL)) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'From 오더항목번호가 없습니다';
               raise v_run_exception;
           END IF;
           -- -----------------------------------------------------------------
           IF (IN_SAP_MOVE_DIV IN ('413','414') AND (IN_TO_ORDER_NO IS NULL)) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'TO 오더번호가 없습니다';
               raise v_run_exception;
           END IF;
           -- -----------------------------------------------------------------
           IF (IN_SAP_MOVE_DIV IN ('413','414') AND (IN_TO_ORDER_SEQ IS NULL)) THEN
               v_return_code := pkg_mm_common.gc_others_exception;
               v_return_msg  := 'TO 오더항목 정보가 없습니다';
               raise v_run_exception;
           END IF;
           -- -----------------------------------------------------------------
           -- 창고간 이동출고
           -- 창고이동이면서 TO 창고가 자재부적합인경우 (1910)
           -- MES 이동처리 LOCK QMS 자재판정의뢰로 I/F 변경_20180711 SEOSW
           -- -----------------------------------------------------------------

					 /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
           --IF (IN_SAP_MOVE_DIV = '311' AND IN_TO_YARDNO = '1910') THEN
           IF (IN_SAP_MOVE_DIV = '311' AND IN_TO_YARDNO IN ('1910', '1920')) THEN
           /* End of Modification (2025/10/07) */

               -- ----------------------------------------------------------------------------
               -- 판정의뢰번호 생성
               -- 일자 + 순번4자리 = YYYYMMDD + 9999
               -- ----------------------------------------------------------------------------
               BEGIN
                   SELECT MAX(SUBSTR(mmh.QC_REQ_NO,1,9) || LPAD(TO_CHAR(TO_NUMBER(SUBSTR(mmh.QC_REQ_NO,10,5)) + 1),5,'0'))--MAX(mmh.qc_req_no)
                   INTO   v_qc_req_no
                   FROM   mm4080_h mmh
                   WHERE  1=1  -- 2019-12-30
                   -- AND    mmh.corcd        = IN_CORCD  -- 2019-12-30
                   -- AND    mmh.bizcd        = IN_BIZCD  -- 2019-12-30
                   AND    mmh.qc_req_no LIKE IN_TXN_DATE || '%';

                   IF(v_qc_req_no IS NULL) THEN
                       v_qc_req_no := IN_TXN_DATE || '0001';
                   ELSE
                       v_qc_req_no := v_qc_req_no;--TO_CHAR(TO_NUMBER(v_qc_req_no) + 1);
                   END IF;

               EXCEPTION WHEN OTHERS THEN
                   v_interface_err_desc := 'Can not make Request No!';
                   RAISE v_valid_error;
               END;

           		 -- ----------------------------------------------------------------------------
               -- 품질판정의뢰 헤더ID(qc_itemreq_id) 생성
               -- ----------------------------------------------------------------------------
               v_qc_itemreq_id := SEQ_MM4080_H.NEXTVAL;
               v_item_type := 'EAM'; --자재
               -- ----------------------------------------------------------------------------
               -- 품질판정의뢰 헤더 생성(mm4080_h)
               -- ----------------------------------------------------------------------------
               INSERT
               INTO   mm4080_h
               (   qc_itemreq_id                -- 품질판정의뢰헤더_ID_품목
                     ,corcd                        -- 법인코드
                     ,bizcd                        -- 사업장코드
                     ,qc_req_no                    -- 판정의뢰번호
                     ,request_type                 -- 품질판정의뢰유형
                     ,request_user_id              -- 품질판정의뢰자_ID
                     ,request_date                 -- 품질판정의뢰일자
                     ,eval_date                    -- 판정일자
                     ,request_status               -- 판정의뢰상태
                     ,start_date                   -- 사용시작일
                     ,end_date                     -- 사용종료일
                     ,use_flag                     -- 사용여부
                     ,input_user_id                -- 등록담당자
                     ,input_date                   -- 등록일자
                     ,edit_user_id                 -- 수정담당자
                     ,edit_date                    -- 수정일자
               )
               VALUES
               (   v_qc_itemreq_id                              -- 품질판정의뢰헤더_ID_품목
                  ,IN_CORCD                                     -- 법인코드
                  ,IN_BIZCD                                     -- 사업장코드
                  ,v_qc_req_no                                  -- 판정의뢰번호
                  ,REPLACE('X4B', 'X4', '')   -- 품질판정의뢰유형
                  ,'QS_MES'                   -- 품질판정의뢰자_ID
                  ,TO_DATE(IN_TXN_DATE, 'YYYY-MM-DD') -- 품질판정의뢰일자
                  --,TO_CHAR(TO_DATE(IN_TXN_DATE), 'yyyymmdd') -- 품질판정의뢰일자
                  ,NULL                                         -- 판정일자
                  ,'A'                                          -- 판정의뢰상태(A:판정대기)
                  ,NULL                                         -- 사용시작일
                  ,NULL                                         -- 사용종료일
                  ,'Y'                                          -- 사용여부
                  ,'QS_MES'                                     -- 등록담당자
                  ,SYSDATE                                      -- 등록일자
                  ,'QS_MES'                                     -- 수정담당자
                  ,SYSDATE                                      -- 수정일자
               );

               -- ----------------------------------------------------------------------------
               -- 2.품질판정의뢰라인 생성(mm4080_d)
               -- ----------------------------------------------------------------------------
               -- ----------------------------------------------------------------------------
               -- loccd, lot_no, pallet_no에 대한 Null Value 치환.
               -- ----------------------------------------------------------------------------
               v_loccd     := PKG_SD_COMMON.get_def_loc_no   (IN_corcd, IN_bizcd); -- Default 적재위치코드
               v_lot_no    := PKG_SD_COMMON.get_def_lot_no   (IN_corcd, IN_bizcd); -- Default 로트번호
               v_pallet_no := PKG_SD_COMMON.get_def_pallet_no(IN_corcd, IN_bizcd); -- Default 팔레트번호
               --v_box_no    := mes_base.serialno                       ; -- 박스번호
               v_box_no    := ''                       ; -- 박스번호

               -- ----------------------------------------------------------------------------
               -- 부적합판정의뢰 라인ID(qc_req_id) 생성
               -- ----------------------------------------------------------------------------
               v_qc_itemreq_line_id := SEQ_MM4080_D.NEXTVAL;
               -- ----------------------------------------------------------------------------
               -- 품질판정의뢰라인 생성(mm4080_d)
               -- ----------------------------------------------------------------------------
               INSERT
               INTO   mm4080_d
               (  qc_itemreq_line_id           -- 품질판정의뢰라인_ID_품목
                  ,corcd                        -- 법인코드
                  ,bizcd                        -- 사업장코드
                  ,qc_itemreq_id                -- 품질판정의뢰헤더_ID_품목
                  ,yardno                       -- 창고번호
                  ,loccd                        -- 적재위치코드
                  ,lot_no                       -- 로트번호
                  ,pallet_no                    -- 팔레트번호
                  ,box_no                       -- 박스번호
                  ,item_type                    -- 품목유형
                  ,job_type                     -- 업무유형
                  ,partno                       -- 생산품번
                  ,vendcd                       -- 업체코드
                  ,bill_no                      -- 거래명세서번호
                  ,request_qty                  -- 판정의뢰수량
                  ,request_status               -- 판정의뢰상태
                  ,qc_qty                       -- 판정수량
                  ,eval_date                    -- 판정일자
                  ,eval_result                  -- 판정결과
                  ,remark                       -- 비고
                  ,rcv_interface_id             -- 수신_인터페이스_ID
                  ,snd_interface_id             -- 송신_인터페이스_ID
                  ,start_date                   -- 사용시작일
                  ,end_date                     -- 사용종료일
                  ,use_flag                     -- 사용여부
                  ,input_user_id                -- 등록담당자
                  ,input_date                   -- 등록일자
                  ,edit_user_id                 -- 수정담당자
                  ,edit_date                    -- 수정일자
                  ,reserve10                    -- from 창고번호
               )
               VALUES
               (   v_qc_itemreq_line_id                   -- 품질판정의뢰헤더_ID_품목
                  ,in_corcd                                -- 법인코드
                  ,in_bizcd                                -- 사업장코드
                  ,v_qc_itemreq_id                        -- 품질판정의뢰헤더_ID_품목
                  ,IN_TO_YARDNO                           -- 창고번호
                  ,v_loccd                                -- 적재위치코드
                  ,v_lot_no                               -- 로트번호
                  ,v_pallet_no                            -- 팔레트번호
                  ,v_box_no                               -- 박스번호
                  ,REPLACE(v_item_type, 'EA', '')         -- 품목유형
                  ,''--mes_base.job_type                      -- 업무유형
                  ,IN_PARTNO--mes_base.partno                        -- 생산품번
                  ,''--mes_base.vendcd                        -- 업체코드
                  ,''--mes_base.bill_no                       -- 거래명세서번호
                  ,v_conv_move_value--mes_base.interface_qty                 -- 판정의뢰수량
                  ,'A'                                    -- 판정의뢰상태(A:판정대기)
                  ,NULL                                   -- 판정수량
                  ,NULL                                   -- 판정일자
                  ,NULL                                   -- 판정결과
                  ,''--mes_base.remark                        -- 비고
                  ,v_doc_no                               -- 수신_인터페이스_ID
                  ,NULL                                   -- 송신_인터페이스_ID
                  ,NULL                                   -- 사용시작일
                  ,NULL                                   -- 사용종료일
                  ,'Y'                                    -- 사용여부
                  ,'QS_MES'             -- 등록담당자
                  ,SYSDATE                                -- 등록일자
                  ,'QS_MES'             -- 수정담당자
                  ,SYSDATE                                -- 수정일자
                  ,IN_YARDNO
               );

						-- -----------------------------------------------------------------
            -- Begin : 2018-07-17
            -- ------------------
            -- 생산불량창고 이동
            -- -----------------------------------------------------------------
					 /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
           --ELSIF (IN_SAP_MOVE_DIV = '311' AND IN_TO_YARDNO = '2910') THEN
           ELSIF (IN_SAP_MOVE_DIV = '311' AND IN_TO_YARDNO IN ('2910', '2930')) THEN
           /* End of Modification (2025/10/07) */

                v_default_end_date := '9998-12-31';
                -- ----------------------------------------------------------------------------
                -- 생산품질판정의뢰번호 생성
                -- 일자 + 순번 4 자리 = YYYYMMDD + 9999
                -- ----------------------------------------------------------------------------
                BEGIN
                    v_qc_req_no := NULL;
                    SELECT MAX(SUBSTR(pmh.QC_REQ_NO,1,9) || LPAD(SUBSTR(pmh.QC_REQ_NO,10,5) + 1,5,'0'))
                    INTO   v_qc_req_no
                    FROM   pm4080_h pmh
                    WHERE  pmh.corcd        = IN_CORCD
                    AND    pmh.bizcd        = IN_BIZCD
                    AND    pmh.qc_req_no LIKE IN_TXN_DATE || '%';

                    IF(v_qc_req_no IS NULL) THEN
                        v_qc_req_no := IN_TXN_DATE || '0001';
                    ELSE
                        v_qc_req_no := v_qc_req_no;
                    END IF;

                EXCEPTION WHEN OTHERS THEN
                    v_return_msg := 'Can not make Request No!';
                    RAISE v_run_exception;
                END;

                -- -------------------------------------------------------------
                -- 생산품질판정의뢰 헤더 ID(qc_itemreq_id) 생성
                -- -------------------------------------------------------------
                v_qc_itemreq_id := SEQ_PM4080_H.NEXTVAL;
                -- -------------------------------------------------------------
                -- 생산품질판정의뢰 헤더 생성 (pm4080_h)
                -- -------------------------------------------------------------
                INSERT
                INTO pm4080_h
                    (pm_qc_req_id                 -- 생산품질판정의뢰헤더 ID
                    ,corcd                        -- 법인코드
                    ,bizcd                        -- 사업장코드
                    ,qc_req_no                    -- 판정의뢰번호
                    ,request_type                 -- 품질판정의뢰유형
                    ,request_user_id              -- 품질판정의뢰자 ID
                    ,request_date                 -- 품질판정의뢰일자
                    ,eval_date                    -- 판정일자
                    ,request_status               -- 판정의뢰상태
                    ,active_date                  -- 사용시작일
                    ,inactive_date                -- 사용종료일
                    ,active_flag                  -- 사용여부
                    ,created_by                   -- 등록담당자
                    ,creation_date                -- 등록일자
                    ,updated_by                   -- 수정담당자
                    ,update_date                  -- 수정일자
                )
                VALUES(
                     v_qc_itemreq_id              -- 품질판정의뢰헤더 ID
                    ,IN_CORCD                     -- 법인코드
                    ,IN_BIZCD                     -- 사업장코드
                    ,v_qc_req_no                  -- 판정의뢰번호
                    ,'P'                          -- 품질판정의뢰유형
                    ,'QS_MES'                     -- 품질판정의뢰자 ID
--                    ,TO_DATE(IN_TXN_DATE,'yyyy-mm-dd') -- 품질판정의뢰일자
                    ,TO_DATE(IN_TXN_DATE,'YYYY-MM-DD') -- 품질판정의뢰일자
                    ,NULL                         -- 판정일자
                    ,'A'                          -- 판정의뢰상태 ( A:판정대기 )
--                    ,IN_TXN_DATE                  -- 사용시작일
                    ,TO_DATE(IN_TXN_DATE, 'YYYY-MM-DD')	-- 사용시작일
--                    ,v_default_end_date           -- 사용종료일
                    ,TO_DATE(v_default_end_date, 'YYYY-MM-DD') -- 사용종료일
                    ,'Y'                          -- 사용여부
                    ,'QS_MES'                     -- 등록담당자
                    ,SYSDATE                      -- 등록일자
                    ,'QS_MES'                     -- 수정담당자
                    ,SYSDATE                      -- 수정일자
              );

              -- ---------------------------------------------------------------
              -- 2.품질판정의뢰라인 생성 (pm4080_d)
              -- ---------------------------------------------------------------
              -- loccd, lot_no, pallet_no 에 대한 Null Value 치환
              -- ---------------------------------------------------------------
              v_loccd     := PKG_MM_COMMON.fn_get_default_location(IN_CORCD, IN_BIZCD);
              v_lot_no    := PKG_MM_COMMON.fn_get_default_lot(IN_CORCD, IN_BIZCD);
              v_pallet_no := PKG_MM_COMMON.fn_get_default_pallet(IN_CORCD, IN_BIZCD);
              v_box_no    := PKG_MM_COMMON.fn_get_default_boxno(IN_CORCD, IN_BIZCD);
              -- ---------------------------------------------------------------
              -- 생산품질판정라인 ID(qc_req_id) 생성
              -- ---------------------------------------------------------------
              v_qc_itemreq_line_id := SEQ_PM4080_D.NEXTVAL;
              -- ---------------------------------------------------------------
              -- 생산품질판정의뢰라인 생성 (pm4080_d)
              -- ---------------------------------------------------------------
              INSERT
              INTO   pm4080_d
                    (pm_qc_req_line_id            -- 생산품질판정의뢰라인 ID
                    ,corcd                        -- 법인코드
                    ,bizcd                        -- 사업장코드
                    ,pm_qc_req_id                 -- 생산품질판정의뢰헤더 ID
                    ,yardno                       -- 창고번호
                    ,loccd                        -- 적재위치코드
                    ,lot_no                       -- 로트번호
                    ,pallet_no                    -- 팔레트번호
                    ,box_no                       -- 박스번호
                    ,partno                       -- 생산품번
                    ,vendcd                       -- 업체코드
                    ,request_qty                  -- 판정의뢰수량
                    ,request_status               -- 판정의뢰상태
                    ,qc_qty                       -- 판정수량
                    ,eval_date                    -- 판정일자
                    ,eval_result                  -- 판정결과
                    ,remark                       -- 비고
                    ,start_date                   -- 사용시작일
                    ,end_date                     -- 사용종료일
                    ,use_flag                     -- 사용여부
                    ,input_user_id                -- 등록담당자
                    ,input_date                   -- 등록일자
                    ,edit_user_id                 -- 수정담당자
                    ,edit_date                    -- 수정일자
              )
              VALUES(
                     v_qc_itemreq_line_id         -- 생산품질판정의뢰라인 ID
                    ,in_corcd                     -- 법인코드
                    ,in_bizcd                     -- 사업장코드
                    ,v_qc_itemreq_id              -- 생산품질판정의뢰헤더 ID
                    ,IN_TO_YARDNO                 -- 창고번호
                    ,v_loccd                      -- 적재위치코드
                    ,v_lot_no                     -- 로트번호
                    ,v_pallet_no                  -- 팔레트번호
                    ,v_box_no                     -- 박스번호
                    ,IN_PARTNO                    -- 생산품번
                    ,NULL                         -- 거래명세서번호
                    ,IN_TXN_QTY                   -- 판정의뢰수량
                    ,'A'                          -- 판정의뢰상태 ( A:판정대기 )
                    ,0                            -- 판정수량
                    ,NULL                         -- 판정일자
                    ,NULL                         -- 판정결과
                    ,NULL                         -- 비고
--                    ,IN_TXN_DATE                  -- 사용시작일
                    ,TO_DATE(IN_TXN_DATE, 'YYYY-MM-DD')	-- 사용시작일
--                    ,v_default_end_date           -- 사용종료일
                    ,TO_DATE(v_default_end_date, 'YYYY-MM-DD') -- 사용종료일
                    ,'Y'                          -- 사용여부
                    ,'QS_MES'                     -- 등록담당자
                    ,SYSDATE                      -- 등록일자
                    ,'QS_MES'                     -- 수정담당자
                    ,SYSDATE                      -- 수정일자
              );
           -- -----------------------------------------------------------------
           -- End : 2018-07-17
           -- -----------------------------------------------------------------
           ELSE
               BEGIN
                  INSERT INTO mm4093
                   (   corcd          -- 1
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
                   VALUES
                   (  IN_CORCD          -- 1
                      ,IN_BIZCD          -- 2
                      ,v_doc_no          -- 3
                      ,IN_SAP_MOVE_DIV   -- 4
                      ,IN_TXN_DATE       -- 5
                      ,IN_YARDNO         -- 6
                      ,IN_PARTNO         -- 7
                      ,IN_TO_BIZCD       -- 8
                      ,IN_TO_YARDNO      -- 9
                      ,IN_PARTNO
                      ,v_conv_move_value        -- 10
                      ,v_conv_unit           -- 11
                      -- ----------------------------------------------------------
                      ,v_fr_msp_date
                      ,IN_TIME_ZONECD
                      -- ----------------------------------------------------------
                      ,SYSDATE
                      ,IN_USER_ID
                      ,v_special_indi
                      ,IN_ORDER_NO
                      ,IN_ORDER_SEQ
                      ,IN_TO_ORDER_NO
                      ,IN_TO_ORDER_SEQ
                      -- ----------------------------------------------------------
                      ,IN_UNIT        -- 10
                      ,IN_TXN_QTY           -- 11
                 	 );
               EXCEPTION
                  WHEN OTHERS THEN
                      v_return_code := pkg_mm_common.gc_others_exception;
                      v_return_msg  := 'SQLCODE : '  || SQLCODE  || chr(13) ||
                                       'SQLERRM : '  || SUBSTR(SQLERRM,1,255);
                      raise v_run_exception;
               END;

           END IF;

				 /* Modified by SKJIN (2025/10/07) : 베트남 법인(5610) 금속사업부 창고추가에 따른 변경 */
         --IF (IN_TO_YARDNO = '3910') THEN
         IF (IN_TO_YARDNO IN ('3910', '3920')) THEN
          /* End of Modification (2025/10/07) */
          BEGIN
            v_default_end_date := '9998-12-31';
            -- -----------------------------------------------------------------
            -- 영업품질판정의뢰번호 생성
            -- 일자 + 순번 4 자리 = YYYYMMDD + 9999
            -- -----------------------------------------------------------------
            BEGIN
                v_qc_req_no := NULL;
                -- -------------------------------------------------------------
                SELECT MAX(SUBSTR(sdh.QC_REQ_NO,1,9) || LPAD(SUBSTR(sdh.QC_REQ_NO,10,5) + 1,5,'0'))
                INTO   v_qc_req_no
                FROM   sd4080_h   sdh
                WHERE  sdh.corcd     = IN_CORCD
                AND    sdh.bizcd     = IN_BIZCD
                AND    sdh.qc_req_no LIKE IN_TXN_DATE || '%';

                IF(v_qc_req_no IS NULL) THEN
                    v_qc_req_no := IN_TXN_DATE || '0001';
                ELSE
                    v_qc_req_no := v_qc_req_no;
                END IF;
            EXCEPTION WHEN OTHERS THEN
                v_return_code := SUBSTR(SQLCODE,1,9);
                v_return_msg  := SUBSTR(SQLERRM,1,255);
                raise v_run_exception;
            END;
            -- -----------------------------------------------------------------
            -- 영업품질판정의뢰 헤더 ID (qc_prodreq_id) 생성
            -- -----------------------------------------------------------------
            v_qc_itemreq_id := SEQ_SD4080_H.NEXTVAL;
            -- -----------------------------------------------------------------
            -- 영업품질판정의뢰 헤더 생성 (sd4080_h)
            -- -----------------------------------------------------------------
            INSERT INTO sd4080_h(
                qc_prodreq_id           -- 영업품질판정의뢰헤더 ID
               ,corcd                   -- 법인코드
               ,bizcd                   -- 사업장코드
               ,qc_req_no               -- 판정의뢰번호
               ,request_type            -- 품질판정의뢰유형
               ,request_user_id         -- 품질판정의뢰자 ID
               ,request_date            -- 품질판정의뢰일자
               ,eval_date               -- 판정일자
               ,request_status          -- 판정의뢰상태
               ,start_date              -- 사용시작일
               ,end_date                -- 사용종료일
               ,use_flag                -- 사용여부
               ,input_user_id           -- 등록담당자
               ,input_date              -- 등록일자
               ,edit_user_id            -- 수정담당자
               ,edit_date               -- 수정일자
            )
            VALUES(
                v_qc_itemreq_id         -- 품질판정의뢰헤더 ID
               ,IN_CORCD                -- 법인코드
               ,IN_BIZCD                -- 사업장코드
               ,v_qc_req_no             -- 판정의뢰번호
               ,'S'                     -- 품질판정의뢰유형
               ,'QS_MES'                -- 품질판정의뢰자 ID
               ,TO_DATE(IN_TXN_DATE,'YYYY-MM-DD') -- 품질판정의뢰일자
               ,NULL                    -- 판정일자
               ,'A'                     -- 판정의뢰상태 ( A:판정대기 )
               ,TO_DATE(IN_TXN_DATE, 'YYYY-MM-DD') -- 사용시작일
               ,TO_DATE(v_default_end_date, 'YYYY-MM-DD') -- 사용종료일
               ,'Y'                     -- 사용여부
               ,'QS_MES'                -- 등록담당자
               ,SYSDATE                 -- 등록일자
               ,'QS_MES'                -- 수정담당자
               ,SYSDATE                 -- 수정일자
            );
			            -- -----------------------------------------------------------------
			            -- 2.영업품질판정의뢰라인 생성 (sd4080_d)
			            -- -----------------------------------------------------------------
			            -- 영업품질판정라인 ID 생성
			            -- -----------------------------------------------------------------
			            v_qc_itemreq_line_id := SEQ_SD4080_D.NEXTVAL;
			            -- -----------------------------------------------------------------
			            -- 영업품질판정의뢰라인 생성 (sd4080_d)
			            -- -----------------------------------------------------------------
			            INSERT INTO sd4080_d
			            (   qc_prodreq_line_id      -- 영업품질판정의뢰라인 ID
			               ,corcd                   -- 법인코드
			               ,bizcd                   -- 사업장코드
			               ,qc_prodreq_id           -- 영업품질판정의뢰헤더 ID
			               ,yardno                  -- 창고번호
			               ,loccd                   -- 적재위치코드
			               ,lot_no                  -- 로트번호
			               ,pallet_no               -- 팔레트번호
			               ,box_no                  -- 박스번호
			               ,partno                  -- 생산품번
			               ,vendcd                  -- 업체코드
			               ,request_qty             -- 판정의뢰수량
			               ,request_status          -- 판정의뢰상태
			               ,qc_qty                  -- 판정수량
			               ,eval_date               -- 판정일자
			               ,eval_result             -- 판정결과
			               ,remark                  -- 비고
			               ,start_date              -- 사용시작일
			               ,end_date                -- 사용종료일
			               ,use_flag                -- 사용여부
			               ,input_user_id           -- 등록담당자
			               ,input_date              -- 등록일자
			               ,edit_user_id            -- 수정담당자
			               ,edit_date               -- 수정일자
			            )
			            VALUES
			            (  v_qc_itemreq_line_id    -- 영업품질판정의뢰라인 ID
			               ,in_corcd                -- 법인코드
			               ,in_bizcd                -- 사업장코드
			               ,v_qc_itemreq_id         -- 영업품질판정의뢰헤더 ID
			               ,IN_TO_YARDNO            -- 창고번호
			               ,v_loccd                 -- 적재위치코드
			               ,v_lot_no                -- 로트번호
			               ,v_pallet_no             -- 팔레트번호
			               ,v_box_no                -- 박스번호
			               ,IN_PARTNO               -- 생산품번
			               ,NULL                    -- 거래명세서번호
			               ,IN_TXN_QTY              -- 판정의뢰수량
			               ,'A'                     -- 판정의뢰상태 ( A:판정대기 )
			               ,0                       -- 판정수량
			               ,NULL                    -- 판정일자
			               ,NULL                    -- 판정결과
			               ,NULL                    -- 비고
			               ,TO_DATE(IN_TXN_DATE, 'YYYY-MM-DD')  -- 사용시작일
			               ,TO_DATE(v_default_end_date, 'YYYY-MM-DD')   -- 사용종료일
			               ,'Y'                     -- 사용여부
			               ,'QS_MES'                -- 등록담당자
			               ,SYSDATE                 -- 등록일자
			               ,'QS_MES'                -- 수정담당자
			               ,SYSDATE                 -- 수정일자
			            );

		          EXCEPTION WHEN OTHERS THEN
		             NULL;
		          END;
	       	 END IF;
       END IF;

        -----------------------------------------------------------------------
        -- 처리결과 리턴
        -----------------------------------------------------------------------
        OUT_DOC_NO      := v_doc_no;
        OUT_RETURN_CODE := pkg_mm_common.gc_return_ok;
        OUT_RETURN_MSG  := 'success transfer between warehouse(mm4093)';

    EXCEPTION
        WHEN v_run_exception THEN
            ROLLBACK;
            OUT_RETURN_CODE := v_return_code;
            OUT_RETURN_MSG  := v_return_msg;

        WHEN OTHERS THEN
            ROLLBACK;
            OUT_RETURN_CODE := pkg_mm_common.gc_others_exception;
            OUT_RETURN_MSG  := 'SQLCODE : ' || SQLCODE || chr(13) ||
                               'SQLERRM : ' || SUBSTR(SQLERRM,1,255);
    END MOV_IN_OUT_QMS;