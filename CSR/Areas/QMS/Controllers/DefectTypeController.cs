using CSR.Models.QMS;
using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Security.Claims;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class DefectTypeController : Controller
    {
        private readonly IDefectTypeService _defectTypeService;

        public DefectTypeController(IDefectTypeService defectTypeService)
        {
            _defectTypeService = defectTypeService;
        }

        public async Task<IActionResult> Index(string? corCd = null, string? searchValue = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["SearchValue"] = searchValue;

            var tree = await _defectTypeService.GetDefectTypeTreeAsync(corCd, searchValue);
            return View(tree);
        }

        // parentId가 있으면 그 상위분류 밑에 추가하는 것으로 간주해 법인코드/레벨/상위분류를 자동으로 채운다.
        // parentId가 없으면 대분류(레벨1) 신규 등록.
        public async Task<IActionResult> Create(long? parentId = null, string? corCd = null)
        {
            var model = new DefectType { USE_FLAG = "Y" };

            if (parentId.HasValue)
            {
                var parent = await _defectTypeService.GetDefectTypeByIdAsync(parentId.Value);
                if (parent == null)
                {
                    return NotFound();
                }

                model.PARENT_CLASS_ID = parent.DEFECT_CLASS_ID;
                model.CORCD = parent.CORCD;
                model.DEFECT_CLASS_LEVEL = (int.Parse(parent.DEFECT_CLASS_LEVEL ?? "1") + 1).ToString();
                ViewBag.ParentName = parent.DEFECT_CLASS_NAME;
                ViewBag.ParentLevel = parent.DEFECT_CLASS_LEVEL;
            }
            else
            {
                model.DEFECT_CLASS_LEVEL = "1";
                model.CORCD = corCd;
            }

            return View(model);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(DefectType model)
        {
            if (string.IsNullOrWhiteSpace(model.CORCD))
            {
                ModelState.AddModelError(nameof(model.CORCD), "법인코드를 입력해주세요.");
            }
            if (string.IsNullOrWhiteSpace(model.DEFECT_CLASS_CD))
            {
                ModelState.AddModelError(nameof(model.DEFECT_CLASS_CD), "불량유형코드를 입력해주세요.");
            }
            if (string.IsNullOrWhiteSpace(model.DEFECT_CLASS_NAME))
            {
                ModelState.AddModelError(nameof(model.DEFECT_CLASS_NAME), "불량유형명을 입력해주세요.");
            }

            if (model.PARENT_CLASS_ID.HasValue)
            {
                var parent = await _defectTypeService.GetDefectTypeByIdAsync(model.PARENT_CLASS_ID.Value);
                if (parent == null)
                {
                    return NotFound();
                }
                ViewBag.ParentName = parent.DEFECT_CLASS_NAME;
                ViewBag.ParentLevel = parent.DEFECT_CLASS_LEVEL;
            }

            if (!ModelState.IsValid)
            {
                return View(model);
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";

            try
            {
                await _defectTypeService.CreateDefectTypeAsync(model, userId);
                TempData["SuccessMessage"] = "불량유형이 등록되었습니다.";
                return RedirectToAction(nameof(Index), new { corCd = model.CORCD });
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "등록 중 오류가 발생했습니다: " + ex.Message);
                return View(model);
            }
        }
    }
}
