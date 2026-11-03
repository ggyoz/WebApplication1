CREATE OR REPLACE PROCEDURE SYSADM.SP_SEND_EMAIL_ERM
(
     A_PARAMS     IN  VARCHAR2, --받는사람
     A_SUBJECT    IN  VARCHAR2, --제목
     A_CONTENTS   IN  VARCHAR2  --내용
)
IS

      MAIL_HOST      VARCHAR2(100) := 'gw.mobaseelec.com';
      MAIL_SENDER    VARCHAR2(100) := 'mailsend@mobaseelec.com';

      CONN UTL_SMTP.CONNECTION;

      CRLF         VARCHAR2(2) := CHR(13) || CHR(10) ;
      HTML_CRLF    VARCHAR2(4) := '<BR>' ;


BEGIN

      -- 연결자 생성
      CONN := UTL_SMTP.OPEN_CONNECTION(MAIL_HOST,25);

      -- Ehlo
      UTL_SMTP.EHLO(CONN, MAIL_HOST);

      -- Authentificate
      UTL_SMTP.COMMAND(CONN, 'AUTH LOGIN');
      UTL_SMTP.COMMAND(CONN, UTL_RAW.CAST_TO_VARCHAR2(UTL_ENCODE.BASE64_ENCODE(UTL_RAW.CAST_TO_RAW('mailsend@mobaseelec.com'))));
      UTL_SMTP.COMMAND(CONN, UTL_RAW.CAST_TO_VARCHAR2(UTL_ENCODE.BASE64_ENCODE(UTL_RAW.CAST_TO_RAW('khrl35a$'))));

      -- 연결자가 누군지 알린다.
      UTL_SMTP.HELO(CONN, MAIL_HOST);

      -- 보내는 사람
      UTL_SMTP.MAIL(CONN, MAIL_SENDER);

      -- 받는 사람
      UTL_SMTP.RCPT(CONN, A_PARAMS);



      UTL_SMTP.OPEN_DATA(CONN);

      UTL_SMTP.WRITE_RAW_DATA(CONN, UTL_RAW.CAST_TO_RAW( 'Date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') || UTL_TCP.crlf));
      UTL_SMTP.WRITE_RAW_DATA(CONN, UTL_RAW.CAST_TO_RAW('To: ' || A_PARAMS || UTL_TCP.crlf));
      UTL_SMTP.WRITE_RAW_DATA(CONN, UTL_RAW.CAST_TO_RAW('From: ' || 'mailsend@mobaseelec.com' || UTL_TCP.crlf));
      UTL_SMTP.WRITE_DATA(CONN, 'Subject: =?UTF-8?Q?' || replace(utl_raw.cast_to_varchar2(utl_encode.quoted_printable_encode(utl_raw.cast_to_raw(A_SUBJECT))), '=' || chr(13) || chr(10), '') || '?=' || utl_tcp.crlf);


---------------------------추가

    UTL_SMTP.WRITE_DATA (CONN, 'MIME-Version: 1.0' || utl_tcp.CRLF);

    UTL_SMTP.WRITE_DATA (CONN, 'Content-Type: text/html;'|| utl_tcp.CRLF);
    UTL_SMTP.WRITE_DATA (CONN, ' charset="UTF-8"'|| utl_tcp.CRLF);
    UTL_SMTP.WRITE_DATA (CONN, 'Content-Transfer-Encoding: quoted-printable'|| utl_tcp.CRLF);
    UTL_SMTP.WRITE_DATA (CONN, utl_tcp.CRLF);

---------------------------추가

--UTL_SMTP.WRITE_RAW_DATA(CONN, UTL_ENCODE.QUOTED_PRINTABLE_ENCODE(UTL_RAW.CAST_TO_RAW(A_CONTENTS)));

			UTL_SMTP.WRITE_DATA(CONN, replace(utl_raw.cast_to_varchar2(utl_encode.quoted_printable_encode(utl_raw.cast_to_raw(A_CONTENTS))), '=' || chr(13) || chr(10), '') || utl_tcp.crlf);

      UTL_SMTP.WRITE_DATA (CONN, utl_tcp.crlf );

      UTL_SMTP.CLOSE_DATA(CONN);

      UTL_SMTP.QUIT(CONN);

   EXCEPTION

    WHEN UTL_SMTP.TRANSIENT_ERROR OR UTL_SMTP.PERMANENT_ERROR THEN

      BEGIN

        UTL_SMTP.QUIT(CONN);

      EXCEPTION

        WHEN UTL_SMTP.TRANSIENT_ERROR OR UTL_SMTP.PERMANENT_ERROR THEN

          NULL; -- When the SMTP server is down or unavailable, we don't have
                -- a connection to the server. The quit call will raise an
                -- exception that we can ignore.
      END;

     /* RAISE_APPLICATION_ERROR(-20000,
        'Failed to send mail due to the following error: ' || SQLERRM);*/
      --V_MSG := SQLERRM;

END SP_SEND_EMAIL_ERM;
