PROCEDURE CHK_QMS(
        IN_CORCD 						IN VARCHAR2
        ,IN_BIZCD 						IN VARCHAR2
        ,IN_IN_OUT_ORDER_NO 	        IN VARCHAR2
        ,IN_SAP_TRANCD 				    IN VARCHAR2
        ,IN_PARTNO 						IN VARCHAR2
        ,IN_YARDNO	 					IN VARCHAR2
        ,IN_YARDNO_TO					IN VARCHAR2
        ,IN_VENDCD 						IN VARCHAR2
        ,IN_QTY							IN NUMBER
        ,IN_USER_ID						IN VARCHAR2
        ,OUT_RETURN                     OUT VARCHAR2
        )IS

			V_CNT   NUMBER;
			V_REQ_QTY    NUMBER;
			V_RESULT_QTY NUMBER;
			V_PROC_QTY   NUMBER;
			V_USE_YN VARCHAR2(1);

			/* Added by SKJIN (2025/10/21) : 공정수불부-불량폐기 데이터 I/F */
			V_OTHER_LINE_ID  	NUMBER := 0;
			V_LINE_ID 				NUMBER := 0;
			V_INADEQ_LINE_ID 	NUMBER := 0;
			V_MES_DOC      		VARCHAR2(16);  -- MES자재문서번호
			V_VENDCD					VARCHAR2(10);  -- 업체정보
			V_LINECD					VARCHAR2(10);  -- 작업장코드
			V_WORKORDER 			VARCHAR2(10);	 -- 작업지시번호
			V_BUDAT						VARCHAR2(8);	 -- 전기일자(YYYYMMDD)
			V_SERIALNO 				VARCHAR2(20);	 -- 시리얼번호
			V_TRAN_TMK 				VARCHAR2(20);	 -- 트랜잭션타임키
			V_ROOTL						VARCHAR2(10);	 -- 원인공정(Z1 ~ Z9) 또는 귀책업체
			V_PO_UNIT					VARCHAR2(3);	 -- 기본단위
      V_CONV_UNIT    		VARCHAR2(3) ;
      V_CONV_MOVE_VALUE	NUMBER ;
      /* End of Add (2025/10/21) */

		BEGIN
			DBMS_OUTPUT.PUT_LINE('START');

			OUT_RETURN :='';

      -- 부적합 이동지시서와 관련된 이동인지 확인 
      SELECT COUNT(*), NVL(SUM(REQ_QTY), 0), NVL(SUM(RESULT_QTY), 0)
      INTO   V_CNT, V_REQ_QTY, V_RESULT_QTY
      FROM MM4090_H MMH
         , MM4090_D MMD
         , MM4090_L MML
      WHERE MMH.CORCD           = IN_CORCD
         AND MMH.BIZCD           = IN_BIZCD
         AND MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO
         AND DECODE(MMH.ETC_REASONCD, 'O20', '551', 'O70', '161', '311') = IN_SAP_TRANCD
         AND MMD.CORCD           = MMH.CORCD
         AND MMD.BIZCD           = MMH.BIZCD
         AND MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID
         AND MMD.PARTNO    			 = IN_PARTNO
         AND MMD.YARDNO					 = TO_NUMBER(IN_YARDNO)
         AND NVL(MMD.YARDNO_TO, 0)  = NVL(TO_NUMBER(IN_YARDNO_TO), 0)
         AND (IN_SAP_TRANCD <> '161' OR NVL(MMD.VENDCD, ' ') = NVL(IN_VENDCD, ' '))
         AND MML.CORCD           = MMD.CORCD
         AND MML.BIZCD           = MMD.BIZCD
         AND MML.OTHER_LINE_ID   = MMD.OTHER_LINE_ID
         AND MML.REQ_QTY         >= IN_QTY   -- 옮기려는 수량이 부적합이동지시서내에 포함된 수량만 FILTERING 
         AND MML.USE_FLAG        = 'Y'
         ;

			DBMS_OUTPUT.PUT_LINE(TO_CHAR(V_CNT) || ', ' || TO_CHAR(V_RESULT_QTY));

			IF V_CNT = 0 THEN
					OUT_RETURN := 'N';	--NOT RELATED QMS
					DBMS_OUTPUT.PUT_LINE('OUT_RETURN = ' || OUT_RETURN);
			ELSIF V_CNT > 0 AND V_REQ_QTY = V_RESULT_QTY THEN
				  OUT_RETURN := 'A';  -- A(RELATED QMS & ALREADY APPLIED)
					DBMS_OUTPUT.PUT_LINE('OUT_RETURN = ' || OUT_RETURN);
			ELSE
					DBMS_OUTPUT.PUT_LINE('STEP1');

					SELECT LINE_ID, OTHER_LINE_ID, INADEQ_LINE_ID, RESULT_QTY + IN_QTY
					INTO V_LINE_ID, V_OTHER_LINE_ID, V_INADEQ_LINE_ID, V_PROC_QTY
					FROM
					(
							SELECT LINE_ID, OTHER_LINE_ID, INADEQ_LINE_ID, RESULT_QTY
			        FROM MM4090_L MML
			        WHERE  MML.OTHER_LINE_ID IN
						           (SELECT MMD.OTHER_LINE_ID
						            FROM   MM4090_H MMH
						                 , MM4090_D MMD
						            WHERE  MMH.CORCD = IN_CORCD
						            AND    MMH.BIZCD = IN_BIZCD
						            AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO
					         			AND 	 DECODE(MMH.ETC_REASONCD, 'O20', '551', 'O70', '161', '311') = IN_SAP_TRANCD
						            AND    MMD.CORCD = MMH.CORCD
						            AND    MMD.BIZCD = MMH.BIZCD
						            AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID
					         			AND 	 MMD.PARTNO    			 = IN_PARTNO
								        AND 	 MMD.YARDNO					 = TO_NUMBER(IN_YARDNO)
								        AND 	 NVL(MMD.YARDNO_TO, 0) = NVL(TO_NUMBER(IN_YARDNO_TO), 0)
					         			AND    (IN_SAP_TRANCD <> '161' OR NVL(MMD.VENDCD, ' ') = NVL(IN_VENDCD, ' '))
								       )
							  AND  MML.CORCD = IN_CORCD
			          AND  MML.BIZCD = IN_BIZCD
			        	AND  DECODE(MML.ETC_REASONCD, 'O20', '551', 'O70', '161', '311') = IN_SAP_TRANCD
							  AND MML.REQ_QTY - MML.RESULT_QTY >= IN_QTY  -- 미이동수량이 이동 수량과 같거나 큰 것만 FILTERING
							  AND MML.USE_FLAG = 'Y'   -- 유효한 것만 FILTERING
							ORDER BY (CASE WHEN MML.REQ_QTY - MML.RESULT_QTY = IN_QTY AND MML.RESULT_QTY = 0 THEN 0
							               WHEN MML.REQ_QTY - MML.REQ_QTY = IN_QTY AND MML.RESULT_QTY > 0 THEN 1
							               ELSE 2
							          END), MML.REQ_QTY - MML.RESULT_QTY
					)
			    WHERE ROWNUM = 1
			    ;

					UPDATE MM4090_L MML
	        --SET    MML.RESULT_QTY = MML.RESULT_QTY + IN_QTY
	        SET    MML.RESULT_QTY = V_PROC_QTY
	        WHERE  LINE_ID = V_LINE_ID
			    ;

	 				/* Modified by SKJIN (2025/10/21) : 공정수불부-불량폐기 데이터 I/F */
					------------------------------------------------------------------------
					-- 공정수불부 - 불량폐기 데이터 I/F
					-- 후공정 반입건(IPQC) 판정 중 폐기판정건에 한해서 I/F
					------------------------------------------------------------------------
					IF IN_SAP_TRANCD = '551' AND IN_YARDNO = '2110' THEN

							-- IPQC (후공정반입에 의한 불량등록) 인지 확인
							SELECT COUNT(*), MAX(QL.VENDCD), MAX(QL.WORKORDER), MAX(QL.LINECD), MAX(QL.RESERVE11), MAX(QL.RESERVE10)
							INTO V_CNT, V_VENDCD, V_WORKORDER, V_LINECD, V_SERIALNO, V_TRAN_TMK
					 		FROM QS5060 QD  -- 품질판정 DETAIL
							   , QS4160 QL  -- 공정불량
							WHERE QD.INADEQ_LINE_ID = V_INADEQ_LINE_ID
							  AND QD.USE_FLAG = 'Y'
							  AND QD.WIP_DEFECT_ID = QL.WIP_DEFECT_ID
							  AND QL.USE_FLAG = 'Y'
							  AND QL.RESERVE09 = 'B' -- IPQC
							;

							-- IPQC (후공정반입에 의한 불량등록) 인 경우만 공정수불부 I/F
							IF V_CNT > 0 THEN

								  -- 귀책구분 = '당사'인 경우 불량 원인공정 찾기
  						    SELECT MIN(M1.RESERVE03)
							    INTO V_ROOTL
					        FROM QS5210 M1
					           , QS5230 M2
					        WHERE M1.INADEQ_LINE_ID = V_INADEQ_LINE_ID
				  	        AND M1.PARTNO = IN_PARTNO
				    	      AND M1.USE_YN = 'Y'
				      	    AND M2.SETTLE_FAULT_ID = M1.SETTLE_FAULT_ID
				        	  AND M2.USE_YN = 'Y'
				          	AND (M2.RESERVE02 IS NULL OR TO_NUMBER(REPLACE(M2.RESERVE02, ',', '')) <= IN_QTY)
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
							        WHERE M1.INADEQ_LINE_ID = V_INADEQ_LINE_ID
							          AND M1.PARTNO = IN_PARTNO
							          AND M1.USE_YN = 'Y'
							          AND M2.SETTLE_FAULT_ID = M1.SETTLE_FAULT_ID
							          AND M2.USE_YN = 'Y'
						  	        AND (M2.RESERVE02 IS NULL OR TO_NUMBER(REPLACE(M2.RESERVE02, ',', '')) <= IN_QTY)
						    	      AND M1.RESERVE01 = 'V'  -- 귀책구분('L' : 당사, 'V' : 업체)
						      	  ;
				        	END IF;

									IF V_TRAN_TMK IS NOT NULL THEN
										V_TRAN_TMK := V_TRAN_TMK || '000000';
									END IF;

                            -- -----------------------------------------------------------------
                            -- 단위확인
                            -- -----------------------------------------------------------------
					        BEGIN
					        	SELECT A.MEINS
					            INTO V_PO_UNIT
					            FROM CD0050 A
					            WHERE A.BUKRS = IN_CORCD
					              AND A.WERKS = IN_BIZCD
					              AND A.MATNR = IN_PARTNO
					              ;
                                EXCEPTION WHEN OTHERS THEN
                                    V_PO_UNIT := NULL;
                            END;

                                IF (V_PO_UNIT = 'G') THEN
                                    V_CONV_UNIT := 'G';
                                    V_CONV_MOVE_VALUE := TO_NUMBER(NVL(IN_QTY ,0)) * 1000;
                                ELSE
                                        V_CONV_UNIT := V_PO_UNIT;
                                    V_CONV_MOVE_VALUE := TO_NUMBER(NVL(IN_QTY ,0));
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
							     , MATNR
							     , SOBKZ
							     , UMWRK
							     , UMLGO, LOCAT_I, LIFNR_I, UMMAT
							     , ROOTL, GRUND, SGTXT, PLNUM, MENGE, MEINS, EBELN, EBELP
							     , ZRSLT_SAP, ZMSG_SAP, ZDATE_SAP, ZTIME_SAP, ZDATE_PO
							     , ETC2  -- IN_IN_OUT_ORDER_NO
							     , ETC3  -- IN_ADEQ_LINE_ID
							    )
                                VALUES
                                (  IN_CORCD  -- 법인코드
                                , IN_BIZCD  -- 사업장코드
                                , V_MES_DOC  -- MES 자재문서번호
                                , TO_CHAR(SYSDATE, 'YYYYMMDD')  -- IF일자(YYYYMMDD)
                                , TO_CHAR(SYSDATE, 'HH24MISS')  -- IF시간(HH24MISS)
                                --, 'T551'  -- 이동유형
                                , DECODE(FN_GET_PROC_REP_LINE('1', IN_CORCD, V_LINECD), V_ROOTL, 'T551', 'T553')
                                , TO_CHAR(SYSDATE, 'YYYYMMDD')
                                , 'SCRAP'  -- 문서 헤더 텍스트
                                , NULL -- 코스트센터
                                , FN_GET_YARDNO(IN_CORCD, IN_BIZCD, V_LINECD)  -- FROM 저장위치 (창고)
                                , FN_GET_PROC_REP_LINE('1', IN_CORCD, V_LINECD) -- FROM 로케이션 (라인그룹코드. Z1 ~ Z9)
                                , V_VENDCD -- FROM 공급업체 코드 (외주업체에서 입고된 경우만 값 입력)
                                , IN_PARTNO  -- 자재번호
                                , NULL -- 특별재고지시자
                                , IN_BIZCD  -- TO 플랜트
                                , NULL, NULL, NULL, NULL
                                , V_ROOTL -- 발생 LOCATION (라입그룹코드. Z1 ~ Z9)
                                , NULL  -- 이동사유
                                , NULL -- 텍스트
                                , V_WORKORDER -- 작업지시
                                            , V_CONV_MOVE_VALUE  -- 폐기수량
                                , V_CONV_UNIT	-- 기본단위
                                , NULL -- 구매오더번호
                                , NULL -- 구매오더 SEQ
                                , NULL, NULL, NULL, NULL, NULL
                                , IN_IN_OUT_ORDER_NO
                                , TO_CHAR(V_INADEQ_LINE_ID)
                                )
									;
							END IF;
					END IF;
	 				/* End of Modification (2025/10/21) */

	        -- ----------------------------------------------------------------------------
	        -- 기타입출고계획헤더 USE_FLAG = 'N'  MES 지시서 스캔 X
	        -- ----------------------------------------------------------------------------
	        SELECT COUNT(*), NVL(MAX(USE_YN), ' ')
	        INTO V_CNT, V_USE_YN
	        FROM IMM4070_P MMP
	        WHERE  MMP.CORCD = IN_CORCD
	        AND    MMP.BIZCD = IN_BIZCD
	        AND    MMP.INTERFACE_NO = IN_IN_OUT_ORDER_NO
	        AND    MMP.PARTNO = IN_PARTNO
	        AND    MMP.YARDNO = IN_YARDNO
	        AND    NVL(MMP.YARDNO_TO, ' ') = NVL(IN_YARDNO_TO, ' ')
	        --AND    NVL(MMP.VENDCD, ' ') = NVL(IN_VENDCD, ' ')
     			AND 	(IN_SAP_TRANCD <> '161' OR NVL(MMP.VENDCD, ' ') = NVL(IN_VENDCD, ' '))
     			AND    MMP.SAP_TRANCD = IN_SAP_TRANCD
     			AND    MMP.INTERFACE_QTY = V_PROC_QTY
     			AND    MMP.USE_YN = 'Y'
     			AND    MMP.WORK_SEQ_NO IN
			           (SELECT MMD.OTHER_LINE_ID
			            FROM   MM4090_H MMH
			                 , MM4090_D MMD
			            WHERE  MMH.CORCD = IN_CORCD
			            AND    MMH.BIZCD = IN_BIZCD
			            AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO
		         			AND 	 DECODE(MMH.ETC_REASONCD, 'O20', '551', 'O70', '161', '311') = IN_SAP_TRANCD
			            AND    MMD.CORCD = MMH.CORCD
			            AND    MMD.BIZCD = MMH.BIZCD
			            AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID
		         			AND 	 MMD.PARTNO    			 = IN_PARTNO
					        AND 	 MMD.YARDNO					 = TO_NUMBER(IN_YARDNO)
					        AND 	 NVL(MMD.YARDNO_TO, 0) = NVL(TO_NUMBER(IN_YARDNO_TO), 0)
		         			AND    (IN_SAP_TRANCD <> '161' OR NVL(MMD.VENDCD, ' ') = NVL(IN_VENDCD, ' '))
					       )
	        ;

	        IF V_USE_YN = 'Y' THEN

			        UPDATE IMM4070_P MMP
			        SET    MMP.INTERFACE_FLAG = 'N',
			               MMP.USE_YN         = 'N',
			               MMP.IUD            = 'U',
			               MMP.IF1_YN         = 'N',
			               MMP.IF2_YN         = 'N',
			               MMP.IF3_YN         = 'N',
			               MMP.IF4_YN         = 'N',
			               MMP.IF5_YN         = 'N',
			               MMP.UPDATE_USER_ID = IN_USER_ID,
			               MMP.UPDATE_DATE    = SYSDATE,
			               MMP.REG_DTM        = TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
			        WHERE  MMP.CORCD = IN_CORCD
			        AND    MMP.BIZCD = IN_BIZCD
			        AND    MMP.INTERFACE_NO = IN_IN_OUT_ORDER_NO
			        AND    MMP.PARTNO = IN_PARTNO
			        AND    MMP.YARDNO = IN_YARDNO
			        AND    NVL(MMP.YARDNO_TO, ' ') = NVL(IN_YARDNO_TO, ' ')
	   					AND 	(IN_SAP_TRANCD <> '161' OR NVL(MMP.VENDCD, ' ') = NVL(IN_VENDCD, ' '))
		     			AND    MMP.SAP_TRANCD = IN_SAP_TRANCD
		     			AND    MMP.INTERFACE_QTY = IN_QTY
		     			AND    MMP.USE_YN = 'Y'
		     			AND    MMP.WORK_SEQ_NO IN
					           (SELECT MMD.OTHER_LINE_ID
					            FROM   MM4090_H MMH
					                 , MM4090_D MMD
					            WHERE  MMH.CORCD = IN_CORCD
					            AND    MMH.BIZCD = IN_BIZCD
					            AND    MMH.IN_OUT_ORDER_NO = IN_IN_OUT_ORDER_NO
				         			AND 	 DECODE(MMH.ETC_REASONCD, 'O20', '551', 'O70', '161', '311') = IN_SAP_TRANCD
					            AND    MMD.CORCD = MMH.CORCD
					            AND    MMD.BIZCD = MMH.BIZCD
					            AND    MMD.OTHER_HEADER_ID = MMH.OTHER_HEADER_ID
				         			AND 	 MMD.PARTNO    			 = IN_PARTNO
							        AND 	 MMD.YARDNO					 = TO_NUMBER(IN_YARDNO)
							        AND 	 NVL(MMD.YARDNO_TO, 0) = NVL(TO_NUMBER(IN_YARDNO_TO), 0)
				         			AND    (IN_SAP_TRANCD <> '161' OR NVL(MMD.VENDCD, ' ') = NVL(IN_VENDCD, ' '))
							       )
							AND ROWNUM = 1
			        ;

					END IF;

					OUT_RETURN := 'Y';  -- Y(RELATED QMS & APPLY)
					DBMS_OUTPUT.PUT_LINE('OUT_RETURN = ' || OUT_RETURN);
			END IF;

		EXCEPTION
		    -- ---------------------------------------------------------------------
		    -- 예외사항 처리
		    -- ---------------------------------------------------------------------
		    WHEN OTHERS THEN
		        OUT_RETURN := 'E';
		        DBMS_OUTPUT.PUT_LINE(SQLERRM);
		END CHK_QMS;