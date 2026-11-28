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
    /// 외부 프로젝트(Next.js 서버)용 지시사항 API
    /// </summary>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    [Produces("application/json")]
    public class InstructionApiController : ControllerBase
    {
        private const int TitleMaxBytes = 200;
        private const int DepartmentMaxBytes = 100;

        private readonly InstructionService _instructionService;
        private readonly AgendaService _agendaService;
        private readonly UserService _userService;
        private readonly ILogger<InstructionApiController> _logger;
        private readonly HashSet<string> _adminUserIds;

        public InstructionApiController(InstructionService instructionService, AgendaService agendaService,
            UserService userService, IConfiguration configuration, ILogger<InstructionApiController> logger)
        {
            _instructionService = instructionService;
            _agendaService = agendaService;
            _userService = userService;
            _logger = logger;

            // 등록자 외에 지시사항을 삭제할 수 있는 사용자 ID 목록 (appsettings Meeting:AdminUserIds, 없으면 admin)
            var adminIds = configuration.GetSection("Meeting:AdminUserIds").Get<string[]>();
            _adminUserIds = new HashSet<string>(adminIds is { Length: > 0 } ? adminIds : new[] { "admin" }, StringComparer.OrdinalIgnoreCase);
        }

        /// <summary>
        /// 안건의 지시사항 목록 조회
        /// </summary>
        /// <remarks>사용 중인 지시사항을 등록순(INSTRUCTION_ID)으로 돌려준다.</remarks>
        /// <param name="agendaId">안건 ID</param>
        /// <response code="200">지시사항 목록 (없으면 빈 배열)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">안건이 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpGet]
        [ProducesResponseType(typeof(List<ApiInstructionItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetList([FromQuery] long agendaId)
        {
            try
            {
                if (await _agendaService.GetAgendaByIdAsync(agendaId) == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "안건을 찾을 수 없습니다." });
                }

                var instructions = await _instructionService.GetByAgendaIdAsync(agendaId);
                return Ok(instructions.Select(ApiInstructionItem.From).ToList());
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "지시사항 목록 조회 중 오류 발생. AgendaId: {AgendaId}", agendaId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 지시사항 전체 조회 (검색 + 페이징)
        /// </summary>
        /// <remarks>
        /// 사용 중인 지시사항 전체를 최신 등록순(INSTRUCTION_ID 내림차순)으로 돌려준다. 검색 조건은 모두 선택이며 AND 로 묶인다.
        ///
        /// - title: 지시내용 부분일치 (대소문자 무시)
        /// - assigneeName: 담당자명 부분일치
        /// - reportStatus: 보고상태 코드 (INST01 대기 / INST02 진행중 / INST03 보고완료 / INST04 종결 / INST05 보류)
        /// - securityLevel: 보안등급 (1~5)
        /// </remarks>
        /// <param name="title">지시내용(제목) 일부</param>
        /// <param name="assigneeName">담당자명 일부</param>
        /// <param name="reportStatus">보고상태 코드</param>
        /// <param name="securityLevel">보안등급 (1~5)</param>
        /// <param name="pageNumber">페이지 번호 (1부터, 기본 1)</param>
        /// <param name="pageSize">페이지 크기 (1~100, 기본 20)</param>
        /// <response code="200">검색 결과 (items 가 없으면 빈 배열)</response>
        /// <response code="400">잘못된 검색 조건 (보안등급 범위, 페이지 번호/크기)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpGet("search")]
        [ProducesResponseType(typeof(ApiPagedResult<ApiInstructionItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Search(
            [FromQuery] string? title,
            [FromQuery] string? assigneeName,
            [FromQuery] string? reportStatus,
            [FromQuery] int? securityLevel,
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 20)
        {
            if (securityLevel != null && (securityLevel < 1 || securityLevel > 5))
                ModelState.AddModelError(nameof(securityLevel), "보안등급은 1~5 사이여야 합니다.");
            if (pageNumber < 1)
                ModelState.AddModelError(nameof(pageNumber), "페이지 번호는 1 이상이어야 합니다.");
            if (pageSize < 1 || pageSize > 100)
                ModelState.AddModelError(nameof(pageSize), "페이지 크기는 1~100 사이여야 합니다.");

            if (!ModelState.IsValid)
            {
                return ValidationProblem(ModelState);
            }

            try
            {
                var result = await _instructionService.SearchAsync(title, assigneeName, reportStatus, securityLevel, pageNumber, pageSize);
                return Ok(ApiPagedResult<ApiInstructionItem>.From(result, ApiInstructionItem.From));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "지시사항 전체 조회 중 오류 발생. Title: {Title}, AssigneeName: {AssigneeName}, ReportStatus: {ReportStatus}, SecurityLevel: {SecurityLevel}",
                    title, assigneeName, reportStatus, securityLevel);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 지시사항 상세 조회
        /// </summary>
        /// <param name="instructionId">지시사항 ID</param>
        /// <response code="200">지시사항 상세</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">지시사항이 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpGet("{instructionId:long}")]
        [ProducesResponseType(typeof(ApiInstructionItem), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetDetail(long instructionId)
        {
            try
            {
                var instruction = await _instructionService.GetByIdAsync(instructionId);
                if (instruction == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "지시사항을 찾을 수 없습니다." });
                }

                return Ok(ApiInstructionItem.From(instruction));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "지시사항 상세 조회 중 오류 발생. InstructionId: {InstructionId}", instructionId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 지시사항 등록
        /// </summary>
        /// <remarks>
        /// 등록자(지시자)는 토큰의 사용자로 기록되고, 보고상태는 INST01(대기)로 시작한다.
        /// 안건 ID를 비우면 안건과 무관한 지시사항이 된다.
        /// </remarks>
        /// <response code="201">등록된 지시사항 (Location 헤더에 상세 조회 URL)</response>
        /// <response code="400">입력값 오류 (필수값 누락, 길이 초과, 보안등급 범위, 없는 안건/담당자)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpPost]
        [Consumes("application/json")]
        [ProducesResponseType(typeof(ApiInstructionItem), StatusCodes.Status201Created)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Create([FromBody] ApiInstructionCreateRequest request)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var title = request.Title?.Trim() ?? string.Empty;
                var department = NullIfBlank(request.Department);
                var assigneeId = NullIfBlank(request.AssigneeId);

                await ValidateCommonAsync(title, department, assigneeId);

                if (request.AgendaId != null && await _agendaService.GetAgendaByIdAsync(request.AgendaId.Value) == null)
                    ModelState.AddModelError(nameof(request.AgendaId), "안건을 찾을 수 없습니다.");

                if (!ModelState.IsValid)
                {
                    return ValidationProblem(ModelState);
                }

                var instructionId = await _instructionService.CreateAsync(request.AgendaId, title, NullIfBlank(request.Detail, trim: false),
                    request.OrderedDate?.Date, department, assigneeId, request.SecurityLevel!.Value, loginUserId);

                var created = await _instructionService.GetByIdAsync(instructionId);
                return CreatedAtAction(nameof(GetDetail), new { instructionId },
                    created == null ? new ApiInstructionItem { InstructionId = instructionId } : ApiInstructionItem.From(created));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "지시사항 등록 중 오류 발생. AgendaId: {AgendaId}", request.AgendaId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 지시사항 수정
        /// </summary>
        /// <remarks>
        /// 보낸 값으로 통째로 바뀐다 (선택 항목을 null 로 보내면 지워진다). 안건 ID와 보고상태는 바뀌지 않는다.
        /// 종결(INST04)된 지시사항은 수정할 수 없다 (400).
        /// </remarks>
        /// <param name="instructionId">지시사항 ID</param>
        /// <param name="request">수정 내용</param>
        /// <response code="200">수정된 지시사항</response>
        /// <response code="400">입력값 오류, 또는 종결된 지시사항 ({ success: false, message: "종결된 지시사항은 수정할 수 없습니다." })</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">지시사항이 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpPut("{instructionId:long}")]
        [Consumes("application/json")]
        [ProducesResponseType(typeof(ApiInstructionItem), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Update(long instructionId, [FromBody] ApiInstructionUpdateRequest request)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var title = request.Title?.Trim() ?? string.Empty;
                var department = NullIfBlank(request.Department);
                var assigneeId = NullIfBlank(request.AssigneeId);

                await ValidateCommonAsync(title, department, assigneeId);

                if (!ModelState.IsValid)
                {
                    return ValidationProblem(ModelState);
                }

                var affected = await _instructionService.UpdateAsync(instructionId, title, NullIfBlank(request.Detail, trim: false),
                    request.OrderedDate?.Date, department, assigneeId, request.SecurityLevel!.Value, loginUserId);

                if (affected == 0)
                {
                    // WHERE 의 REPORT_STATUS <> 'INST04' 때문인지, 없거나 삭제된 건인지 구분
                    var status = await _instructionService.GetStatusAsync(instructionId);
                    if (status == InstructionService.StatusClosed)
                    {
                        return BadRequest(new ApiErrorResponse { Success = false, Message = "종결된 지시사항은 수정할 수 없습니다." });
                    }
                    return NotFound(new ApiErrorResponse { Success = false, Message = "지시사항을 찾을 수 없습니다." });
                }

                var updated = await _instructionService.GetByIdAsync(instructionId);
                return Ok(updated == null ? new ApiInstructionItem { InstructionId = instructionId } : ApiInstructionItem.From(updated));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "지시사항 수정 중 오류 발생. InstructionId: {InstructionId}", instructionId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 지시사항 삭제 (논리삭제)
        /// </summary>
        /// <remarks>
        /// USEYN 을 'N' 으로 바꾼다. 등록자(지시자) 본인과 관리자 계정(admin)만 삭제할 수 있다.
        /// 보고상태와 상관없이 삭제할 수 있다 (종결 건 포함).
        /// </remarks>
        /// <param name="instructionId">지시사항 ID</param>
        /// <response code="204">삭제됨 (응답 본문 없음)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="403">등록자도 관리자도 아님</response>
        /// <response code="404">지시사항이 없거나 이미 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpDelete("{instructionId:long}")]
        [ProducesResponseType(StatusCodes.Status204NoContent)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Delete(long instructionId)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var instruction = await _instructionService.GetByIdAsync(instructionId);
                if (instruction == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "지시사항을 찾을 수 없습니다." });
                }

                var isOwner = string.Equals(instruction.RegUserId, loginUserId, StringComparison.OrdinalIgnoreCase);
                if (!isOwner && !_adminUserIds.Contains(loginUserId))
                {
                    return StatusCode(StatusCodes.Status403Forbidden,
                        new ApiErrorResponse { Success = false, Message = "지시사항은 등록자 본인 또는 관리자만 삭제할 수 있습니다." });
                }

                if (await _instructionService.DeleteAsync(instructionId, loginUserId) == 0)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "지시사항을 찾을 수 없습니다." });
                }

                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "지시사항 삭제 중 오류 발생. InstructionId: {InstructionId}", instructionId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        // 등록/수정 공통 검사 (DB: AL32UTF8 + BYTE 기준 → 한글 1자 = 3byte). 보안등급 범위는 [Range] 로 검사됨
        private async Task ValidateCommonAsync(string title, string? department, string? assigneeId)
        {
            if (title.Length == 0)
                ModelState.AddModelError("Title", "지시내용을 입력해주세요.");
            else if (Encoding.UTF8.GetByteCount(title) > TitleMaxBytes)
                ModelState.AddModelError("Title", "지시내용은 200byte(한글 약 66자)를 넘을 수 없습니다.");

            if (department != null && Encoding.UTF8.GetByteCount(department) > DepartmentMaxBytes)
                ModelState.AddModelError("Department", "담당부서는 100byte(한글 약 33자)를 넘을 수 없습니다.");

            if (assigneeId != null && await _userService.GetUserByIdAsync(assigneeId) == null)
                ModelState.AddModelError("AssigneeId", "존재하지 않거나 사용 중이 아닌 사용자입니다.");
        }

        private static string? NullIfBlank(string? value, bool trim = true) =>
            string.IsNullOrWhiteSpace(value) ? null : (trim ? value.Trim() : value);
    }
}
