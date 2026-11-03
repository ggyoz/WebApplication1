-- ===================================================================
-- TB_DEFECT_MAIL_ADDR : 불량메일발송 수신자 (규칙 1건당 N명)
-- ===================================================================
-- USER_ID  : 사내 담당자인 경우 사용자 ID (사용자마스터에서 이메일 조회/검증용)
-- MAIL_ADDR: 실제 발송 대상 메일주소. 사내담당자는 등록시 사용자마스터 이메일을 복사해 저장,
--            외부/특수 수신자(USER_ID 없음)는 직접 입력

CREATE TABLE "SYSADM"."TB_DEFECT_MAIL_ADDR"
   (  "DEFECT_MAIL_ADDR_ID"  NUMBER        NOT NULL ENABLE,  -- 수신자 ID (PK)
      "DEFECT_MAIL_ID"       NUMBER        NOT NULL ENABLE,  -- 불량메일규칙 ID (FK)
      "USER_ID"              VARCHAR2(10),                   -- 사내담당자 ID (외부수신자는 NULL)
      "MAIL_ADDR"            VARCHAR2(100) NOT NULL ENABLE,   -- 수신 메일주소
      "USE_FLAG"             VARCHAR2(10),                   -- 사용여부 (Y/N)
      "INPUT_USER_ID"        VARCHAR2(10),                   -- 최초등록자
      "INPUT_DATE"           DATE,                           -- 최초등록일
      "EDIT_USER_ID"         VARCHAR2(10),                   -- 최종수정자
      "EDIT_DATE"            DATE,                           -- 최종수정일
       FOREIGN KEY ("DEFECT_MAIL_ID")
        REFERENCES "SYSADM"."TB_DEFECT_MAIL" ("DEFECT_MAIL_ID") ENABLE
   ) ;

CREATE UNIQUE INDEX "SYSADM"."XPKTB_DEFECT_MAIL_ADDR" ON "SYSADM"."TB_DEFECT_MAIL_ADDR" ("DEFECT_MAIL_ADDR_ID")
  ;
ALTER TABLE "SYSADM"."TB_DEFECT_MAIL_ADDR" ADD PRIMARY KEY ("DEFECT_MAIL_ADDR_ID")
  USING INDEX "SYSADM"."XPKTB_DEFECT_MAIL_ADDR"  ENABLE;

CREATE INDEX "SYSADM"."XIF1TB_DEFECT_MAIL_ADDR" ON "SYSADM"."TB_DEFECT_MAIL_ADDR" ("DEFECT_MAIL_ID")
  ;

COMMENT ON TABLE  SYSADM.TB_DEFECT_MAIL_ADDR IS '불량메일발송 수신자';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.DEFECT_MAIL_ADDR_ID IS '수신자 ID';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.DEFECT_MAIL_ID      IS '불량메일규칙 ID';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.USER_ID             IS '사내담당자 ID (사내직원인 경우)';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.MAIL_ADDR           IS '수신 메일주소';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.USE_FLAG            IS '사용여부';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.INPUT_USER_ID       IS '최초등록자';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.INPUT_DATE          IS '최초등록일';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.EDIT_USER_ID        IS '최종수정자';
COMMENT ON COLUMN SYSADM.TB_DEFECT_MAIL_ADDR.EDIT_DATE           IS '최종수정일';
