using CSR.Models;
using CSR.Models.Api;
using CSR.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using System.Text;

namespace CSR.Controllers.Api
{
    /// <summary>
    /// 외부 프로젝트(Next.js 서버)용 회의 안건 API
    /// </summary>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    [Produces("application/json")]
    public class AgendaApiController : ControllerBase
    {
        private const int ContentMaxBytes = 1000;

        private readonly AgendaService _agendaService;
        private readonly AgendaAttachmentService _attachmentService;
        private readonly InstructionService _instructionService;
        private readonly MeetingService _meetingService;
        private readonly UserService _userService;
        private readonly ILogger<AgendaApiController> _logger;

        public AgendaApiController(AgendaService agendaService, AgendaAttachmentService attachmentService, InstructionService instructionService,
            MeetingService meetingService, UserService userService, ILogger<AgendaApiController> logger)
        {
            _agendaService = agendaService;
            _attachmentService = attachmentService;
            _instructionService = instructionService;
            _meetingService = meetingService;
            _userService = userService;
            _logger = logger;
        }

        /// <summary>
        /// 회의의 안건 목록 조회
        /// </summary>
        /// <remarks>사용 중인 안건을 등록순(AGENDA_ID)으로 돌려준다. 각 안건에 사용 중인 첨부파일 목록(attachments)과 지시사항 목록(instructions)이 들어간다.</remarks>
        /// <param name="meetingId">회의 ID</param>
        /// <response code="200">안건 목록 (없으면 빈 배열)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">회의가 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpGet]
        [ProducesResponseType(typeof(List<ApiAgendaItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetList([FromQuery] long meetingId)
        {
            try
            {
                if (await _meetingService.GetMeetingByIdAsync(meetingId) == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "회의를 찾을 수 없습니다." });
                }

                var agendas = (await _agendaService.GetAgendasByMeetingIdAsync(meetingId)).ToList();
                var attachmentsByAgenda = (await _attachmentService.GetByMeetingIdAsync(meetingId))
                    .ToLookup(att => att.AgendaId);
                var instructionsByAgenda = agendas.Count == 0
                    ? Enumerable.Empty<Instruction>().ToLookup(i => 0L)
                    : (await _instructionService.GetByAgendaIdsAsync(agendas.Select(a => a.AgendaId)))
                        .ToLookup(i => i.AgendaId ?? 0L);

                var items = agendas.Select(a =>
                {
                    var item = ToApiItem(a);
                    item.Attachments = attachmentsByAgenda[a.AgendaId].Select(ApiAttachmentItem.From).ToList();
                    item.Instructions = instructionsByAgenda[a.AgendaId].Select(ApiInstructionItem.From).ToList();
                    return item;
                }).ToList();

                return Ok(items);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "안건 목록 조회 중 오류 발생. MeetingId: {MeetingId}", meetingId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 안건 추가
        /// </summary>
        /// <remarks>
        /// 등록자는 토큰의 사용자로 기록된다. 참석자 ID(AuthorId)를 비우면 등록자 본인이 참석자가 되고,
        /// 지정하면 사용 중인 사용자여야 한다. 첨부파일은 이 API에서 받지 않는다.
        /// </remarks>
        /// <response code="201">추가된 안건</response>
        /// <response code="400">입력값 오류 (필수값 누락, 길이 초과, 없거나 삭제된 회의, 없는 참석자 ID)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpPost]
        [Consumes("application/json")]
        [ProducesResponseType(typeof(ApiAgendaItem), StatusCodes.Status201Created)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Create([FromBody] ApiAgendaCreateRequest request)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var authorId = string.IsNullOrWhiteSpace(request.AuthorId) ? loginUserId : request.AuthorId.Trim();
                var content = request.Content?.Trim() ?? string.Empty;

                if (authorId != loginUserId && await _userService.GetUserByIdAsync(authorId) == null)
                    ModelState.AddModelError(nameof(request.AuthorId), "존재하지 않거나 사용 중이 아닌 사용자입니다.");
                ValidateContent(content, nameof(request.Content));

                if (await _meetingService.GetMeetingByIdAsync(request.MeetingId!.Value) == null)
                    ModelState.AddModelError(nameof(request.MeetingId), "회의를 찾을 수 없습니다.");

                if (!ModelState.IsValid)
                {
                    return ValidationProblem(ModelState);
                }

                var agendaId = await _agendaService.CreateAgendaAsync(request.MeetingId!.Value, authorId, content, loginUserId);
                var created = await _agendaService.GetAgendaByIdAsync(agendaId);

                return StatusCode(StatusCodes.Status201Created, created == null ? new ApiAgendaItem { AgendaId = agendaId } : ToApiItem(created));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "안건 추가 중 오류 발생. MeetingId: {MeetingId}", request.MeetingId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 안건 수정 (안건 내용, 논의내용, 결과)
        /// </summary>
        /// <remarks>
        /// 보낸 값으로 통째로 바뀐다. 논의내용/결과를 null 또는 빈 값으로 보내면 지워지므로,
        /// 기존 값을 유지하려면 조회한 값을 그대로 다시 보내야 한다. 참석자(AuthorId)는 바뀌지 않는다.
        /// </remarks>
        /// <param name="agendaId">안건 ID</param>
        /// <param name="request">수정 내용</param>
        /// <response code="200">수정된 안건</response>
        /// <response code="400">입력값 오류 (필수값 누락, 길이 초과)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">안건이 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpPut("{agendaId:long}")]
        [Consumes("application/json")]
        [ProducesResponseType(typeof(ApiAgendaItem), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Update(long agendaId, [FromBody] ApiAgendaUpdateRequest request)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var content = request.Content?.Trim() ?? string.Empty;
                ValidateContent(content, nameof(request.Content));

                if (!ModelState.IsValid)
                {
                    return ValidationProblem(ModelState);
                }

                var discussion = string.IsNullOrWhiteSpace(request.Discussion) ? null : request.Discussion;
                var result = string.IsNullOrWhiteSpace(request.Result) ? null : request.Result;

                var affected = await _agendaService.UpdateAgendaAsync(agendaId, content, discussion, result, loginUserId);
                if (affected == 0)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "안건을 찾을 수 없습니다." });
                }

                var updated = await _agendaService.GetAgendaByIdAsync(agendaId);
                var item = updated == null ? new ApiAgendaItem { AgendaId = agendaId } : ToApiItem(updated);
                item.Attachments = (await _attachmentService.GetByAgendaIdAsync(agendaId)).Select(ApiAttachmentItem.From).ToList();
                item.Instructions = (await _instructionService.GetByAgendaIdAsync(agendaId)).Select(ApiInstructionItem.From).ToList();
                return Ok(item);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "안건 수정 중 오류 발생. AgendaId: {AgendaId}", agendaId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 안건 삭제 (논리삭제)
        /// </summary>
        /// <remarks>
        /// USEYN 을 'N' 으로 바꾼다. 연결된 지시사항도 보고상태와 상관없이 함께 'N' 으로 바뀐다
        /// (서버 설정 Meeting:CascadeDeleteInstructions, 기본 켜짐). 첨부파일은 그대로 남는다.
        /// </remarks>
        /// <param name="agendaId">안건 ID</param>
        /// <response code="204">삭제됨 (응답 본문 없음)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">안건이 없거나 이미 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpDelete("{agendaId:long}")]
        [ProducesResponseType(StatusCodes.Status204NoContent)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Delete(long agendaId)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var affected = await _agendaService.DeleteAgendaAsync(agendaId, loginUserId);
                if (affected == 0)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "안건을 찾을 수 없습니다." });
                }

                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "안건 삭제 중 오류 발생. AgendaId: {AgendaId}", agendaId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 안건 첨부파일 업로드
        /// </summary>
        /// <remarks>
        /// multipart/form-data, 필드 이름 files (여러 개 가능). 파일당 20MB 이하,
        /// 허용 확장자: pdf, doc, docx, xls, xlsx, ppt, pptx, hwp, hwpx, txt, csv, jpg, jpeg, png, gif, bmp, zip.
        /// 하나라도 검사에 걸리면 아무것도 저장하지 않고 400을 돌려준다.
        /// </remarks>
        /// <param name="agendaId">안건 ID</param>
        /// <param name="files">업로드할 파일</param>
        /// <response code="201">저장된 첨부파일 목록</response>
        /// <response code="400">파일 없음, 허용되지 않는 확장자, 20MB 초과, 파일명 길이 초과</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">안건이 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpPost("{agendaId:long}/attachments")]
        [Consumes("multipart/form-data")]
        [RequestSizeLimit(100L * 1024 * 1024)] // 요청 전체 100MB (파일당 20MB는 아래에서 검사)
        [RequestFormLimits(MultipartBodyLengthLimit = 100L * 1024 * 1024)]
        [ProducesResponseType(typeof(List<ApiAttachmentItem>), StatusCodes.Status201Created)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> UploadAttachments(long agendaId, [FromForm] List<IFormFile> files)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                if (await _agendaService.GetAgendaByIdAsync(agendaId) == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "안건을 찾을 수 없습니다." });
                }

                if (files == null || files.Count == 0)
                {
                    ModelState.AddModelError(nameof(files), "업로드할 파일을 선택해주세요.");
                }
                else
                {
                    foreach (var error in files.Select(AgendaAttachmentService.Validate).Where(e => e != null))
                    {
                        ModelState.AddModelError(nameof(files), error!);
                    }
                }

                if (!ModelState.IsValid)
                {
                    return ValidationProblem(ModelState);
                }

                var ids = await _attachmentService.SaveAsync(agendaId, files!, loginUserId);
                var saved = (await _attachmentService.GetByAgendaIdAsync(agendaId))
                    .Where(att => ids.Contains(att.AttachmentId))
                    .Select(ApiAttachmentItem.From)
                    .ToList();

                return StatusCode(StatusCodes.Status201Created, saved);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "안건 첨부파일 업로드 중 오류 발생. AgendaId: {AgendaId}", agendaId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        // 안건 내용: 필수, VARCHAR2(1000) (DB: AL32UTF8 + BYTE 기준 → 한글 1자 = 3byte)
        private void ValidateContent(string content, string key)
        {
            if (content.Length == 0)
                ModelState.AddModelError(key, "안건 내용을 입력해주세요.");
            else if (Encoding.UTF8.GetByteCount(content) > ContentMaxBytes)
                ModelState.AddModelError(key, "안건 내용은 1000byte(한글 약 333자)를 넘을 수 없습니다.");
        }

        private static ApiAgendaItem ToApiItem(Agenda a) => new()
        {
            AgendaId = a.AgendaId,
            MeetingId = a.MeetingId,
            AuthorId = a.AuthorId,
            AuthorName = a.AuthorName,
            Content = a.Content,
            Discussion = a.Discussion,
            Result = a.Result,
            RegDate = a.RegDate,
            RegUserId = a.RegUserId
        };
    }
}
