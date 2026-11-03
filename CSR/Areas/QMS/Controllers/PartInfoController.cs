using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class PartInfoController : Controller
    {
        private readonly IPartInfoService _partInfoService;

        public PartInfoController(IPartInfoService partInfoService)
        {
            _partInfoService = partInfoService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? partNo = null,
            string? ePartNo = null,
            string? searchName = null,
            string? useYn = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["PartNo"] = partNo;
            ViewData["EPartNo"] = ePartNo;
            ViewData["SearchName"] = searchName;
            ViewData["UseYn"] = useYn;

            var pagedResult = await _partInfoService.GetPartInfosAsync(pageNumber, pageSize, corCd, partNo, ePartNo, searchName, useYn);
            return View(pagedResult);
        }
    }
}
