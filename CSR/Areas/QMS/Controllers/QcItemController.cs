using CSR.Models.QMS;
using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using System.Linq;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class QcItemController : Controller
    {
        private readonly IQcItemService _qcItemService;

        public QcItemController(IQcItemService qcItemService)
        {
            _qcItemService = qcItemService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? bizCd = null,
            string? qcItemCd = null,
            string? qcItemName = null,
            string? qcProcType = null,
            string? qcItemType = null,
            string? qcBaseDiv = null,
            string? useFlag = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["BizCd"] = bizCd;
            ViewData["QcItemCd"] = qcItemCd;
            ViewData["QcItemName"] = qcItemName;
            ViewData["QcProcType"] = qcProcType;
            ViewData["QcItemType"] = qcItemType;
            ViewData["QcBaseDiv"] = qcBaseDiv;
            ViewData["UseFlag"] = useFlag;

            ViewBag.QcBaseDivs = QcItem.QcBaseDivLabels
                .Select(kv => new SelectListItem { Value = kv.Key, Text = kv.Value });

            var pagedResult = await _qcItemService.GetQcItemsAsync(pageNumber, pageSize, corCd, bizCd, qcItemCd, qcItemName, qcProcType, qcItemType, qcBaseDiv, useFlag);
            return View(pagedResult);
        }
    }
}
