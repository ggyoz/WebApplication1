using CSR.Models;
using Dapper;
using Microsoft.AspNetCore.StaticFiles;
using System.Data;
using System.Text;

namespace CSR.Services
{
    // 안건 첨부파일 (TB_AGENDA_ATTACHMENTS) DB 처리 + 파일 저장
    //
    // 저장 위치: {EamsFileRoot}\agendas\yyyy\MM\{Guid}.{확장자}
    //   EamsFileRoot 설정값 (appsettings): 절대경로면 그대로, 상대경로면 ContentRoot 기준. 없으면 {ContentRoot}\EAMS
    //   wwwroot 아래에 두면 로그인 없이 URL로 직접 받을 수 있으므로 반드시 wwwroot 밖에 둔다.
    // DB FILE_PATH 에는 루트 기준 상대경로만 저장한다 (루트를 옮겨도 DB 수정 불필요).
    public class AgendaAttachmentService
    {
        public const long MaxFileSize = 20L * 1024 * 1024; // 20MB

        // 허용 확장자. html/svg 처럼 브라우저에서 스크립트가 실행될 수 있는 형식은 inline 미리보기 때문에 제외한다.
        public static readonly HashSet<string> AllowedExtensions = new(StringComparer.OrdinalIgnoreCase)
        {
            "pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "hwp", "hwpx", "txt", "csv",
            "jpg", "jpeg", "png", "gif", "bmp", "zip"
        };

        private static readonly FileExtensionContentTypeProvider ContentTypeProvider = CreateContentTypeProvider();

        private readonly IDbConnection _connection;
        private readonly string _rootPath;

        public AgendaAttachmentService(IDbConnection connection, IConfiguration configuration, IWebHostEnvironment env)
        {
            _connection = connection;

            var configured = configuration["EamsFileRoot"];
            if (string.IsNullOrWhiteSpace(configured)) configured = "EAMS";
            _rootPath = Path.GetFullPath(Path.IsPathRooted(configured) ? configured : Path.Combine(env.ContentRootPath, configured));
        }

        private const string SelectColumns = @"
                       att.ATTACHMENT_ID                   AS AttachmentId,
                       att.AGENDA_ID                       AS AgendaId,
                       att.FILE_NAME                       AS FileName,
                       att.SAVE_NAME                       AS SaveName,
                       att.FILE_PATH                       AS FilePath,
                       att.FILE_EXT                        AS FileExt,
                       att.FILE_SIZE                       AS FileSize,
                       att.CONTENT_TYPE                    AS ContentType,
                       TO_CHAR(att.REG_DATE, 'YYYY-MM-DD') AS RegDate,
                       att.REG_USERID                      AS RegUserId";

        // 회의의 (사용 중인 안건의) 첨부파일 전체 - 안건 목록 응답에 안건별로 나눠 넣는다
        public async Task<IEnumerable<AgendaAttachment>> GetByMeetingIdAsync(long meetingId)
        {
            var sql = $@"
                SELECT {SelectColumns}
                FROM   TB_AGENDA_ATTACHMENTS att
                JOIN   TB_AGENDAS a ON a.AGENDA_ID = att.AGENDA_ID
                                   AND a.USEYN = 'Y'
                WHERE  a.MEETING_ID = :MeetingId
                AND    att.USEYN = 'Y'
                ORDER BY att.ATTACHMENT_ID";

            return await _connection.QueryAsync<AgendaAttachment>(sql, new { MeetingId = meetingId });
        }

        // 안건 1건의 첨부파일 - meetings.sql 5-1번
        public async Task<IEnumerable<AgendaAttachment>> GetByAgendaIdAsync(long agendaId)
        {
            var sql = $@"
                SELECT {SelectColumns}
                FROM   TB_AGENDA_ATTACHMENTS att
                WHERE  att.AGENDA_ID = :AgendaId
                AND    att.USEYN = 'Y'
                ORDER BY att.ATTACHMENT_ID";

            return await _connection.QueryAsync<AgendaAttachment>(sql, new { AgendaId = agendaId });
        }

        // 첨부파일 1건 (사용 중인 안건의 사용 중인 첨부파일만)
        public async Task<AgendaAttachment?> GetByIdAsync(long attachmentId)
        {
            var sql = $@"
                SELECT {SelectColumns}
                FROM   TB_AGENDA_ATTACHMENTS att
                JOIN   TB_AGENDAS a ON a.AGENDA_ID = att.AGENDA_ID
                                   AND a.USEYN = 'Y'
                WHERE  att.ATTACHMENT_ID = :AttachmentId
                AND    att.USEYN = 'Y'";

            return await _connection.QueryFirstOrDefaultAsync<AgendaAttachment>(sql, new { AttachmentId = attachmentId });
        }

        // 업로드 파일 1개 검사. 문제없으면 null, 있으면 오류 메시지
        public static string? Validate(IFormFile file)
        {
            var fileName = Path.GetFileName(file.FileName ?? string.Empty);
            var ext = Path.GetExtension(fileName).TrimStart('.');

            if (string.IsNullOrWhiteSpace(fileName) || file.Length == 0)
                return $"'{fileName}': 빈 파일은 올릴 수 없습니다.";
            if (!AllowedExtensions.Contains(ext))
                return $"'{fileName}': 허용되지 않는 파일 형식입니다. (허용: {string.Join(", ", AllowedExtensions)})";
            if (file.Length > MaxFileSize)
                return $"'{fileName}': 파일 크기는 20MB를 넘을 수 없습니다.";
            if (Encoding.UTF8.GetByteCount(fileName) > 255)
                return $"'{fileName}': 파일명이 너무 깁니다. (255byte, 한글 약 85자 이하)";
            return null;
        }

        // 파일 저장 + DB INSERT (검사를 통과한 파일만 넘길 것). 생성된 ATTACHMENT_ID 목록을 돌려준다.
        // DB 저장 중 오류가 나면 롤백하고 이번에 저장한 파일도 지운다.
        public async Task<List<long>> SaveAsync(long agendaId, IEnumerable<IFormFile> files, string regUserId)
        {
            var now = DateTime.Now;
            var relativeDir = Path.Combine("agendas", now.ToString("yyyy"), now.ToString("MM"));
            Directory.CreateDirectory(Path.Combine(_rootPath, relativeDir));

            var savedPaths = new List<string>();
            var ids = new List<long>();

            using var transaction = _connection.BeginTransaction();
            try
            {
                foreach (var file in files)
                {
                    var fileName = Path.GetFileName(file.FileName);
                    var ext = Path.GetExtension(fileName).TrimStart('.').ToLowerInvariant();
                    var saveName = $"{Guid.NewGuid()}.{ext}";
                    var relativePath = Path.Combine(relativeDir, saveName);
                    var absolutePath = Path.Combine(_rootPath, relativePath);

                    await using (var stream = new FileStream(absolutePath, FileMode.CreateNew))
                    {
                        await file.CopyToAsync(stream);
                    }
                    savedPaths.Add(absolutePath);

                    var attachmentId = await _connection.ExecuteScalarAsync<long>(
                        "SELECT SEQ_AGENDA_ATTACHMENTS.NEXTVAL FROM DUAL", transaction: transaction);

                    await _connection.ExecuteAsync(@"
                        INSERT INTO TB_AGENDA_ATTACHMENTS
                          (ATTACHMENT_ID, AGENDA_ID, FILE_NAME, SAVE_NAME, FILE_PATH, FILE_EXT, FILE_SIZE, CONTENT_TYPE, REG_USERID)
                        VALUES
                          (:AttachmentId, :AgendaId, :FileName, :SaveName, :FilePath, :FileExt, :FileSize, :ContentType, :RegUserId)",
                        new
                        {
                            AttachmentId = attachmentId,
                            AgendaId = agendaId,
                            FileName = fileName,
                            SaveName = saveName,
                            FilePath = relativePath,
                            FileExt = ext,
                            FileSize = file.Length,
                            ContentType = GetContentType(ext),
                            RegUserId = regUserId
                        }, transaction);

                    ids.Add(attachmentId);
                }

                transaction.Commit();
                return ids;
            }
            catch
            {
                transaction.Rollback();
                foreach (var path in savedPaths)
                {
                    try { File.Delete(path); } catch { /* 정리 실패는 무시 (원래 오류를 던지는 게 우선) */ }
                }
                throw;
            }
        }

        // 논리삭제. 실제 파일은 지우지 않는다. 반환: 삭제된 행 수
        public async Task<int> DeleteAsync(long attachmentId)
        {
            var sql = @"
                UPDATE TB_AGENDA_ATTACHMENTS
                SET    USEYN = 'N'
                WHERE  ATTACHMENT_ID = :AttachmentId
                AND    USEYN = 'Y'";

            return await _connection.ExecuteAsync(sql, new { AttachmentId = attachmentId });
        }

        // DB 의 상대경로 → 실제 경로. 루트 밖을 가리키거나 파일이 없으면 null
        public string? GetPhysicalPath(AgendaAttachment attachment)
        {
            if (string.IsNullOrEmpty(attachment.FilePath)) return null;

            var fullPath = Path.GetFullPath(Path.Combine(_rootPath, attachment.FilePath));
            var rootWithSeparator = _rootPath.EndsWith(Path.DirectorySeparatorChar) ? _rootPath : _rootPath + Path.DirectorySeparatorChar;
            if (!fullPath.StartsWith(rootWithSeparator, StringComparison.OrdinalIgnoreCase)) return null;

            return File.Exists(fullPath) ? fullPath : null;
        }

        // Content-Type 은 클라이언트가 보낸 값을 믿지 않고 확장자로 정한다
        public static string GetContentType(string ext)
        {
            return ContentTypeProvider.TryGetContentType("x." + ext, out var contentType)
                ? contentType
                : "application/octet-stream";
        }

        private static FileExtensionContentTypeProvider CreateContentTypeProvider()
        {
            var provider = new FileExtensionContentTypeProvider();
            provider.Mappings[".hwp"] = "application/x-hwp";
            provider.Mappings[".hwpx"] = "application/hwp+zip";
            return provider;
        }
    }
}
