-- ===================================================================
-- TB_DEFECT_MAIL : 불량메일발송 규칙 (품목 + 불량유형 -> 발송여부)
-- ===================================================================
-- ITEMCD, DEFECT_CLASS_ID 는 NULL 허용 -> NULL = "전체" 를 의미
--   ex) ITEMCD=NULL, DEFECT_CLASS_ID=123        : 품목 무관, 해당 불량유형이면 항상 발송
--   ex) ITEMCD='ABC123', DEFECT_CLASS_ID=NULL   : 해당 품목이면 불량유형 무관하게 발송
--   ex) ITEMCD=NULL, DEFECT_CLASS_ID=NULL       : 전체 품목/전체 불량유형 (기본 수신자)
--
-- 매칭 우선순위(권장) : 품목+불량유형 일치 > 품목만 일치 > 불량유형만 일치 > 전체
--   -> 화면/로직에서 우선순위별로 조회하여 가장 구체적인 규칙 1건(또는 규칙들)을 적용

-- CREATE TABLE "SYSADM"."TB_DEFECT_MAIL"
--    (  "DEFECT_MAIL_ID"    NUMBER        NOT NULL ENABLE,   -- 불량메일규칙 ID (PK)
--       "CORCD"             VARCHAR2(5)   NOT NULL ENABLE,   -- 법인코드
--       "BIZCD"             VARCHAR2(5)   NOT NULL ENABLE,   -- 사업장코드
--       "ITEMCD"            VARCHAR2(50),                    -- 품목코드 (NULL=전체품목)
--       "DEFECT_CLASS_ID"   NUMBER,                           -- 불량유형 ID (NULL=전체불량유형, QS1060 참조)
--       "USE_FLAG"          VARCHAR2(10),                    -- 사용여부 (Y/N)
--       "INPUT_USER_ID"     VARCHAR2(10),                    -- 최초등록자
--       "INPUT_DATE"        DATE,                            -- 최초등록일
--       "EDIT_USER_ID"      VARCHAR2(10),                    -- 최종수정자
--       "EDIT_DATE"         DATE,                            -- 최종수정일
--        FOREIGN KEY ("CORCD")
--         REFERENCES "SYSADM"."XD2000" ("CORCD") ENABLE,
--        FOREIGN KEY ("BIZCD")
--         REFERENCES "SYSADM"."XD2010" ("BIZCD") ENABLE,
--        FOREIGN KEY ("DEFECT_CLASS_ID")
--         REFERENCES "SYSADM"."QS1060" ("DEFECT_CLASS_ID") ENABLE
--    ) ;

--실제 생성 쿼리 
CREATE TABLE "SYSADM"."TB_DEFECT_MAIL"
   (  "DEFECT_MAIL_ID"    NUMBER        NOT NULL ENABLE,   -- 불량메일규칙 ID (PK)
      "CORCD"             VARCHAR2(5)   NOT NULL ENABLE,   -- 법인코드
      "BIZCD"             VARCHAR2(5)   NOT NULL ENABLE,   -- 사업장코드
      "ITEMCD"            VARCHAR2(50)  NOT NULL ENABLE,   -- 품목코드 (NULL=전체품목)
      "DEFECT_CLASS_ID"   NUMBER 		NOT NULL ENABLE,   -- 불량유형 ID (NULL=전체불량유형, QS1060 참조)
      "USE_FLAG"          VARCHAR2(10),                    -- 사용여부 (Y/N)
      "INPUT_USER_ID"     VARCHAR2(10),                    -- 최초등록자
      "INPUT_DATE"        DATE,                            -- 최초등록일
      "EDIT_USER_ID"      VARCHAR2(10),                    -- 최종수정자
      "EDIT_DATE"         DATE,                            -- 최종수정일       
       FOREIGN KEY ("DEFECT_CLASS_ID")
        REFERENCES "SYSADM"."QS1060" ("DEFECT_CLASS_ID") ENABLE
   ) ;

CREATE UNIQUE INDEX "SYSADM"."XPKTB_DEFECT_MAIL" ON "SYSADM"."TB_DEFECT_MAIL" ("DEFECT_MAIL_ID")
  ;
ALTER TABLE "SYSADM"."TB_DEFECT_MAIL" ADD PRIMARY KEY ("DEFECT_MAIL_ID")
  USING INDEX "SYSADM"."XPKTB_DEFECT_MAIL"  ENABLE;

-- 동일 법인/사업장 내 (품목,불량유형) 조합 중복 등록 방지
-- NULL은 각각 '*'/-1로 치환하여 유니크 처리 (Oracle은 NULL을 서로 다른 값으로 취급하므로 그대로 두면 중복 등록 가능)
CREATE UNIQUE INDEX "SYSADM"."XAK1TB_DEFECT_MAIL" ON "SYSADM"."TB_DEFECT_MAIL"
  (CORCD, BIZCD, NVL(ITEMCD,'*'), NVL(TO_CHAR(DEFECT_CLASS_ID),'-1'))
  ;

COMMENT ON TABLE  SYSADM.TB_DEFECT_MAIL IS '불량메일발송 규칙';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.DEFECT_MAIL_ID  IS '불량메일규칙 ID';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.CORCD           IS '법인코드';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.BIZCD           IS '사업장코드';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.ITEMCD          IS '품목코드 (NULL=전체품목)';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.DEFECT_CLASS_ID IS '불량유형 ID (NULL=전체불량유형)';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.USE_FLAG        IS '사용여부';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.INPUT_USER_ID   IS '최초등록자';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.INPUT_DATE      IS '최초등록일';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.EDIT_USER_ID    IS '최종수정자';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL.EDIT_DATE       IS '최종수정일';

-- PK 채번용 시퀀스 (CSR에서 INSERT ... VALUES (SEQ_TB_DEFECT_MAIL.NEXTVAL, ...) 형태로 사용)
CREATE SEQUENCE SYSADM.SEQ_TB_DEFECT_MAIL START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE SYSADM.SEQ_TB_DEFECT_MAIL_ADDR START WITH 1 INCREMENT BY 1;

