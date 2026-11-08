using CSR.Models.QMS;
using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class Zmmt0140Controller : Controller
    {
        private readonly IZmmt0140Service _zmmt0140Service;

        public Zmmt0140Controller(IZmmt0140Service zmmt0140Service)
        {
            _zmmt0140Service = zmmt0140Service;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? mesDoc = null,
            DateTime? ifDateFrom = null,
            DateTime? ifDateTo = null,
            string? bwart = null,
            string? budat = null,
            string? lgort = null,
            string? matnr = null,
            string? umlgo = null)
        {
            // 날짜조건 없이 처음 들어오면 오늘 기준 D-5 ~ 오늘로 기본 필터링
            if (!ifDateFrom.HasValue && !ifDateTo.HasValue)
            {
                ifDateFrom = DateTime.Today.AddDays(-5);
                ifDateTo = DateTime.Today;
            }

            ViewData["MesDoc"] = mesDoc;
            ViewData["IfDateFrom"] = ifDateFrom?.ToString("yyyy-MM-dd");
            ViewData["IfDateTo"] = ifDateTo?.ToString("yyyy-MM-dd");
            ViewData["Bwart"] = bwart;
            ViewData["Budat"] = budat;
            ViewData["Lgort"] = lgort;
            ViewData["Matnr"] = matnr;
            ViewData["Umlgo"] = umlgo;

            ViewBag.BwartOptions = Zmmt0140.BwartLabels
                .Select(kv => new SelectListItem { Value = kv.Key, Text = kv.Value });

            var pagedResult = await _zmmt0140Service.GetZmmt0140ListAsync(
                pageNumber, pageSize, mesDoc, ifDateFrom, ifDateTo, bwart, budat, lgort, matnr, umlgo);

            return View(pagedResult);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> CancelMove(string bukrs, string werks, string mesDoc, string ifDate, string ifTime, string bwart)
        {
            var newMesDoc = await _zmmt0140Service.CancelMoveAsync(bukrs, werks, mesDoc, ifDate, ifTime, bwart);
            if (newMesDoc == null)
            {
                return Json(new { success = false, message = "대상 데이터를 찾을 수 없습니다." });
            }

            return Json(new { success = true, message = $"취소 전표({newMesDoc})가 생성되었습니다.", newMesDoc });
        }
    }
}
