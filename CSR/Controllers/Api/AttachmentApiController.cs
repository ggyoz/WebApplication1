using CSR.Models.Api;
using CSR.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Net.Http.Headers;
using System.Security.Claims;

namespace CSR.Controllers.Api
{
    /// <summary>
    /// 외부 프로젝트(Next.js 서버)용 안건 첨부파일 API (다운로드/미리보기, 삭제)
    /// </summary>
    /// <remarks>업로드는 POST /api/AgendaApi/{agendaId}/attachments</remarks>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    public class AttachmentApiController : ControllerBase
    {
        private readonly AgendaAttachmentService _attachmentService;
        private readonly ILogger<AttachmentApiController> _logger;

        public AttachmentApiController(AgendaAttachmentService attachmentService, ILogger<AttachmentApiController> logger)
        {
            _attachmentService = attachmentService;
            _logger = logger;
        }

        /// <summary>
        /// 첨부파일 다운로드 / 미리보기
        /// </summary>
        /// <remarks>
        /// download=true 이면 Content-Disposition: attachment (다운로드), 없으면 inline (브라우저에서 열기).
        /// 파일명은 filename*=UTF-8''… 형식으로 내려가서 한글이 깨지지 않는다.
        /// </remarks>
        /// <param name="attachmentId">첨부파일 ID</param>
        /// <param name="download">true 면 다운로드, 생략하면 미리보기(inline)</param>
        /// <response code="200">파일 내용</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">첨부파일이 없거나 삭제됨, 또는 서버에 실제 파일이 없음</response>
        /// <response code="500">서버 오류</response>
        [HttpGet("{attachmentId:long}")]
        [ProducesResponseType(typeof(FileResult), StatusCodes.Status200OK, "application/octet-stream")]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound, "application/json")]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError, "application/json")]
        public async Task<IActionResult> Download(long attachmentId, [FromQuery] bool download = false)
        {
            try
            {
                var attachment = await _attachmentService.GetByIdAsync(attachmentId);
                if (attachment == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "첨부파일을 찾을 수 없습니다." });
                }

                var physicalPath = _attachmentService.GetPhysicalPath(attachment);
                if (physicalPath == null)
                {
                    _logger.LogWarning("첨부파일 실제 파일 없음. AttachmentId: {AttachmentId}", attachmentId);
                    return NotFound(new ApiErrorResponse { Success = false, Message = "서버에서 파일을 찾을 수 없습니다." });
                }

                var contentType = string.IsNullOrEmpty(attachment.ContentType)
                    ? AgendaAttachmentService.GetContentType(attachment.FileExt ?? string.Empty)
                    : attachment.ContentType;
                var fileName = attachment.FileName ?? attachment.SaveName ?? "file";

                // 응답 내용을 Content-Type 과 다르게 해석(sniffing)하지 못하게 막는다 (inline 미리보기 보호)
                Response.Headers[HeaderNames.XContentTypeOptions] = "nosniff";

                if (download)
                {
                    // fileDownloadName 을 주면 attachment; filename=...; filename*=UTF-8''... 로 내려간다
                    return PhysicalFile(physicalPath, contentType, fileName, enableRangeProcessing: true);
                }

                var disposition = new ContentDispositionHeaderValue("inline");
                disposition.SetHttpFileName(fileName); // filename(ASCII 대체) + filename*=UTF-8''... 둘 다 설정
                Response.Headers[HeaderNames.ContentDisposition] = disposition.ToString();
                return PhysicalFile(physicalPath, contentType, enableRangeProcessing: true);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "첨부파일 다운로드 중 오류 발생. AttachmentId: {AttachmentId}", attachmentId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 첨부파일 삭제 (논리삭제)
        /// </summary>
        /// <remarks>USEYN 을 'N' 으로 바꾼다. 등록자 본인만 삭제할 수 있다. 서버의 실제 파일은 지우지 않는다.</remarks>
        /// <param name="attachmentId">첨부파일 ID</param>
        /// <response code="204">삭제됨 (응답 본문 없음)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="403">등록자가 아님</response>
        /// <response code="404">첨부파일이 없거나 이미 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpDelete("{attachmentId:long}")]
        [Produces("application/json")]
        [ProducesResponseType(StatusCodes.Status204NoContent)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Delete(long attachmentId)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var attachment = await _attachmentService.GetByIdAsync(attachmentId);
                if (attachment == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "첨부파일을 찾을 수 없습니다." });
                }

                if (!string.Equals(attachment.RegUserId, loginUserId, StringComparison.OrdinalIgnoreCase))
                {
                    return StatusCode(StatusCodes.Status403Forbidden,
                        new ApiErrorResponse { Success = false, Message = "본인이 올린 첨부파일만 삭제할 수 있습니다." });
                }

                if (await _attachmentService.DeleteAsync(attachmentId) == 0)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "첨부파일을 찾을 수 없습니다." });
                }

                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "첨부파일 삭제 중 오류 발생. AttachmentId: {AttachmentId}", attachmentId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }
    }
}
