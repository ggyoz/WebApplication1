using CSR.Models.QMS;
using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using System;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class DefectMailController : Controller
    {
        private readonly IDefectMailService _defectMailService;
        private readonly UserService _userService;

        public DefectMailController(IDefectMailService defectMailService, UserService userService)
        {
            _defectMailService = defectMailService;
            _userService = userService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? bizCd = null,
            string? itemCd = null,
            long? defectClassId = null,
            string? useFlag = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["BizCd"] = bizCd;
            ViewData["ItemCd"] = itemCd;
            ViewData["DefectClassId"] = defectClassId;
            ViewData["UseFlag"] = useFlag;

            await SetFormOptionsAsync();

            var pagedResult = await _defectMailService.GetDefectMailsAsync(
                pageNumber, pageSize, corCd, bizCd, itemCd, defectClassId, useFlag);

            return View(pagedResult);
        }

        [HttpGet]
        public async Task<IActionResult> Recipients(long id)
        {
            var defectMail = await _defectMailService.GetDefectMailByIdAsync(id);
            var recipients = await _defectMailService.GetDefectMailAddrsAsync(id);

            var viewModel = new DefectMailRecipientsViewModel
            {
                ItemCd = defectMail?.ITEMCD,
                ItemNm = defectMail?.ITEMNM,
                DefectClassPath = defectMail?.DefectClassPath,
                Recipients = recipients
            };

            return PartialView("_RecipientsPartial", viewModel);
        }

        // 수신자 입력행에 사내담당자ID를 입력했을 때 ITSM 쪽 TB_USER_INFO에서 이메일주소를 찾아 자동입력해주기 위한 조회.
        [HttpGet]
        public async Task<IActionResult> GetUserEmail(string userId)
        {
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Json(new { email = (string?)null });
            }

            var user = await _userService.GetUserByIdAsync(userId);
            return Json(new { email = user?.EmailAddr });
        }

        // 수신자 목록 모달에서 개별 수신자에게 SP_SEND_EMAIL_ERM으로 테스트 메일을 발송한다.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> SendTestMail(string mailAddr, string? itemCd, string? itemNm, string? defectClassPath)
        {
            if (string.IsNullOrWhiteSpace(mailAddr))
            {
                return Json(new { success = false, message = "메일주소가 없습니다." });
            }

            try
            {
                await _defectMailService.SendTestMailAsync(mailAddr, itemCd, itemNm, defectClassPath);
                return Json(new { success = true, message = $"{mailAddr} 로 테스트 메일을 발송했습니다." });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "발송 실패: " + ex.Message });
            }
        }

        public async Task<IActionResult> Create()
        {
            await SetFormOptionsAsync();
            return View(new DefectMailCreateModel());
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(DefectMailCreateModel model)
        {
            var recipients = model.Recipients?.Where(r => !string.IsNullOrWhiteSpace(r.MailAddr)).ToList()
                ?? new System.Collections.Generic.List<DefectMailAddrInput>();
            if (recipients.Count == 0)
            {
                ModelState.AddModelError(string.Empty, "수신자를 1명 이상 입력해야 합니다.");
            }

            if (!ModelState.IsValid)
            {
                await SetFormOptionsAsync();
                return View(model);
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";

            try
            {
                model.Recipients = recipients;
                await _defectMailService.CreateDefectMailAsync(model, userId);
                TempData["SuccessMessage"] = "불량메일발송 규칙이 등록되었습니다.";
                return RedirectToAction(nameof(Index));
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "등록 중 오류가 발생했습니다: " + ex.Message);
                await SetFormOptionsAsync();
                return View(model);
            }
        }

        public async Task<IActionResult> Edit(long id)
        {
            var defectMail = await _defectMailService.GetDefectMailByIdAsync(id);
            if (defectMail == null)
            {
                return NotFound();
            }

            var addrs = await _defectMailService.GetDefectMailAddrsAsync(id);

            var model = new DefectMailCreateModel
            {
                DefectMailId = defectMail.DEFECT_MAIL_ID,
                CorCd = defectMail.CORCD,
                BizCd = defectMail.BIZCD,
                ItemCd = defectMail.ITEMCD,
                DefectClassId = defectMail.DEFECT_CLASS_ID,
                UseFlag = defectMail.USE_FLAG ?? "Y",
                Recipients = addrs.Select(a => new DefectMailAddrInput { UserId = a.USER_ID, MailAddr = a.MAIL_ADDR }).ToList()
            };

            await SetFormOptionsAsync();
            return View("Create", model);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(DefectMailCreateModel model)
        {
            var recipients = model.Recipients?.Where(r => !string.IsNullOrWhiteSpace(r.MailAddr)).ToList()
                ?? new System.Collections.Generic.List<DefectMailAddrInput>();
            if (recipients.Count == 0)
            {
                ModelState.AddModelError(string.Empty, "수신자를 1명 이상 입력해야 합니다.");
            }

            if (!model.DefectMailId.HasValue)
            {
                return NotFound();
            }

            if (!ModelState.IsValid)
            {
                await SetFormOptionsAsync();
                return View("Create", model);
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";

            try
            {
                model.Recipients = recipients;
                var updated = await _defectMailService.UpdateDefectMailAsync(model, userId);
                if (!updated)
                {
                    return NotFound();
                }

                TempData["SuccessMessage"] = "불량메일발송 규칙이 수정되었습니다.";
                return RedirectToAction(nameof(Index));
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "수정 중 오류가 발생했습니다: " + ex.Message);
                await SetFormOptionsAsync();
                return View("Create", model);
            }
        }

        private async Task SetFormOptionsAsync()
        {
            var classOptions = await _defectMailService.GetDefectClassOptionsAsync();
            ViewBag.DefectClassOptions = classOptions.Select(o => new SelectListItem
            {
                Value = o.DEFECT_CLASS_ID.ToString(),
                Text = o.CLASS_PATH
            });

            var itemOptions = await _defectMailService.GetItemOptionsAsync();
            ViewBag.ItemOptions = itemOptions.Select(o => new SelectListItem
            {
                Value = o.ITEMCD,
                Text = $"[{o.ITEMCD}] {o.ITEMNM}"
            });
        }
    }
}
