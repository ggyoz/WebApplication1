using CSR.Models;
using CSR.Models.Api;
using CSR.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CSR.Controllers.Api
{
    /// <summary>
    /// 외부 프로젝트(Next.js 서버)용 공통코드(TB_COMM_CODE) 조회 API
    /// </summary>
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
    [ApiExplorerSettings(GroupName = "external")]
    [Produces("application/json")]
    public class CommCodeApiController : ControllerBase
    {
        private readonly ICommCodeService _commCodeService;
        private readonly ILogger<CommCodeApiController> _logger;

        public CommCodeApiController(ICommCodeService commCodeService, ILogger<CommCodeApiController> logger)
        {
            _commCodeService = commCodeService;
            _logger = logger;
        }

        /// <summary>
        /// 공통코드 그룹 목록 조회
        /// </summary>
        /// <remarks>최상위(PARENTID = 0) 중 사용 중(USEYN = 'Y')인 그룹을 정렬 순서대로 돌려준다.</remarks>
        /// <response code="200">그룹 목록</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="500">서버 오류</response>
        [HttpGet("groups")]
        [ProducesResponseType(typeof(List<ApiCommCodeItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetGroups()
        {
            try
            {
                var allCodes = await _commCodeService.GetAllCommCodesAsync();
                return Ok(ActiveSorted(allCodes.Where(c => c.PARENTID == 0)));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "공통코드 그룹 조회 중 오류 발생");
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        /// <summary>
        /// 공통코드 목록 조회 (부모 코드 ID 또는 그룹명으로)
        /// </summary>
        /// <remarks>
        /// parentId 또는 groupName 중 하나를 넘긴다 (둘 다 넘기면 parentId 우선).
        /// 해당 부모의 바로 아래 코드 중 사용 중(USEYN = 'Y')인 것을 정렬 순서대로 돌려준다.
        ///
        /// - parentId: 부모 코드 ID (예: 54 → 공지 유형)
        /// - groupName: 최상위 그룹의 코드명 (예: 공정문제점 화면처럼 CODE 문자열을 저장하는 그룹)
        /// </remarks>
        /// <param name="parentId">부모 코드 ID</param>
        /// <param name="groupName">최상위 그룹 코드명</param>
        /// <response code="200">코드 목록 (없으면 빈 배열)</response>
        /// <response code="400">parentId, groupName 둘 다 없음</response>
        /// <response code="401">토큰 없음, 만료 또는 위조</response>
        /// <response code="404">groupName 에 해당하는 그룹이 없음</response>
        /// <response code="500">서버 오류</response>
        [HttpGet]
        [ProducesResponseType(typeof(List<ApiCommCodeItem>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status500InternalServerError)]
        public async Task<IActionResult> GetCodes([FromQuery] int? parentId, [FromQuery] string? groupName)
        {
            if (parentId == null && string.IsNullOrWhiteSpace(groupName))
            {
                return BadRequest(new ApiErrorResponse { Success = false, Message = "parentId 또는 groupName 을 입력해주세요." });
            }

            try
            {
                var allCodes = await _commCodeService.GetAllCommCodesAsync();

                var pid = parentId;
                if (pid == null)
                {
                    var group = allCodes.FirstOrDefault(c => c.PARENTID == 0 && c.CODENM == groupName!.Trim());
                    if (group == null)
                    {
                        return NotFound(new ApiErrorResponse { Success = false, Message = "공통코드 그룹을 찾을 수 없습니다." });
                    }
                    pid = group.CODEID;
                }

                return Ok(ActiveSorted(allCodes.Where(c => c.PARENTID == pid)));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "공통코드 조회 중 오류 발생. ParentId: {ParentId}, GroupName: {GroupName}", parentId, groupName);
                return StatusCode(500, new ApiErrorResponse { Success = false, Message = "내부 서버 오류가 발생했습니다." });
            }
        }

        private static List<ApiCommCodeItem> ActiveSorted(IEnumerable<CommCode> codes) =>
            codes.Where(c => c.USEYN == "Y")
                 .OrderBy(c => c.SORTORDER)
                 .ThenBy(c => c.CODEID)
                 .Select(ApiCommCodeItem.From)
                 .ToList();
    }
}
