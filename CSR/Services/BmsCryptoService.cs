using CSR.Services.Native;
using System.Runtime.InteropServices;

namespace CSR.Services.Native
{
    // BMS 네이티브 DLL(BMSCryptoCore_x64.dll) 함수 시그니처. 래퍼(BMSCryptoCoreLibrary.dll)에 선언된 것과 같다 (문자열 LPWStr, 반환 uint)
    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    internal delegate uint SetCryptoInfoFromFileW([MarshalAs(UnmanagedType.LPWStr)] string cfgPath);

    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    internal delegate uint EncStatusCheckOfFileW([MarshalAs(UnmanagedType.LPWStr)] string filePath);

    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    internal delegate uint BMSCrypto_DecryptFileW([MarshalAs(UnmanagedType.LPWStr)] string srcPath, [MarshalAs(UnmanagedType.LPWStr)] string dstPath);

    internal sealed record BmsNativeFunctions(
        SetCryptoInfoFromFileW SetCryptoInfo,
        EncStatusCheckOfFileW EncStatusCheck,
        BMSCrypto_DecryptFileW Decrypt);
}

namespace CSR.Services
{
    // BMS 문서보안(DRM)으로 암호화된 업로드 파일 복호화
    //
    // 동작
    //   - 정상 xlsx(zip, "PK\x03\x04" 로 시작)면 복호화하지 않고 그대로 돌려준다 → 암호화 안 된 파일은 기존과 똑같이 동작
    //   - 그 외에는 임시 파일로 저장 → BMS 네이티브 DLL 로 복호화 → 결과가 xlsx 인지 확인 후 돌려준다
    //   - BMS 함수의 반환 코드 의미(성공값, 암호화 여부 값)를 문서로 확인하지 못해서, 성공 판단은 반환 코드가 아니라
    //     "복호화 결과가 정상 xlsx 인가"로 한다. 반환 코드는 로그에만 남긴다.
    //
    // 네이티브 DLL 직접 호출
    //   lib\BMSCryptoCoreLibrary.dll(래퍼)은 32비트용 장식명("_SetCryptoInfoFromFileW@4")으로 함수를 찾기 때문에
    //   64비트 DLL(BMSCryptoCore_x64.dll, 장식 없는 "SetCryptoInfoFromFileW")에서는 함수를 찾지 못한다.
    //   그래서 래퍼를 쓰지 않고 같은 시그니처(문자열 LPWStr, 반환 uint)로 네이티브 DLL 을 직접 부른다.
    //
    // 설정 (appsettings BmsCrypto, 상대경로면 ContentRoot 기준)
    //   NativeDllPath : BMS 네이티브 DLL 경로 (lib\BMSCryptoCore_x64.dll)
    //   CfgPath       : Lib_CryptoInfo.cfg 경로
    public class BmsCryptoService
    {
        // 네이티브 DLL 은 프로세스에서 한 번만 로드해서 계속 쓴다. 동시 호출에 안전한지 알 수 없으므로 호출은 한 번에 하나씩.
        // (델리게이트/레코드 같은 보조 타입은 CSR.Services.Native 네임스페이스에 둔다.
        //  Program.cs 의 서비스 자동등록이 CSR.Services 네임스페이스의 모든 클래스(중첩 타입 포함)를 등록하기 때문)
        private static readonly object NativeLock = new();
        private static BmsNativeFunctions? _native;

        private readonly string? _nativeDllPath;
        private readonly string? _cfgPath;
        private readonly ILogger<BmsCryptoService> _logger;

        public BmsCryptoService(IConfiguration configuration, IWebHostEnvironment env, ILogger<BmsCryptoService> logger)
        {
            _logger = logger;
            _nativeDllPath = ResolvePath(configuration["BmsCrypto:NativeDllPath"], env.ContentRootPath);
            _cfgPath = ResolvePath(configuration["BmsCrypto:CfgPath"], env.ContentRootPath);
        }

        // 엑셀(xlsx) 내용이 암호화돼 있으면 복호화해서, 아니면 그대로 돌려준다
        public byte[] DecryptExcelIfNeeded(byte[] content, string? fileName)
        {
            if (IsZip(content))
            {
                return content; // 암호화되지 않은 정상 xlsx
            }

            if (string.IsNullOrEmpty(_nativeDllPath) || !File.Exists(_nativeDllPath))
                throw new InvalidOperationException("암호화된 파일로 보이지만 복호화 모듈(BMS 네이티브 DLL)이 설정되지 않았습니다. 관리자에게 문의하세요.");
            if (string.IsNullOrEmpty(_cfgPath) || !File.Exists(_cfgPath))
                throw new InvalidOperationException("복호화 설정 파일(Lib_CryptoInfo.cfg)을 찾을 수 없습니다. 관리자에게 문의하세요.");

            var ext = Path.GetExtension(fileName);
            if (string.IsNullOrEmpty(ext)) ext = ".xlsx";
            var tempDir = Path.Combine(Path.GetTempPath(), "csr-bms");
            Directory.CreateDirectory(tempDir);
            var srcPath = Path.Combine(tempDir, $"{Guid.NewGuid()}{ext}");
            var dstPath = Path.Combine(tempDir, $"{Guid.NewGuid()}{ext}");

            try
            {
                File.WriteAllBytes(srcPath, content);
                DecryptFile(srcPath, dstPath);

                if (!File.Exists(dstPath))
                    throw new InvalidOperationException("파일 복호화에 실패했습니다. (복호화 결과 파일 없음)");

                var decrypted = File.ReadAllBytes(dstPath);
                if (!IsZip(decrypted))
                    throw new InvalidOperationException("파일 복호화에 실패했거나 엑셀(xlsx) 파일이 아닙니다.");

                return decrypted;
            }
            finally
            {
                TryDelete(srcPath);
                TryDelete(dstPath);
            }
        }

        private void DecryptFile(string srcPath, string dstPath)
        {
            lock (NativeLock)
            {
                var native = _native ??= LoadNative(_nativeDllPath!);

                var infoResult = native.SetCryptoInfo(_cfgPath!);
                var statusResult = native.EncStatusCheck(srcPath);
                var decryptResult = native.Decrypt(srcPath, dstPath);

                _logger.LogInformation("BMS 복호화 호출 결과 SetCryptoInfoFromFileW={Info}, EncStatusCheckOfFileW={Status}, BMSCrypto_DecryptFileW={Decrypt}",
                    infoResult, statusResult, decryptResult);
            }
        }

        private static BmsNativeFunctions LoadNative(string dllPath)
        {
            IntPtr handle;
            try
            {
                handle = NativeLibrary.Load(dllPath);
            }
            catch (Exception ex)
            {
                throw new InvalidOperationException(
                    "복호화 모듈(BMS 네이티브 DLL)을 불러오지 못했습니다." +
                    (Environment.Is64BitProcess ? "" : " 64비트 DLL은 32비트로 실행 중인 서버에서는 불러올 수 없습니다."), ex);
            }

            T Get<T>(string name) where T : Delegate
            {
                if (!NativeLibrary.TryGetExport(handle, name, out var address))
                    throw new InvalidOperationException($"복호화 모듈에서 {name} 함수를 찾을 수 없습니다.");
                return Marshal.GetDelegateForFunctionPointer<T>(address);
            }

            return new BmsNativeFunctions(
                Get<SetCryptoInfoFromFileW>("SetCryptoInfoFromFileW"),
                Get<EncStatusCheckOfFileW>("EncStatusCheckOfFileW"),
                Get<BMSCrypto_DecryptFileW>("BMSCrypto_DecryptFileW"));
        }

        // xlsx/zip 시그니처 "PK\x03\x04"
        private static bool IsZip(byte[] content) =>
            content.Length >= 4 && content[0] == 0x50 && content[1] == 0x4B && content[2] == 0x03 && content[3] == 0x04;

        private static string? ResolvePath(string? configured, string contentRoot)
        {
            if (string.IsNullOrWhiteSpace(configured)) return null;
            return Path.GetFullPath(Path.IsPathRooted(configured) ? configured : Path.Combine(contentRoot, configured));
        }

        private void TryDelete(string path)
        {
            try { if (File.Exists(path)) File.Delete(path); }
            catch (Exception ex) { _logger.LogWarning(ex, "복호화 임시 파일 삭제 실패: {Path}", path); }
        }
    }
}
