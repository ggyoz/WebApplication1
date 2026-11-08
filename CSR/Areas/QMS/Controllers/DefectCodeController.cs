using ClosedXML.Excel;
using CSR.Models.QMS;
using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class DefectCodeController : Controller
    {
        private const string ExcelContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

        // 업로드 양식. 다운로드 파일도 앞 6개 컬럼이 같아서 내려받은 파일을 수정해 그대로 올릴 수 있다.
        private static readonly string[] UploadHeaders =
        {
            "법인코드", "불량코드", "불량명", "불량유형코드(소분류)", "검사유형코드", "RESERVE01"
        };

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

        // 목록화면과 동일한 검색조건으로 전체(페이징 없이) 결과를 엑셀로 내려준다.
        public async Task<IActionResult> ExportToExcel(
            string? corCd = null,
            string? searchValue = null,
            string? defectClassPath = null,
            string? inspectType = null,
            string? useFlag = null)
        {
            var items = await _defectCodeService.GetDefectCodesForExportAsync(corCd, searchValue, defectClassPath, inspectType, useFlag);

            string[] extraHeaders =
            {
                "불량유형(대 > 중 > 소)", "검사유형", "부문구분", "결함등급", "사용여부", "사용시작일", "사용종료일", "등록자", "등록일"
            };

            var rows = items.Select(item => new[]
            {
                item.CORCD, item.DEFECT_CD, item.DEFECT_NAME, item.DEFECT_CLASS_CD, item.INSPECT_TYPE, item.RESERVE01,
                item.DefectClassPath, item.InspectTypeName, item.SECTOR_DIV, item.C_CLASS, item.USE_FLAG,
                item.START_DATE?.ToString("yyyy-MM-dd"), item.END_DATE?.ToString("yyyy-MM-dd"),
                item.INPUT_USER_ID, item.INPUT_DATE?.ToString("yyyy-MM-dd")
            });

            return ExcelFile(UploadHeaders.Concat(extraHeaders).ToArray(), rows, $"불량코드_{DateTime.Now:yyyyMMddHHmmss}.xlsx");
        }

        public IActionResult DownloadTemplate()
        {
            return ExcelFile(UploadHeaders, Enumerable.Empty<string?[]>(), "불량코드_업로드양식.xlsx");
        }

        // 법인코드 같은 코드값이 숫자로 바뀌지 않도록 모두 문자열로 쓴다.
        private FileContentResult ExcelFile(string[] headers, IEnumerable<string?[]> rows, string fileName)
        {
            using var workbook = new XLWorkbook();
            var worksheet = workbook.Worksheets.Add("불량코드");

            for (var i = 0; i < headers.Length; i++)
            {
                worksheet.Cell(1, i + 1).Value = headers[i];
            }

            var headerRange = worksheet.Range(1, 1, 1, headers.Length);
            headerRange.Style.Font.Bold = true;
            headerRange.Style.Fill.BackgroundColor = XLColor.LightGray;
            headerRange.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;

            var currentRow = 1;
            foreach (var row in rows)
            {
                currentRow++;
                for (var i = 0; i < row.Length; i++)
                {
                    worksheet.Cell(currentRow, i + 1).Value = row[i] ?? string.Empty;
                }
            }

            worksheet.Columns().AdjustToContents();

            using var stream = new MemoryStream();
            workbook.SaveAs(stream);
            return File(stream.ToArray(), ExcelContentType, fileName);
        }

        // GET: 엑셀 업로드 화면
        public IActionResult Upload()
        {
            return View(new List<DefectCodeUploadRow>());
        }

        // POST: 엑셀 파싱 + 검증 -> 미리보기만 (아직 DB에 저장하지 않음)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Upload(IFormFile file)
        {
            var rows = new List<DefectCodeUploadRow>();

            if (file == null || file.Length == 0)
            {
                ModelState.AddModelError("", "파일을 선택해주세요.");
                return View(rows);
            }

            try
            {
                using var stream = new MemoryStream();
                await file.CopyToAsync(stream);
                using var workbook = new XLWorkbook(stream);
                var usedRows = workbook.Worksheet(1).RowsUsed().ToList();

                var headerRow = usedRows.FirstOrDefault();
                var isUploadFormat = headerRow != null
                    && UploadHeaders.Select((header, i) => GetCellString(headerRow.Cell(i + 1)) == header).All(matched => matched);

                if (!isUploadFormat)
                {
                    ModelState.AddModelError("", "엑셀 양식이 올바르지 않습니다. 첫 행의 컬럼명은 " + string.Join(", ", UploadHeaders) + " 순서여야 합니다.");
                    return View(rows);
                }

                foreach (var row in usedRows.Skip(1))
                {
                    var uploadRow = new DefectCodeUploadRow
                    {
                        RowNo = row.RowNumber(),
                        CORCD = GetCellString(row.Cell(1)),
                        DEFECT_CD = GetCellString(row.Cell(2)),
                        DEFECT_NAME = GetCellString(row.Cell(3)),
                        DEFECT_CLASS_CD = GetCellString(row.Cell(4)),
                        INSPECT_TYPE = GetCellString(row.Cell(5)),
                        RESERVE01 = GetCellString(row.Cell(6))
                    };

                    // 뒤쪽 조회용 컬럼에만 값이 있는 행은 업로드 대상이 아니다.
                    if (uploadRow.CORCD != null || uploadRow.DEFECT_CD != null || uploadRow.DEFECT_NAME != null
                        || uploadRow.DEFECT_CLASS_CD != null || uploadRow.INSPECT_TYPE != null || uploadRow.RESERVE01 != null)
                    {
                        rows.Add(uploadRow);
                    }
                }

                await _defectCodeService.ValidateUploadRowsAsync(rows);
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "엑셀 파일을 읽는 중 오류가 발생했습니다: " + ex.Message);
                rows.Clear();
            }

            return View(rows);
        }

        // POST: 미리보기에서 확정한 목록을 실제로 저장 (AJAX)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> SaveUpload([FromBody] List<DefectCodeUploadRow> items)
        {
            if (items == null || items.Count == 0)
            {
                return Json(new { success = false, message = "저장할 데이터가 없습니다." });
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";

            try
            {
                var saved = await _defectCodeService.CreateDefectCodesAsync(items, userId);
                if (saved == 0)
                {
                    return Json(new { success = false, message = "등록할 수 있는 데이터가 없습니다. 파일을 다시 불러와 확인해주세요." });
                }

                var skipped = items.Count - saved;
                var message = skipped > 0
                    ? $"{saved}건이 등록되었습니다. (미리보기 이후 오류가 확인된 {skipped}건 제외)"
                    : $"{saved}건이 등록되었습니다.";
                return Json(new { success = true, message });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "저장 중 오류가 발생했습니다: " + ex.Message });
            }
        }

        private static string? GetCellString(IXLCell cell)
        {
            var value = cell.GetValue<string>()?.Trim();
            return string.IsNullOrEmpty(value) ? null : value;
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
