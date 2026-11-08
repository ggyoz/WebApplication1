using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class InspectionEquipmentController : Controller
    {
        private readonly IInspectionEquipmentService _inspectionEquipmentService;

        public InspectionEquipmentController(IInspectionEquipmentService inspectionEquipmentService)
        {
            _inspectionEquipmentService = inspectionEquipmentService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? searchValue = null,
            string? gageType = null,
            string? useFlag = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["SearchValue"] = searchValue;
            ViewData["GageType"] = gageType;
            ViewData["UseFlag"] = useFlag;

            var pagedResult = await _inspectionEquipmentService.GetInspectionEquipmentsAsync(pageNumber, pageSize, corCd, searchValue, gageType, useFlag);
            return View(pagedResult);
        }
    }
}
