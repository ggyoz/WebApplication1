using CSR.Models;
using CSR.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
using System.Threading.Tasks;
using Microsoft.Extensions.Logging;
using System.Collections.Generic;
using Microsoft.AspNetCore.Http;
using System;
using Microsoft.AspNetCore.Mvc.Rendering;
using System.IO;
using System.Linq;

namespace CSR.Controllers
{
    [Authorize]
    public class IssueController : Controller
    {
        private readonly IIssueService _issueService;
        private readonly ICommCodeService _commCodeService;
        private readonly UserService _userService;
        private readonly CorpService _corpService;
        private readonly DeptService _deptService;
        private readonly ILogger<IssueController> _logger;

        private const string GROUP_STAGE = "공정문제점_단계";
        private const string GROUP_ISSUE_TYPE = "공정문제점_문제유형";
        private const string GROUP_PROC_STATUS = "공정문제점_진행상태";

        public IssueController(
            IIssueService issueService,
            ICommCodeService commCodeService,
            UserService userService,
            CorpService corpService,
            DeptService deptService,
            ILogger<IssueController> logger)
        {
            _issueService = issueService;
            _commCodeService = commCodeService;
            _userService = userService;
            _corpService = corpService;
            _deptService = deptService;
            _logger = logger;
        }

        private async Task LoadCommonViewBagsAsync()
        {
            ViewBag.StageCodes = await _commCodeService.GetSelectListByGroupNameAsync(GROUP_STAGE);
            ViewBag.IssueTypeCodes = await _commCodeService.GetSelectListByGroupNameAsync(GROUP_ISSUE_TYPE);
            ViewBag.ProcStatusCodes = await _commCodeService.GetSelectListByGroupNameAsync(GROUP_PROC_STATUS);
            ViewBag.PriorityCodes = await _commCodeService.GetSelectListByPCodeAsync(1);
        }

        // 작성자 소속(팀/사업장/본부) 또는 담당부서로 배정된 경우 접근 허용
        private bool CanAccess(IssueInfo issue)
        {
            if (User.IsInRole("R3") || User.IsInRole("R4")) return true;

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (!string.IsNullOrEmpty(userId) && issue.REQUSERID == userId) return true;

            var sessionDeptCd = HttpContext.Session.GetString("DeptCd");
            var sessionOfficeCd = HttpContext.Session.GetString("OfficeCd");
            var sessionTeamCd = HttpContext.Session.GetString("TeamCd");

            if (!string.IsNullOrEmpty(sessionTeamCd) && sessionTeamCd == issue.TEAMCD) return true;
            if (!string.IsNullOrEmpty(sessionOfficeCd) && sessionOfficeCd == issue.OFFICECD) return true;
            if (!string.IsNullOrEmpty(sessionDeptCd) && sessionDeptCd == issue.DEPTCD) return true;

            if (issue.DeptAnswers != null && issue.DeptAnswers.Any(d =>
                    (!string.IsNullOrEmpty(sessionTeamCd) && d.DEPTCD == sessionTeamCd) ||
                    (!string.IsNullOrEmpty(sessionOfficeCd) && d.DEPTCD == sessionOfficeCd) ||
                    (!string.IsNullOrEmpty(sessionDeptCd) && d.DEPTCD == sessionDeptCd)))
            {
                return true;
            }

            return false;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? stageCd = null,
            string? issueTypeCd = null,
            string? procStatusCd = null,
            string? priorityCd = null,
            string? searchValue = null,
            string? corCd = null,
            string? deptCd = null,
            string? officeCd = null,
            string? teamCd = null,
            bool assignedOnly = false)
        {
            var sessionCorCd = HttpContext.Session.GetString("CorCd");
            var sessionDeptCd = HttpContext.Session.GetString("DeptCd");
            var sessionOfficeCd = HttpContext.Session.GetString("OfficeCd");
            var sessionTeamCd = HttpContext.Session.GetString("TeamCd");

            if (!User.IsInRole("R3") && !User.IsInRole("R4"))
            {
                if (string.IsNullOrEmpty(sessionDeptCd))
                {
                    return RedirectToAction("Login", "Account");
                }
            }

            if (User.IsInRole("R1") || User.IsInRole("R2"))
            {
                corCd = sessionCorCd;
            }

            string? myDeptCd = null;
            if (assignedOnly)
            {
                var myDepts = new[] { sessionDeptCd, sessionOfficeCd, sessionTeamCd }
                    .Where(d => !string.IsNullOrEmpty(d));
                myDeptCd = string.Join(",", myDepts);
                if (string.IsNullOrEmpty(myDeptCd)) myDeptCd = null;
            }

            ViewData["StageCd"] = stageCd;
            ViewData["IssueTypeCd"] = issueTypeCd;
            ViewData["ProcStatusCd"] = procStatusCd;
            ViewData["PriorityCd"] = priorityCd;
            ViewData["SearchValue"] = searchValue;
            ViewData["CorCd"] = corCd;
            ViewData["DeptCd"] = deptCd;
            ViewData["OfficeCd"] = officeCd;
            ViewData["TeamCd"] = teamCd;
            ViewData["AssignedOnly"] = assignedOnly;

            await LoadCommonViewBagsAsync();
            ViewBag.CorCdList = await _corpService.GetSelectListByCorpAsync();

            var pagedResult = await _issueService.GetIssueInfosAsync(
                pageNumber, pageSize, stageCd, issueTypeCd, procStatusCd, priorityCd,
                searchValue, corCd, deptCd, officeCd, teamCd, myDeptCd);

            return View(pagedResult);
        }

        [Authorize]
        public async Task<IActionResult> Create()
        {
            await LoadCommonViewBagsAsync();
            ViewBag.DeptTree = await _deptService.GetDeptTreeAsync();

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var user = await _userService.GetUserWithDetailsByIdAsync(userId!);

            var issueInfo = new IssueInfo
            {
                OCCUR_DATE = DateTime.Now,
                DUEDATE = DateTime.Now.AddDays(7),
                ReqUserName = user?.UserName,
                CorpName = user?.CorpName,
                DeptName = user?.DeptName,
                OfficeName = user?.OfficeName,
                TeamName = user?.TeamName,
                CORCD = user?.CorCd,
                DEPTCD = user?.DeptCd,
                OFFICECD = user?.OfficeCd,
                TEAMCD = user?.TeamCd,
                REQUSERID = userId,
                REG_USERID = userId,
            };

            return View(issueInfo);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public async Task<IActionResult> Create(IssueInfo issueInfo, [FromForm] List<string> deptCds, List<IFormFile> files)
        {
            ModelState.Remove(nameof(IssueInfo.OFFICECD));
            ModelState.Remove(nameof(IssueInfo.TEAMCD));

            if (deptCds == null || !deptCds.Any())
            {
                ModelState.AddModelError("", "담당부서를 1개 이상 선택해주세요.");
            }

            if (ModelState.IsValid)
            {
                try
                {
                    var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "admin";
                    issueInfo.REQUSERID = userId;
                    issueInfo.REG_USERID = userId;

                    var newIssueId = await _issueService.CreateIssueInfoAsync(issueInfo, deptCds!, files);
                    return RedirectToAction(nameof(Details), new { id = newIssueId });
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error creating issue.");
                    ModelState.AddModelError("", "공정문제점 등록 중 오류가 발생했습니다.");
                }
            }

            await LoadCommonViewBagsAsync();
            ViewBag.DeptTree = await _deptService.GetDeptTreeAsync();
            return View(issueInfo);
        }

        public async Task<IActionResult> Details(int id)
        {
            var issueInfo = await _issueService.GetIssueInfoByIdAsync(id);
            if (issueInfo == null)
            {
                return NotFound();
            }

            if (!CanAccess(issueInfo))
            {
                return Forbid();
            }

            return View(issueInfo);
        }

        [Authorize]
        public async Task<IActionResult> Edit(int id)
        {
            var issueInfo = await _issueService.GetIssueInfoByIdAsync(id);
            if (issueInfo == null)
            {
                return NotFound();
            }

            if (!CanAccess(issueInfo))
            {
                return Forbid();
            }

            await LoadCommonViewBagsAsync();
            return View(issueInfo);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public async Task<IActionResult> Edit(int id, IssueInfo issueInfo, List<IFormFile> newFiles, [FromForm] List<int> deletedFiles)
        {
            if (id != issueInfo.ISSUEID)
            {
                return BadRequest();
            }

            ModelState.Remove(nameof(IssueInfo.CORCD));
            ModelState.Remove(nameof(IssueInfo.DEPTCD));
            ModelState.Remove(nameof(IssueInfo.OFFICECD));
            ModelState.Remove(nameof(IssueInfo.TEAMCD));
            ModelState.Remove(nameof(IssueInfo.REQUSERID));
            ModelState.Remove(nameof(IssueInfo.REG_USERID));

            if (ModelState.IsValid)
            {
                try
                {
                    issueInfo.UPDATE_USERID = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";
                    await _issueService.UpdateIssueInfoAsync(issueInfo, newFiles, deletedFiles);
                    return RedirectToAction(nameof(Details), new { id = issueInfo.ISSUEID });
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error updating issue {IssueId}.", id);
                    ModelState.AddModelError("", "공정문제점 수정 중 오류가 발생했습니다.");
                }
            }

            await LoadCommonViewBagsAsync();
            var originalIssue = await _issueService.GetIssueInfoByIdAsync(id);
            issueInfo.AttachFiles = originalIssue?.AttachFiles ?? new List<IssueFile>();
            return View(issueInfo);
        }

        [Authorize]
        public async Task<IActionResult> Answer(int issueDeptId)
        {
            var deptAnswer = await _issueService.GetIssueDeptByIdAsync(issueDeptId);
            if (deptAnswer == null)
            {
                return NotFound();
            }

            var issueInfo = await _issueService.GetIssueInfoByIdAsync(deptAnswer.ISSUEID);
            if (issueInfo == null)
            {
                return NotFound();
            }

            if (!CanAccess(issueInfo))
            {
                return Forbid();
            }

            ViewBag.IssueInfo = issueInfo;
            return View(deptAnswer);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public async Task<IActionResult> Answer(int issueDeptId, IssueDept deptAnswer, List<IFormFile> newFiles)
        {
            if (issueDeptId != deptAnswer.ISSUE_DEPTID)
            {
                return BadRequest();
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (string.IsNullOrEmpty(userId))
            {
                return Challenge();
            }

            var existing = await _issueService.GetIssueDeptByIdAsync(issueDeptId);
            if (existing == null)
            {
                return NotFound();
            }

            try
            {
                deptAnswer.ANSWER_USERID = userId;
                await _issueService.SubmitDeptAnswerAsync(deptAnswer, newFiles);
                TempData["ToastMessage"] = "답변이 등록되었습니다.";
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error submitting dept answer for IssueDeptId {IssueDeptId}.", issueDeptId);
                TempData["ToastMessage"] = "답변 등록 중 오류가 발생했습니다.";
            }

            return RedirectToAction(nameof(Details), new { id = existing.ISSUEID });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public async Task<IActionResult> Close(int id, string? closeRemark)
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (string.IsNullOrEmpty(userId))
            {
                return Challenge();
            }

            var result = await _issueService.CloseIssueAsync(id, userId, closeRemark);
            TempData["ToastMessage"] = result
                ? "종결 처리되었습니다."
                : "모든 담당부서가 답변을 완료해야 종결할 수 있습니다.";

            return RedirectToAction(nameof(Details), new { id });
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        [Authorize]
        public async Task<IActionResult> DeleteConfirmed(int id)
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";
            await _issueService.DeleteIssueInfoAsync(id, userId);
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> DownloadFile(int id)
        {
            var file = await _issueService.GetIssueFileByIdAsync(id);
            if (file == null || string.IsNullOrEmpty(file.FILEPATH) || string.IsNullOrEmpty(file.REAL_FILENAME))
            {
                return NotFound();
            }

            var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", file.FILEPATH);
            if (!System.IO.File.Exists(filePath))
            {
                return NotFound();
            }

            return PhysicalFile(filePath, "application/octet-stream", file.REAL_FILENAME);
        }
    }
}
