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
    /// 외부 프로젝트(Next.js 서버)용 회의록 API
    /// </summary>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    [Produces("application/json")]
    public class MeetingApiController : ControllerBase
    {
        private readonly MeetingService _meetingService;
        private readonly UserService _userService;
        private readonly ILogger<MeetingApiController> _logger;

        public MeetingApiController(MeetingService meetingService, UserService userService, ILogger<MeetingApiController> logger)
        {
            _meetingService = meetingService;
            _userService = userService;
            _logger = logger;
        }

        /// <summary>
        /// 회의 목록 조회
        /// </summary>
        /// <remarks>
        /// 사용 중(USEYN = 'Y')인 회의를 회의일시 최신순으로 돌려준다. 안건 수는 사용 중인 안건만 센다.
        /// </remarks>
        /// <response code="200">회의 목록 (없으면 빈 배열)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpGet]
        [ProducesResponseType(typeof(List<ApiMeetingListItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetList()
        {
            try
            {
                var meetings = await _meetingService.GetMeetingsAsync();

                var items = meetings.Select(m => new ApiMeetingListItem
                {
                    MeetingId = m.MeetingId,
                    Title = m.Title,
                    OrganizerId = m.OrganizerId,
                    OrganizerName = m.OrganizerName,
                    MeetingDate = m.MeetingDate,
                    Location = m.Location,
                    AgendaCount = m.AgendaCount
                }).ToList();

                return Ok(items);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "회의 목록 조회 중 오류 발생");
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 회의 상세 조회
        /// </summary>
        /// <param name="meetingId">회의 ID</param>
        /// <response code="200">회의 상세</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">회의가 없거나 삭제됨</response>
        /// <response code="500">서버 오류</response>
        [HttpGet("{meetingId:long}")]
        [ProducesResponseType(typeof(ApiMeetingDetail), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetDetail(long meetingId)
        {
            try
            {
                var meeting = await _meetingService.GetMeetingByIdAsync(meetingId);
                if (meeting == null)
                {
                    return NotFound(new ApiErrorResponse { Success = false, Message = "회의를 찾을 수 없습니다." });
                }

                return Ok(new ApiMeetingDetail
                {
                    MeetingId = meeting.MeetingId,
                    Title = meeting.Title,
                    OrganizerId = meeting.OrganizerId,
                    OrganizerName = meeting.OrganizerName,
                    MeetingDate = meeting.MeetingDate,
                    Location = meeting.Location
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "회의 상세 조회 중 오류 발생. MeetingId: {MeetingId}", meetingId);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 회의 개설
        /// </summary>
        /// <remarks>
        /// 등록자는 토큰의 사용자로 기록된다. 주관자 ID를 비우면 등록자 본인이 주관자가 되고,
        /// 지정하면 사용 중인 사용자여야 한다. 성공 시 생성된 회의 상세를 돌려준다 (Location 헤더에 상세 조회 URL).
        /// </remarks>
        /// <response code="201">개설된 회의 상세</response>
        /// <response code="400">입력값 오류 (필수값 누락, 길이 초과, 없는 주관자 ID)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpPost]
        [Consumes("application/json")]
        [ProducesResponseType(typeof(ApiMeetingDetail), StatusCodes.Status201Created)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Create([FromBody] ApiMeetingCreateRequest request)
        {
            try
            {
                var loginUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (string.IsNullOrEmpty(loginUserId))
                {
                    return Unauthorized();
                }

                var title = request.Title?.Trim() ?? string.Empty;
                var location = string.IsNullOrWhiteSpace(request.Location) ? null : request.Location.Trim();
                var organizerId = string.IsNullOrWhiteSpace(request.OrganizerId) ? loginUserId : request.OrganizerId.Trim();

                // 컬럼 길이 검사 (DB: AL32UTF8 + BYTE 기준 → 한글 1자 = 3byte)
                if (title.Length == 0)
                    ModelState.AddModelError(nameof(request.Title), "회의명을 입력해주세요.");
                else if (Encoding.UTF8.GetByteCount(title) > 200)
                    ModelState.AddModelError(nameof(request.Title), "회의명은 200byte(한글 약 66자)를 넘을 수 없습니다.");

                if (location != null && Encoding.UTF8.GetByteCount(location) > 200)
                    ModelState.AddModelError(nameof(request.Location), "장소는 200byte(한글 약 66자)를 넘을 수 없습니다.");

                if (organizerId != loginUserId && await _userService.GetUserByIdAsync(organizerId) == null)
                    ModelState.AddModelError(nameof(request.OrganizerId), "존재하지 않거나 사용 중이 아닌 사용자입니다.");

                if (!ModelState.IsValid)
                {
                    return ValidationProblem(ModelState);
                }

                var meetingId = await _meetingService.CreateMeetingAsync(title, organizerId, request.MeetingDate!.Value, location, loginUserId);
                var created = await _meetingService.GetMeetingByIdAsync(meetingId);

                return CreatedAtAction(nameof(GetDetail), new { meetingId }, new ApiMeetingDetail
                {
                    MeetingId = meetingId,
                    Title = created?.Title,
                    OrganizerId = created?.OrganizerId,
                    OrganizerName = created?.OrganizerName,
                    MeetingDate = created?.MeetingDate,
                    Location = created?.Location
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "회의 개설 중 오류 발생. Title: {Title}", request.Title);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }
    }
}
