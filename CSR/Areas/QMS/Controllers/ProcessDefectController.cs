using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class ProcessDefectController : Controller
    {
        private readonly IProcessDefectService _processDefectService;

        public ProcessDefectController(IProcessDefectService processDefectService)
        {
            _processDefectService = processDefectService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? bizCd = null,
            DateTime? defectDateFrom = null,
            DateTime? defectDateTo = null,
            string? defectNo = null,
            string? partNo = null,
            string? defectPartNo = null,
            string? lineCd = null,
            string? defectDept = null,
            string? vincd = null)
        {
            // 날짜조건 없이 처음 들어오면 오늘 기준 D-5 ~ 오늘로 기본 필터링
            if (!defectDateFrom.HasValue && !defectDateTo.HasValue)
            {
                defectDateFrom = DateTime.Today.AddDays(-5);
                defectDateTo = DateTime.Today;
            }

            ViewData["CorCd"] = corCd;
            ViewData["BizCd"] = bizCd;
            ViewData["DefectDateFrom"] = defectDateFrom?.ToString("yyyy-MM-dd");
            ViewData["DefectDateTo"] = defectDateTo?.ToString("yyyy-MM-dd");
            ViewData["DefectNo"] = defectNo;
            ViewData["PartNo"] = partNo;
            ViewData["DefectPartNo"] = defectPartNo;
            ViewData["LineCd"] = lineCd;
            ViewData["DefectDept"] = defectDept;
            ViewData["Vincd"] = vincd;

            var pagedResult = await _processDefectService.GetProcessDefectsAsync(
                pageNumber, pageSize, corCd, bizCd, defectDateFrom, defectDateTo,
                defectNo, partNo, defectPartNo, lineCd, defectDept, vincd);

            return View(pagedResult);
        }
    }
}
