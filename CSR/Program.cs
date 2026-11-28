using Supabase;
using Oracle.ManagedDataAccess.Client;
using System.Data;
using System.Linq;
using System.Reflection;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System;
using System.Text;
using FluentValidation;
using FluentValidation.AspNetCore;
using CSR.Data;
using CSR.Models;
using Microsoft.AspNetCore.Mvc.Authorization;
using Microsoft.AspNetCore.RateLimiting;
using System.Threading.RateLimiting;
using CSR.Authorization;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.Extensions.FileProviders;

var builder = WebApplication.CreateBuilder(args);

// Dapper bool<->number(1/0) 타입 핸들러 등록
Dapper.SqlMapper.AddTypeHandler(new BooleanNumericTypeHandler());

// Add services to the container.
// 다국어 서비스 등록
builder.Services.AddLocalization(options => options.ResourcesPath = "Resources");

// 인증 서비스 등록
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.LoginPath = "/Account/Login";
        options.LogoutPath = "/Account/Logout";
        options.ExpireTimeSpan = TimeSpan.FromDays(1);
        options.SlidingExpiration = true;
    })
    // 외부 프로젝트(Next.js 서버)용 API 인증. 기본 스킴은 쿠키 그대로이고,
    // [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]를 붙인 API에서만 사용한다.
    .AddJwtBearer(options =>
    {
        // 서명 키는 Git에 올라가지 않도록 appsettings.json이 아닌 User Secrets(개발) / 환경변수 Jwt__Key(운영)에 둔다.
        var jwtKey = builder.Configuration["Jwt:Key"];
        if (string.IsNullOrEmpty(jwtKey) || Encoding.UTF8.GetByteCount(jwtKey) < 32)
        {
            throw new InvalidOperationException("Jwt:Key가 설정되지 않았거나 32byte 미만입니다. User Secrets 또는 환경변수 Jwt__Key를 확인해주세요.");
        }

        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidateAudience = true,
            ValidAudience = builder.Configuration["Jwt:Audience"],
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromMinutes(1)
        };
    });


# region 권한 설정
// 권한 정책 정의
builder.Services.AddAuthorization(options =>
{
    options.AddPolicy("RequireTeamLeaderOrHigher", policy => 
        policy.RequireRole("R2", "R3", "R4"));

    options.AddPolicy("RequireManagerOrHigher", policy => 
        policy.RequireRole("R3", "R4"));

    options.AddPolicy("RequireSuperAdmin", policy => 
        policy.RequireRole("R4"));
});

// 사용자 정의 권한 부여 핸들러를 서비스로 등록합니다.
builder.Services.AddSingleton<IAuthorizationHandler, SameTeamReqAuthorizationHandler>();
# endregion

builder.Services.AddControllersWithViews(options =>
{
    options.Filters.Add(new AuthorizeFilter());
})
    .AddViewLocalization()                                              // 뷰에서 다국어를 지원하도록 설정
    .AddDataAnnotationsLocalization();                                  // 데이터 유효성 검사 메시지에서 다국어를 지원하도록 설정

// 외부 API Swagger 문서 (/swagger)
// [ApiExplorerSettings(GroupName = "external")]가 붙은 컨트롤러만 문서에 포함한다 (내부 화면용 API는 제외).
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("external", new Microsoft.OpenApi.Models.OpenApiInfo
    {
        Title = "CSR 외부 API",
        Version = "v1",
        Description = "외부 프로젝트(Next.js 서버)용 API. 먼저 /api/AccountApi/login 으로 토큰을 받은 뒤 우측 상단 Authorize에 입력한다."
    });

    options.DocInclusionPredicate((docName, apiDescription) => apiDescription.GroupName == docName);

    options.IncludeXmlComments(Path.Combine(AppContext.BaseDirectory, $"{Assembly.GetExecutingAssembly().GetName().Name}.xml"));

    options.AddSecurityDefinition("Bearer", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        Description = "로그인 응답의 token 값만 입력 (Bearer 접두어 없이)"
    });

    options.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

// 데이터 보호 서비스 추가 (앱 재시작 시 기존 쿠키 유지)
// builder.Services.AddDataProtection()
//     .PersistKeysToFileSystem(new DirectoryInfo(Path.Combine(builder.Environment.ContentRootPath, "Keys")));

// FluentValidation 등록
// builder.Services.AddFluentValidationAutoValidation();                // 비동기 검증을 위해 자동 유효성 검사는 비활성화
builder.Services.AddValidatorsFromAssemblyContaining<Program>();

# region Supabase 클라이언트 등록
var supabaseUrl = builder.Configuration["Supabase:Url"];
var supabaseKey = builder.Configuration["Supabase:AnonKey"];

if (!string.IsNullOrEmpty(supabaseUrl) && !string.IsNullOrEmpty(supabaseKey))
{
    builder.Services.AddSingleton(provider =>
    {
        var client = new Supabase.Client(supabaseUrl, supabaseKey, new SupabaseOptions
        {
            AutoRefreshToken = true,
            AutoConnectRealtime = false
        });
        
        if (builder.Environment.IsDevelopment())
        {
            Console.WriteLine($"✅ Supabase 클라이언트 생성 완료: {supabaseUrl}");
            Console.WriteLine("📊 DB 쿼리 로그가 활성화되었습니다. (appsettings.json의 로깅 설정 확인)");
        }
        
        return client;
    });

}
else
{
    // 개발 환경에서 Supabase 설정이 없을 때 경고만 출력
    if (builder.Environment.IsDevelopment())
    {
        Console.WriteLine("⚠️  경고: Supabase 설정이 없습니다. appsettings.json에 Supabase URL과 AnonKey를 설정해주세요.");
    }
}
# endregion 

# region Oracle 클라이언트 등록
// Oracle DB 연결을 위한 IDbConnection 등록
builder.Services.AddScoped<IDbConnection>(sp =>
{
    var configuration = sp.GetRequiredService<IConfiguration>();
    var connectionString = configuration.GetConnectionString("OracleConnection");

    if (string.IsNullOrEmpty(connectionString))
    {
        throw new InvalidOperationException("OracleConnection 연결 문자열이 설정되지 않았습니다. appsettings.json을 확인해주세요.");
    }
    
    var connection = new OracleConnection(connectionString);
    connection.Open();
    return connection;
});

// SYSADM 계정으로 같은 오라클(SYERP)에 접속하는 두번째 커넥션.
// 기본 IDbConnection(ITSM 계정)과 구분하기 위해 키드 서비스로 등록.
// 사용처: [FromKeyedServices("SysAdm")] IDbConnection sysAdmConnection 형태로 생성자에 주입
builder.Services.AddKeyedScoped<IDbConnection>("SysAdm", (sp, key) =>
{
    var configuration = sp.GetRequiredService<IConfiguration>();
    var connectionString = configuration.GetConnectionString("SysAdmConnection");

    if (string.IsNullOrEmpty(connectionString))
    {
        throw new InvalidOperationException("SysAdmConnection 연결 문자열이 설정되지 않았습니다. appsettings.json을 확인해주세요.");
    }

    var connection = new OracleConnection(connectionString);
    connection.Open();
    return connection;
});
# endregion



# region 서비스 자동등록 

// CSR.Services 네임스페이스의 모든 서비스를 자동으로 등록합니다.

var serviceTypes = typeof(Program).Assembly.GetTypes()
                    .Where(t => t.IsClass && !t.IsAbstract && t.Namespace == "CSR.Services");



foreach (var type in serviceTypes)
{
    // 'I' + 클래스 이름 규칙을 따르는 인터페이스를 찾습니다.
    var serviceInterface = type.GetInterfaces().FirstOrDefault(i => i.Name == "I" + type.Name);

    if (serviceInterface != null)
    {
        // 매칭되는 인터페이스가 있으면, <인터페이스, 구현체>로 등록합니다.
        builder.Services.AddScoped(serviceInterface, type);
    }
    else
    {
        // 매칭되는 인터페이스가 없으면, 클래스 자체를 등록합니다. (예: UserService)
        builder.Services.AddScoped(type);
    }
}

# endregion

# region 다국어 설정
// 다국어 옵션 설정
builder.Services.Configure<RequestLocalizationOptions>(options =>
{

    var supportedCultures = new[] { "ko-KR", "en-US", "vi-VN" };
    // var supportedCultures = new[] { "ko-KR", "en-US", "hi-IN", "zh-CN" };
    options.SetDefaultCulture(supportedCultures[0]); // ko-KR
    options.AddSupportedCultures(supportedCultures);
    options.AddSupportedUICultures(supportedCultures);
});

# endregion

builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped(sp => sp.GetRequiredService<IHttpContextAccessor>().HttpContext);

// 세션 서비스 등록
builder.Services.AddDistributedMemoryCache();

// Email 설정 등록
builder.Services.Configure<EmailSettings>(builder.Configuration.GetSection("EmailSettings"));

builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromDays(1);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

// Rate Limiter 서비스 등록 (imageUploadPolicy 정책)
builder.Services.AddRateLimiter(options =>
{

    // options.AddPolicy("imageUploadPolicy", context =>
    // {
    //     var ip = context.Connection.RemoteIpAddress?.ToString() ?? "unknown";
    //     return RateLimitPartition.GetFixedWindowLimiter(ip, _ =>
    //         new FixedWindowRateLimiterOptions
    //         {                
    //             PermitLimit = 2,
    //             Window = TimeSpan.FromMinutes(1),
    //             QueueProcessingOrder = QueueProcessingOrder.OldestFirst,
    //             QueueLimit = 0
    //         });
    // });

    
    options.AddFixedWindowLimiter(policyName: "imageUploadPolicy", opt =>
    {
        opt.PermitLimit = 2; // 테스트를 위해 2개로 제한
        opt.Window = TimeSpan.FromMinutes(1);
        opt.QueueProcessingOrder = QueueProcessingOrder.OldestFirst;
        opt.QueueLimit = 0; // 대기열 없이 즉시 거부
    });

    // 요청이 거부되었을 때의 응답을 설정
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.OnRejected = (context, token) =>
    {
        context.HttpContext.Response.WriteAsync("Too many requests. Please try again later.", cancellationToken: token);
        return new ValueTask();
    };
});

var app = builder.Build();

// Configure the HTTP request pipeline.

if(app.Environment.IsDevelopment()){

     app.UseDeveloperExceptionPage();

     // Swagger는 개발 환경에서만 노출한다.
     app.UseSwagger();
     app.UseSwaggerUI(options =>
     {
         options.SwaggerEndpoint("/swagger/external/swagger.json", "CSR 외부 API v1");
     });

} else {
    app.UseExceptionHandler("/Home/Error");
    // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

// Serve files from ContentRootPath based upload directory
var imageUploadPath = builder.Configuration["ImageUploadPath"];

if (!string.IsNullOrEmpty(imageUploadPath))
{
    app.UseStaticFiles(new StaticFileOptions
    {
        FileProvider = new PhysicalFileProvider(
            Path.Combine(imageUploadPath == "ITSM" ? "D:\\" : builder.Environment.ContentRootPath, imageUploadPath)),
        RequestPath = "/" + imageUploadPath
    });
}                           


app.UseRequestLocalization(); // 요청 파이프라인에 미들웨어 추가

app.UseRateLimiter(); // Rate Limiter 미들웨어 추가

app.UseRouting();

app.UseSession(); // 세션 미들웨어 추가

app.UseAuthentication(); // 인증 미들웨어 추가
app.UseAuthorization();

app.MapControllerRoute(
    name: "areas",
    pattern: "{area:exists}/{controller=Home}/{action=Index}/{id?}");

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();