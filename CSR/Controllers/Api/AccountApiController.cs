using CSR.Models.Api;
using CSR.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using System.Security.Claims;
using System.Text;

namespace CSR.Controllers.Api
{
    /// <summary>
    /// 외부 프로젝트(Next.js 서버)용 인증 API
    /// </summary>
    /// <remarks>
    /// 쿠키/세션 대신 JWT를 발급한다.
    /// 이 토큰으로 호출하는 API에는 [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]를 붙이고,
    /// Swagger 외부 API 문서에 나오도록 [ApiExplorerSettings(GroupName = "external")]를 붙인다.
    /// </remarks>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    [Produces("application/json")]
    public class AccountApiController : ControllerBase
    {
        private readonly UserService _userService;
        private readonly IConfiguration _configuration;
        private readonly ILogger<AccountApiController> _logger;

        public AccountApiController(UserService userService, IConfiguration configuration, ILogger<AccountApiController> logger)
        {
            _userService = userService;
            _configuration = configuration;
            _logger = logger;
        }

        /// <summary>
        /// 로그인 (JWT 발급)
        /// </summary>
        /// <remarks>
        /// 아이디/비밀번호가 맞으면 JWT를 발급한다. 유효기간은 Jwt:ExpireMinutes(기본 1일).
        /// 발급받은 token을 이후 요청의 `Authorization: Bearer {token}` 헤더에 넣는다.
        /// </remarks>
        /// <response code="200">로그인 성공</response>
        /// <response code="400">아이디 또는 비밀번호 누락</response>
        /// <response code="401">아이디 또는 비밀번호 불일치</response>
        /// <response code="500">서버 오류</response>
        [HttpPost("login")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> Login([FromBody] LoginRequest model)
        {
            try
            {
                var user = await _userService.AuthenticateAsync(model.UserId!, model.Password!);
                if (user == null)
                {
                    return Unauthorized(new ApiErrorResponse { Success = false, Message = "아이디 또는 비밀번호가 올바르지 않습니다." });
                }

                // 기존 ReqApi 등이 세션에서 읽던 조직 정보를 토큰 클레임으로 넣는다.
                // 클레임 타입은 쿠키 로그인과 같게 맞춰서 User.Identity.Name, User.IsInRole이 그대로 동작한다.
                var claims = new List<Claim>
                {
                    new Claim(ClaimTypes.Name, user.UserId ?? string.Empty),
                    new Claim(ClaimTypes.NameIdentifier, user.UserId ?? string.Empty),
                    new Claim("UserName", user.UserName ?? string.Empty),
                    new Claim("CorCd", user.CorCd ?? string.Empty),
                    new Claim("DeptCd", user.DeptCd ?? string.Empty),
                    new Claim("OfficeCd", user.OfficeCd ?? string.Empty),
                    new Claim("TeamCd", user.TeamCd ?? string.Empty),
                };

                if (!string.IsNullOrEmpty(user.UserDiv))
                {
                    claims.Add(new Claim(ClaimTypes.Role, user.UserDiv));
                }

                var expiresAt = DateTime.UtcNow.AddMinutes(_configuration.GetValue("Jwt:ExpireMinutes", 1440));

                var tokenDescriptor = new SecurityTokenDescriptor
                {
                    Subject = new ClaimsIdentity(claims),
                    Issuer = _configuration["Jwt:Issuer"],
                    Audience = _configuration["Jwt:Audience"],
                    Expires = expiresAt,
                    SigningCredentials = new SigningCredentials(
                        new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_configuration["Jwt:Key"]!)),
                        SecurityAlgorithms.HmacSha256)
                };

                var token = new JsonWebTokenHandler().CreateToken(tokenDescriptor);

                return Ok(new LoginResponse
                {
                    Token = token,
                    ExpiresAt = expiresAt,
                    User = new ApiUserInfo
                    {
                        UserId = user.UserId,
                        UserName = user.UserName,
                        UserDiv = user.UserDiv,
                        CorCd = user.CorCd,
                        DeptCd = user.DeptCd,
                        OfficeCd = user.OfficeCd,
                        TeamCd = user.TeamCd
                    }
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "API 로그인 처리 중 오류 발생");
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 내 정보 조회
        /// </summary>
        /// <remarks>
        /// 토큰에 담긴 사용자 정보를 그대로 돌려준다 (DB 조회 없음). 토큰이 유효한지 확인하는 용도로도 쓴다.
        /// </remarks>
        /// <response code="200">토큰의 사용자 정보</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        [HttpGet("me")]
        [ProducesResponseType(typeof(ApiUserInfo), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        public IActionResult Me()
        {
            return Ok(new ApiUserInfo
            {
                UserId = User.Identity?.Name,
                UserName = User.FindFirstValue("UserName"),
                UserDiv = User.FindFirstValue(ClaimTypes.Role),
                CorCd = User.FindFirstValue("CorCd"),
                DeptCd = User.FindFirstValue("DeptCd"),
                OfficeCd = User.FindFirstValue("OfficeCd"),
                TeamCd = User.FindFirstValue("TeamCd")
            });
        }
    }
}
