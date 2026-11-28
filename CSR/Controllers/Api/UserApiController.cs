using CSR.Models.Api;
using CSR.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CSR.Controllers.Api
{
    /// <summary>
    /// 외부 프로젝트(Next.js 서버)용 사용자 API
    /// </summary>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    [Produces("application/json")]
    public class UserApiController : ControllerBase
    {
        private readonly UserService _userService;
        private readonly ILogger<UserApiController> _logger;

        public UserApiController(UserService userService, ILogger<UserApiController> logger)
        {
            _userService = userService;
            _logger = logger;
        }

        /// <summary>
        /// 사용자 검색
        /// </summary>
        /// <remarks>
        /// 사용 중(USEYN = 'Y')인 사용자 중 사용자 ID 또는 사용자명에 검색어가 포함된 사용자를 사용자명 순으로 돌려준다 (대소문자 무시).
        /// 검색어를 비우면 사용 중인 전체 사용자를 돌려준다.
        /// </remarks>
        /// <param name="searchText">검색어 (사용자 ID 또는 사용자명 일부)</param>
        /// <response code="200">검색 결과 목록 (없으면 빈 배열)</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpGet]
        [ProducesResponseType(typeof(List<ApiUserSearchItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Search([FromQuery] string? searchText)
        {
            try
            {
                var users = await _userService.GetUsersForSearchAsync(searchText ?? string.Empty);

                var items = users.Select(u => new ApiUserSearchItem
                {
                    UserId = u.UserId,
                    UserName = u.UserName,
                    EmpNo = u.EmpNo,
                    UserDiv = u.UserDiv,
                    CorCd = u.CorCd,
                    CorpName = u.CorpName,
                    DeptCd = u.DeptCd,
                    DeptName = u.DeptName,
                    OfficeCd = u.OfficeCd,
                    OfficeName = u.OfficeName,
                    TeamCd = u.TeamCd,
                    TeamName = u.TeamName,
                    MobPhoneNo = u.MobPhoneNo,
                    EmailAddr = u.EmailAddr
                }).ToList();

                return Ok(items);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "사용자 검색 중 오류 발생. SearchText: {SearchText}", searchText);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }
    }
}
