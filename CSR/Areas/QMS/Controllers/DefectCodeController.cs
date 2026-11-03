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
    public class DefectCodeController : Controller
    {
        private readonly IDefectCodeService _defectCodeService;

        public DefectCodeController(IDefectCodeService defectCodeService)
        {
            _defectCodeService = defectCodeService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? searchValue = null,
            string? defectClassPath = null,
            string? inspectType = null,
            string? useFlag = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["SearchValue"] = searchValue;
            ViewData["DefectClassPath"] = defectClassPath;
            ViewData["InspectType"] = inspectType;
            ViewData["UseFlag"] = useFlag;

            ViewBag.InspectTypes = DefectCode.InspectTypeLabels
                .Select(kv => new SelectListItem { Value = kv.Key, Text = kv.Value });

            var pagedResult = await _defectCodeService.GetDefectCodesAsync(pageNumber, pageSize, corCd, searchValue, defectClassPath, inspectType, useFlag);
            return View(pagedResult);
        }

        public async Task<IActionResult> Create()
        {
            await SetFormOptionsAsync();
            return View(new DefectCode { USE_FLAG = "Y" });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(DefectCode model)
        {
            if (string.IsNullOrWhiteSpace(model.CORCD))
            {
                ModelState.AddModelError(nameof(model.CORCD), "법인코드를 입력해주세요.");
            }
            if (string.IsNullOrWhiteSpace(model.DEFECT_CD))
            {
                ModelState.AddModelError(nameof(model.DEFECT_CD), "불량코드를 입력해주세요.");
            }
            if (string.IsNullOrWhiteSpace(model.DEFECT_NAME))
            {
                ModelState.AddModelError(nameof(model.DEFECT_NAME), "불량명을 입력해주세요.");
            }

            if (!ModelState.IsValid)
            {
                await SetFormOptionsAsync();
                return View(model);
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";

            try
            {
                await _defectCodeService.CreateDefectCodeAsync(model, userId);
                TempData["SuccessMessage"] = "불량코드가 등록되었습니다.";
                return RedirectToAction(nameof(Index));
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "등록 중 오류가 발생했습니다: " + ex.Message);
                await SetFormOptionsAsync();
                return View(model);
            }
        }

        private async Task SetFormOptionsAsync()
        {
            ViewBag.InspectTypes = DefectCode.InspectTypeLabels
                .Select(kv => new SelectListItem { Value = kv.Key, Text = kv.Value });

            var classOptions = await _defectCodeService.GetDefectClassOptionsAsync();
            ViewBag.DefectClassOptions = classOptions.Select(o => new SelectListItem
            {
                Value = o.DEFECT_CLASS_ID.ToString(),
                Text = $"[{o.CORCD}] {o.CLASS_PATH}"
            });
        }
    }
}
