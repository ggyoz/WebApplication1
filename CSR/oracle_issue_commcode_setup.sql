-- 공정문제점 관리 메뉴 공통코드(TB_COMM_CODE) 등록 (Oracle 11g R2용)
-- ==========================================
-- ReqInfo(TB_REQ_INFO)는 화면에서 CODEID(자동채번 숫자)를 값으로 그대로 저장하는 방식이라
-- 컨트롤러 곳곳에 "69", "65", "83" 같은 매직넘버가 박혀있음.
-- 이 매직넘버는 SEQ_COMM_CODE 채번 순서에 의존하기 때문에 실 운영 DB에 실행하기 전에는
-- 정확한 값을 알 수 없어 위험함.
-- 공정문제점 메뉴는 이 방식 대신, 안정적인 짧은 코드값(CODE 컬럼, 예: 'DEV','CLOSED')을
-- TB_ISSUE_INFO / TB_ISSUE_DEPT 에 직접 저장하고, CODEID는 화면 표시(콤보박스 Value)에만
-- 사용하도록 설계함. IssueService에서 PARENTID + CODE 조합으로 조회.
-- ==========================================

-- ==========================================
-- 1) 단계 (개발/양산)
-- ==========================================
DECLARE
    v_parent_id NUMBER;
BEGIN
    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, 0, '공정문제점_단계', NULL, 900, '공정문제점 관리 - 단계(개발/양산)', 'Y', 'admin', SYSDATE)
    RETURNING CODEID INTO v_parent_id;

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '개발', 'DEV', 10, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '양산', 'MASS', 20, NULL, 'Y', 'admin', SYSDATE);

    DBMS_OUTPUT.PUT_LINE('공정문제점_단계 PARENTID = ' || v_parent_id);
END;
/

-- ==========================================
-- 2) 문제유형
-- ==========================================
DECLARE
    v_parent_id NUMBER;
BEGIN
    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, 0, '공정문제점_문제유형', NULL, 901, '공정문제점 관리 - 문제유형', 'Y', 'admin', SYSDATE)
    RETURNING CODEID INTO v_parent_id;

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '불량', 'DEFECT', 10, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '설비고장', 'EQUIP', 20, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '자재', 'MATERIAL', 30, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '작업방법', 'METHOD', 40, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '기타', 'ETC', 50, NULL, 'Y', 'admin', SYSDATE);

    DBMS_OUTPUT.PUT_LINE('공정문제점_문제유형 PARENTID = ' || v_parent_id);
END;
/

-- ==========================================
-- 3) 진행상태 (TB_ISSUE_INFO.PROC_STATUS)
-- ==========================================
DECLARE
    v_parent_id NUMBER;
BEGIN
    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, 0, '공정문제점_진행상태', NULL, 902, '공정문제점 관리 - 진행상태', 'Y', 'admin', SYSDATE)
    RETURNING CODEID INTO v_parent_id;

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '등록', 'REG', 10, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '답변중', 'ANSWERING', 20, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '전체답변', 'ALL_ANS', 30, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '종결', 'CLOSED', 40, NULL, 'Y', 'admin', SYSDATE);

    DBMS_OUTPUT.PUT_LINE('공정문제점_진행상태 PARENTID = ' || v_parent_id);
END;
/

-- ==========================================
-- 4) 답변상태 (TB_ISSUE_DEPT.ANSWER_STATUS)
-- ==========================================
DECLARE
    v_parent_id NUMBER;
BEGIN
    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, 0, '공정문제점_답변상태', NULL, 903, '공정문제점 관리 - 부서별 답변상태', 'Y', 'admin', SYSDATE)
    RETURNING CODEID INTO v_parent_id;

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '대기', 'WAIT', 10, NULL, 'Y', 'admin', SYSDATE);

    INSERT INTO TB_COMM_CODE (CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE)
    VALUES (SEQ_COMM_CODE.NEXTVAL, v_parent_id, '답변완료', 'DONE', 20, NULL, 'Y', 'admin', SYSDATE);

    DBMS_OUTPUT.PUT_LINE('공정문제점_답변상태 PARENTID = ' || v_parent_id);
END;
/

-- ==========================================
-- 참고: 긴급도(PRIORITYCD)는 기존 PCODE=1(긴급도) 그룹을 그대로 재사용합니다.
-- 담당부서(TB_ISSUE_DEPT.DEPTCD)는 신규 코드가 아니라 기존 조직 테이블(TB_DEPT_INFO 등)의
-- 부서코드를 그대로 사용합니다 (DeptService.GetSelectListByDeptAsync 참고).
-- ==========================================

COMMIT;
