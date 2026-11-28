using ClosedXML.Excel;
using CSR.Models.QMS;
using CSR.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Security.Claims;
using System.Threading.Tasks;

namespace CSR.Areas.QMS.Controllers
{
    [Area("QMS")]
    [Authorize]
    public class WarrantyClaimController : Controller
    {
        private readonly IWarrantyClaimService _warrantyClaimService;
        private readonly UserService _userService;
        private readonly BmsCryptoService _bmsCryptoService;

        public WarrantyClaimController(IWarrantyClaimService warrantyClaimService, UserService userService, BmsCryptoService bmsCryptoService)
        {
            _warrantyClaimService = warrantyClaimService;
            _userService = userService;
            _bmsCryptoService = bmsCryptoService;
        }

        public async Task<IActionResult> Index(
            int pageNumber = 1,
            int pageSize = 15,
            string? corCd = null,
            string? bizCd = null,
            string? csrsDiv = null,
            string? vinno = null,
            string? partNo = null,
            string? badType = null,
            string? repPartLoc = null,
            string? baseYm = null)
        {
            ViewData["CorCd"] = corCd;
            ViewData["BizCd"] = bizCd;
            ViewData["CsrsDiv"] = csrsDiv;
            ViewData["Vinno"] = vinno;
            ViewData["PartNo"] = partNo;
            ViewData["BadType"] = badType;
            ViewData["RepPartLoc"] = repPartLoc;
            ViewData["BaseYm"] = baseYm;

            var pagedResult = await _warrantyClaimService.GetWarrantyClaimsAsync(
                pageNumber, pageSize, corCd, bizCd, csrsDiv, vinno, partNo, badType, repPartLoc, baseYm);

            return View(pagedResult);
        }

        // 목록화면과 동일한 검색조건으로 전체(페이징 없이) 결과를 엑셀로 내려준다.
        public async Task<IActionResult> ExportToExcel(
            string? corCd = null,
            string? bizCd = null,
            string? csrsDiv = null,
            string? vinno = null,
            string? partNo = null,
            string? badType = null,
            string? repPartLoc = null,
            string? baseYm = null)
        {
            var claims = await _warrantyClaimService.GetWarrantyClaimsForExportAsync(
                corCd, bizCd, csrsDiv, vinno, partNo, badType, repPartLoc, baseYm);

            using var workbook = new XLWorkbook();
            var worksheet = workbook.Worksheets.Add("보증클레임");
            var currentRow = 1;

            string[] headers =
            {
                "No.", "Type", "차종", "Project Name", "품번", "대표품번", "부품명", "시스템",
                "현상코드", "현상명", "특이사항", "DTC 1", "DTC 2", "DTC 3",
                "생산일자", "생산월", "판매일", "판매월", "수리일", "수리월", "확정일", "확정월",
                "재고일수", "사용일수", "주행거리(Km)",
                "통합 RO No.", "R/O NO", "판매국가", "생산 법인", "품명 간소화", "차종간소화", "RO현상", "기준년월"
            };
            for (var i = 0; i < headers.Length; i++)
            {
                worksheet.Cell(currentRow, i + 1).Value = headers[i];
            }

            var headerRange = worksheet.Range(currentRow, 1, currentRow, headers.Length);
            headerRange.Style.Font.Bold = true;
            headerRange.Style.Fill.BackgroundColor = XLColor.LightGray;
            headerRange.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;

            // "OO월" 컬럼은 해당 날짜의 앞 7자리(yyyy-MM)를 뽑은 값이다.
            static string? MonthOf(DateTime? date) => date?.ToString("yyyy-MM");

            foreach (var claim in claims)
            {
                currentRow++;
                var col = 1;
                worksheet.Cell(currentRow, col++).Value = claim.CSRS_ID;
                worksheet.Cell(currentRow, col++).Value = claim.TYPE;
                worksheet.Cell(currentRow, col++).Value = claim.VINNO;
                worksheet.Cell(currentRow, col++).Value = claim.PROJECT_NAME;
                worksheet.Cell(currentRow, col++).Value = claim.PARTNO;
                worksheet.Cell(currentRow, col++).Value = claim.RPARTNO;
                worksheet.Cell(currentRow, col++).Value = claim.PARTNM;
                worksheet.Cell(currentRow, col++).Value = claim.SYSTEM;
                worksheet.Cell(currentRow, col++).Value = claim.BAD_TYPE;
                worksheet.Cell(currentRow, col++).Value = claim.RO_DESC;
                worksheet.Cell(currentRow, col++).Value = claim.NOTE;
                worksheet.Cell(currentRow, col++).Value = claim.DTC01;
                worksheet.Cell(currentRow, col++).Value = claim.DTC02;
                worksheet.Cell(currentRow, col++).Value = claim.DTC03;
                worksheet.Cell(currentRow, col++).Value = claim.PROD_DATE;
                worksheet.Cell(currentRow, col++).Value = MonthOf(claim.PROD_DATE);
                worksheet.Cell(currentRow, col++).Value = claim.SAL_DATE;
                worksheet.Cell(currentRow, col++).Value = MonthOf(claim.SAL_DATE);
                worksheet.Cell(currentRow, col++).Value = claim.REPAIR_DATE;
                worksheet.Cell(currentRow, col++).Value = MonthOf(claim.REPAIR_DATE);
                worksheet.Cell(currentRow, col++).Value = claim.REG_DATE;
                worksheet.Cell(currentRow, col++).Value = MonthOf(claim.REG_DATE);
                worksheet.Cell(currentRow, col++).Value = claim.USE_MON;
                worksheet.Cell(currentRow, col++).Value = claim.USAGE_DAYS;
                worksheet.Cell(currentRow, col++).Value = claim.MILE_KM;
                worksheet.Cell(currentRow, col++).Value = claim.RONO;
                worksheet.Cell(currentRow, col++).Value = claim.RONO_CODE;
                worksheet.Cell(currentRow, col++).Value = claim.REP_PART_LOC;
                worksheet.Cell(currentRow, col++).Value = claim.PROD_CORP;
                worksheet.Cell(currentRow, col++).Value = claim.RESERVE09;
                worksheet.Cell(currentRow, col++).Value = claim.RESERVE10;
                worksheet.Cell(currentRow, col++).Value = claim.RESERVE03;
                worksheet.Cell(currentRow, col++).Value = claim.BASE_YM;
            }

            worksheet.Columns().AdjustToContents();
            worksheet.Column(11).Width = 100; // 특이사항(NOTE)은 내용이 길어서 자동맞춤 대신 고정폭으로 시작

            using var stream = new MemoryStream();
            workbook.SaveAs(stream);
            var content = stream.ToArray();
            return File(content, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                $"12WM_36WM_보증클레임_{DateTime.Now:yyyyMMddHHmmss}.xlsx");
        }

        // GET: 12WM/36WM 엑셀 업로드 화면. csrsDiv로 어느 구분의 업로드인지 버튼에서부터 고정해서 들어온다.
        public IActionResult Upload(string csrsDiv)
        {
            if (csrsDiv != "12" && csrsDiv != "36")
            {
                return NotFound();
            }

            ViewBag.CsrsDiv = csrsDiv;
            return View(new List<WarrantyClaim>());
        }

        // POST: 엑셀 파싱 -> 미리보기만 (아직 DB에 저장하지 않음)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Upload(IFormFile file, string csrsDiv)
        {
            if (csrsDiv != "12" && csrsDiv != "36")
            {
                return NotFound();
            }

            ViewBag.CsrsDiv = csrsDiv;
            var claimList = new List<WarrantyClaim>();

            if (file == null || file.Length == 0)
            {
                ModelState.AddModelError("", "파일을 선택해주세요.");
                return View(claimList);
            }

            // CORCD/BIZCD는 엑셀 값이 아니라 업로드하는 로그인 사용자의 법인/사업장을 사용한다.
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";
            var currentUser = await _userService.GetUserByIdAsync(userId);

            try
            {
                byte[] content;
                using (var uploaded = new MemoryStream())
                {
                    await file.CopyToAsync(uploaded);
                    content = uploaded.ToArray();
                }

                // BMS 문서보안으로 암호화된 파일이면 복호화 (정상 xlsx 는 그대로)
                content = _bmsCryptoService.DecryptExcelIfNeeded(content, file.FileName);

                using var stream = new MemoryStream(content);
                using var workbook = new XLWorkbook(stream);
                var worksheet = workbook.Worksheet(1);
                var rows = worksheet.RangeUsed().RowsUsed().Skip(1); // 헤더 행 제외

                // 엑셀 다운로드(ExportToExcel)와 같은 33칸 형식 기준 컬럼 순서 (1-based):
                // 1 No.(무시), 2 TYPE, 3 VINNO, 4 PROJECT_NAME, 5 PARTNO, 6 RPARTNO, 7 PARTNM, 8 SYSTEM,
                // 9 BAD_TYPE, 10 RO_DESC, 11 NOTE, 12 DTC01, 13 DTC02, 14 DTC03,
                // 15 PROD_DATE, 16 생산월(무시), 17 SAL_DATE, 18 판매월(무시), 19 REPAIR_DATE, 20 수리월(무시),
                // 21 REG_DATE, 22 확정월(무시), 23 USE_MON, 24 USAGE_DAYS, 25 MILE_KM,
                // 26 RONO, 27 RONO_CODE, 28 REP_PART_LOC, 29 PROD_CORP, 30 RESERVE09, 31 RESERVE10, 32 RESERVE03, 33 BASE_YM
                // CORCD/BIZCD 는 엑셀에 없고 로그인 사용자 값을 사용한다.
                // ※ 12wm샘플데이터.tsv(31칸, 날짜 17~20 연속)와는 형식이 다르다.
                foreach (var row in rows)
                {
                    var claim = new WarrantyClaim
                    {
                        CSRS_DIV = csrsDiv, // 엑셀 값이 아니라 업로드 버튼에서 고정된 값을 사용
                        CORCD = currentUser?.CorCd,
                        BIZCD = currentUser?.BizCd,
                        TYPE = GetCellString(row.Cell(2)),
                        VINNO = GetCellString(row.Cell(3)),
                        PROJECT_NAME = GetCellString(row.Cell(4)),
                        PARTNO = GetCellString(row.Cell(5)),
                        RPARTNO = GetCellString(row.Cell(6)),
                        PARTNM = GetCellString(row.Cell(7)),
                        SYSTEM = GetCellString(row.Cell(8)),
                        BAD_TYPE = GetCellString(row.Cell(9)),
                        RO_DESC = GetCellString(row.Cell(10)),
                        NOTE = GetCellString(row.Cell(11), normalizeAt: false),
                        DTC01 = GetCellString(row.Cell(12)),
                        DTC02 = GetCellString(row.Cell(13)),
                        DTC03 = GetCellString(row.Cell(14)),
                        PROD_DATE = GetCellDate(row.Cell(15)),
                        SAL_DATE = GetCellDate(row.Cell(17)),
                        REPAIR_DATE = GetCellDate(row.Cell(19)),
                        REG_DATE = GetCellDate(row.Cell(21)),
                        USE_MON = GetCellLong(row.Cell(23)),
                        USAGE_DAYS = GetCellLong(row.Cell(24)),
                        MILE_KM = GetCellLong(row.Cell(25)),
                        RONO = GetCellString(row.Cell(26), normalizeAt: false),
                        RONO_CODE = GetCellString(row.Cell(27), normalizeAt: false),
                        REP_PART_LOC = GetCellString(row.Cell(28)),
                        PROD_CORP = GetCellString(row.Cell(29)),
                        RESERVE09 = GetCellString(row.Cell(30)),
                        RESERVE10 = GetCellString(row.Cell(31)),
                        RESERVE03 = GetCellString(row.Cell(32)),
                        BASE_YM = GetCellString(row.Cell(33))
                    };

                    if (!string.IsNullOrEmpty(claim.VINNO) || !string.IsNullOrEmpty(claim.RONO_CODE))
                    {
                        claimList.Add(claim);
                    }
                }
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "엑셀 파일을 읽는 중 오류가 발생했습니다: " + ex.Message);
            }

            return View(claimList);
        }

        // POST: 미리보기에서 확정한 목록을 실제로 저장 (AJAX)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> SaveUpload([FromBody] List<WarrantyClaim> items)
        {
            if (items == null || items.Count == 0)
            {
                return Json(new { success = false, message = "저장할 데이터가 없습니다." });
            }

            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "system";

            try
            {
                var saved = await _warrantyClaimService.CreateWarrantyClaimsAsync(items, userId);
                return Json(new { success = true, message = $"{saved}건이 등록되었습니다." });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "저장 중 오류가 발생했습니다: " + ex.Message });
            }
        }

        // "@"는 원본 데이터에서 빈 값을 나타내는 플레이스홀더라 공백으로 치환한다.
        // RONO처럼 식별자 구조 안에 "@"가 그대로 들어가야 하는 컬럼은 normalizeAt:false로 원본 그대로 둔다.
        private static string? GetCellString(IXLCell cell, bool normalizeAt = true)
        {
            var value = cell.GetValue<string>()?.Trim();
            if (string.IsNullOrEmpty(value)) return null;
            //if (normalizeAt && value == "@") return null;
            return value;
        }

        // 텍스트 셀 날짜를 읽을 때 허용하는 형식 (TSV/CSV를 붙여넣은 엑셀은 날짜가 텍스트로 들어오는 경우가 많다)
        private static readonly string[] DateFormats =
        {
            "yyyy-MM-dd", "yyyy.MM.dd", "yyyy/MM/dd", "yyyyMMdd",
            "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH:mm", "yyyy.MM.dd HH:mm:ss", "yyyy/MM/dd HH:mm:ss"
        };

        // ClosedXML 의 TryGetValue<DateTime> 은 날짜 셀/숫자(일련번호) 셀만 변환하고 텍스트 셀은 실패하므로,
        // 실패하면 셀 문자열을 DateFormats 로 한 번 더 파싱한다.
        private static DateTime? GetCellDate(IXLCell cell)
        {
            if (cell.TryGetValue(out DateTime value)) return value;

            var text = cell.GetValue<string>()?.Trim();
            if (string.IsNullOrEmpty(text) || text == "@") return null;

            return DateTime.TryParseExact(text, DateFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, out var parsed)
                ? parsed
                : (DateTime?)null;
        }

        private static long? GetCellLong(IXLCell cell)
        {
            if (cell.TryGetValue(out long value)) return value;
            var text = cell.GetValue<string>()?.Replace(",", "").Trim();
            return long.TryParse(text, out var parsed) ? parsed : (long?)null;
        }
    }
}
