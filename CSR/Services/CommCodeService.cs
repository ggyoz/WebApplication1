using Dapper;
using CSR.Models;
using System.Data;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Newtonsoft.Json;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace CSR.Services
{
    public interface ICommCodeService
    {
        Task<List<CommCode>> GetCommCodeTreeAsync();
        Task<CommCode?> GetCommCodeByIdAsync(int id);
        Task<int> CreateCommCodeAsync(CommCode commCode);
        Task UpdateCommCodeAsync(CommCode commCode);
        Task<List<CommCode>> GetAllCommCodesAsync();
        Task<IEnumerable<SelectListItem>> GetNoticeTypeSelectListAsync();        
        Task<IEnumerable<SelectListItem>> GetSelectListByPCodeAsync(int pid);
        Task<IEnumerable<SelectListItem>> GetSelectListByPCodeAllAsync(int pid);
        Task<IEnumerable<SelectListItem>> GetSelectListByGroupNameAsync(string groupName);
        Task<string?> GetCodeNameByGroupAndCodeAsync(string groupName, string? code);
        Task<Dictionary<string, List<CommCode>>> GetResponsibilitiesAsync();
        Task<CommCode?> GetLastChildCodeAsync(int parentId);
    }

    public class CommCodeService : ICommCodeService
    {
        private readonly IDbConnection _dbConnection;

        public CommCodeService(IDbConnection connection)
        {
            _dbConnection = connection;
        }

        public async Task<List<CommCode>> GetAllCommCodesAsync()
        {
            const string sql = "SELECT * FROM TB_COMM_CODE ORDER BY PARENTID, SORTORDER";
            var result = await _dbConnection.QueryAsync<CommCode>(sql);
            return result.ToList();
        }

        public async Task<List<CommCode>> GetCommCodeTreeAsync()
        {
            var allCodes = await GetAllCommCodesAsync();
            var codeDict = allCodes.ToDictionary(c => c.CODEID);
            var rootCodes = new List<CommCode>();

            foreach (var code in allCodes)
            {
                if (code.PARENTID == 0 || !codeDict.ContainsKey(code.PARENTID))
                {
                    rootCodes.Add(code);
                }
                else
                {
                    if (codeDict.TryGetValue(code.PARENTID, out var parent))
                    {
                        parent.Children ??= new List<CommCode>();
                        parent.Children.Add(code);
                        code.Parent = parent;
                    }
                }
            }
            
            foreach(var code in allCodes.Where(c => c.Children != null))
            {
                code.Children = code.Children!.OrderBy(c => c.SORTORDER).ToList();
            }

            return rootCodes.OrderBy(c => c.SORTORDER).ToList();
        }

        public async Task<CommCode?> GetCommCodeByIdAsync(int id)
        {
            const string sql = "SELECT * FROM TB_COMM_CODE WHERE CODEID = :Id";
            return await _dbConnection.QueryFirstOrDefaultAsync<CommCode>(sql, new { Id = id });
        }

        public async Task<int> CreateCommCodeAsync(CommCode commCode)
        {
            var sql = @"
                INSERT INTO TB_COMM_CODE (
                    CODEID, PARENTID, CODENM, CODE, SORTORDER, NOTE, USEYN, REG_USERID, REG_DATE
                ) VALUES (
                   SEQ_COMM_CODE.NEXTVAL, :PARENTID, :CODENM, :CODE, :SORTORDER, :NOTE, :USEYN, :REG_USERID, SYSDATE
                ) RETURNING CODEID INTO :NewCodeId";

            var parameters = new DynamicParameters(commCode);
            parameters.Add("NewCodeId", dbType: DbType.Int32, direction: ParameterDirection.Output);

            await _dbConnection.ExecuteAsync(sql, parameters);

            // --- 쿼리디버깅코드 ---
            // Console.WriteLine("Executing CreateUserAsync Query:");
            // Console.WriteLine(sql);
            // Console.WriteLine("Parameters: " + JsonConvert.SerializeObject(commCode, Formatting.Indented));            
            
            return parameters.Get<int>("NewCodeId");
        }

        public async Task UpdateCommCodeAsync(CommCode commCode)
        {
            var sql = @"
                UPDATE TB_COMM_CODE SET
                    PARENTID = :PARENTID,
                    CODENM = :CODENM,
                    CODE = :CODE,
                    SORTORDER = :SORTORDER,
                    NOTE = :NOTE,
                    USEYN = :USEYN,
                    UPDATE_USERID = :UPDATE_USERID,
                    UPDATE_DATE = SYSDATE
                WHERE CODEID = :CODEID";
            await _dbConnection.ExecuteAsync(sql, commCode);
        }

        // New method implementation
        public async Task<IEnumerable<SelectListItem>> GetNoticeTypeSelectListAsync()
        {
            return await GetSelectListByPCodeAsync(54);
        }

        public async Task<IEnumerable<SelectListItem>> GetSelectListByPCodeAsync(int pid)
        {
            var allCodes = await GetAllCommCodesAsync();
            var query = allCodes.Where(c => c.PARENTID == pid && c.USEYN == "Y");

            // 제외할 진행상태 목록 // 63 반려, 66 담당자변경, 67 일정변경, 68 종결, 82 삭제
            var excludeIds = new[] { 66, 68, 63, 67, 82 };

            if( pid == 61){
                query = query.Where(c => !excludeIds.Contains(c.CODEID) );
            }

            return query.OrderBy(c => c.SORTORDER)
                        .Select(c => new SelectListItem
                        {
                            Value = c.CODEID.ToString(),
                            Text = c.CODENM
                        });            
        }

        public async Task<IEnumerable<SelectListItem>> GetSelectListByPCodeAllAsync(int pid)
        {
            var allCodes = await GetAllCommCodesAsync();
            var query = allCodes.Where(c => c.PARENTID == pid && c.USEYN == "Y");

            return query.OrderBy(c => c.SORTORDER)
                        .Select(c => new SelectListItem
                        {
                            Value = c.CODEID.ToString(),
                            Text = c.CODENM
                        });            
        }
        
        public async Task<Dictionary<string, List<CommCode>>> GetResponsibilitiesAsync()
        {
            var parentIds = new List<int> { 20, 21, 22 };
            var allCodes = await GetAllCommCodesAsync();
            var responsibilities = new Dictionary<string, List<CommCode>>();

            var parents = allCodes.Where(c => parentIds.Contains(c.CODEID)).ToList();

            foreach (var parent in parents)
            {
                var children = allCodes.Where(c => c.PARENTID == parent.CODEID && c.USEYN == "Y").OrderBy(c => c.SORTORDER).ToList();
                if (!string.IsNullOrEmpty(parent.CODENM))
                {
                    responsibilities[parent.CODENM] = children;
                }
            }

            return responsibilities;
        }

        // 공정문제점 메뉴처럼 SEQ_COMM_CODE 채번(CODEID)이 아닌 안정적인 CODE 문자열을
        // 값으로 사용하는 화면을 위한 조회. 그룹명(최상위 CODENM)으로 자식 코드 목록을 찾는다.
        public async Task<IEnumerable<SelectListItem>> GetSelectListByGroupNameAsync(string groupName)
        {
            var allCodes = await GetAllCommCodesAsync();
            var parent = allCodes.FirstOrDefault(c => c.PARENTID == 0 && c.CODENM == groupName);
            if (parent == null)
            {
                return Enumerable.Empty<SelectListItem>();
            }

            return allCodes.Where(c => c.PARENTID == parent.CODEID && c.USEYN == "Y")
                        .OrderBy(c => c.SORTORDER)
                        .Select(c => new SelectListItem
                        {
                            Value = c.CODE,
                            Text = c.CODENM
                        });
        }

        // CODE 값으로 저장된 컬럼(예: TB_ISSUE_INFO.PROC_STATUS)을 화면에 표시할 이름으로 변환
        public async Task<string?> GetCodeNameByGroupAndCodeAsync(string groupName, string? code)
        {
            if (string.IsNullOrEmpty(code))
            {
                return null;
            }

            var allCodes = await GetAllCommCodesAsync();
            var parent = allCodes.FirstOrDefault(c => c.PARENTID == 0 && c.CODENM == groupName);
            if (parent == null)
            {
                return null;
            }

            return allCodes.FirstOrDefault(c => c.PARENTID == parent.CODEID && c.CODE == code)?.CODENM;
        }

        public async Task<CommCode?> GetLastChildCodeAsync(int parentId){

            var sql = @" SELECT max(SORTORDER) as SORTORDER, MAX(CODE) as CODE FROM TB_COMM_CODE WHERE parentid = :ParentId ";
            return await _dbConnection.QueryFirstOrDefaultAsync<CommCode>(sql, new { ParentId = parentId });

        }

    }
}
