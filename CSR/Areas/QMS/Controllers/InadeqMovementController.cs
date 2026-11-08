using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class InadeqMovementController : Controller
    {
        private readonly IInadeqMovementService _inadeqMovementService;

        public InadeqMovementController(IInadeqMovementService inadeqMovementService)
        {
            _inadeqMovementService = inadeqMovementService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? bizCd = null,
            DateTime? measureDateFrom = null,
            DateTime? measureDateTo = null,
            string? partNo = null,
            string? vincd = null,
            string? vendCd = null,
            string? imputationDept = null,
            string? imputationType = null,
            string? yardNo = null,
            string? inadeqCd = null,
            string? proposalNo = null,
            string? measureType = null,
            string? inOutType = null)
        {
            // 날짜조건 없이 처음 들어오면 오늘 기준 D-5 ~ 오늘로 기본 필터링
            if (!measureDateFrom.HasValue && !measureDateTo.HasValue)
            {
                measureDateFrom = DateTime.Today.AddDays(-5);
                measureDateTo = DateTime.Today;
            }

            ViewData["CorCd"] = corCd;
            ViewData["BizCd"] = bizCd;
            ViewData["MeasureDateFrom"] = measureDateFrom?.ToString("yyyy-MM-dd");
            ViewData["MeasureDateTo"] = measureDateTo?.ToString("yyyy-MM-dd");
            ViewData["PartNo"] = partNo;
            ViewData["Vincd"] = vincd;
            ViewData["VendCd"] = vendCd;
            ViewData["ImputationDept"] = imputationDept;
            ViewData["ImputationType"] = imputationType;
            ViewData["YardNo"] = yardNo;
            ViewData["InadeqCd"] = inadeqCd;
            ViewData["ProposalNo"] = proposalNo;
            ViewData["MeasureType"] = measureType;
            ViewData["InOutType"] = inOutType;

            var pagedResult = await _inadeqMovementService.GetInadeqMovementsAsync(
                pageNumber, pageSize, corCd, bizCd, measureDateFrom, measureDateTo,
                partNo, vincd, vendCd, imputationDept, imputationType, yardNo,
                inadeqCd, proposalNo, measureType, inOutType);

            return View(pagedResult);
        }
    }
}
