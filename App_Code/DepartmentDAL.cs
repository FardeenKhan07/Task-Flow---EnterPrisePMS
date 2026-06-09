using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblDepartments — all read queries via stored procedures.
/// </summary>
public class DepartmentDAL
{
    // ── Read ──────────────────────────────────────────────────────────────────
    public static DataTable GetAllDepartments()
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllDepartments");
    }

    public static DataRow GetDepartmentByID(int deptID)
    {
        const string sql = @"
            SELECT d.*, u.FullName AS ManagerName, u.Email AS ManagerEmail
            FROM   tblDepartments d
            LEFT  JOIN tblUsers u ON u.UserID = d.ManagerID
            WHERE  d.DeptID = @DeptID";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@DeptID", deptID) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static DataTable GetActiveDepartments()
    {
        return DBHelper.ExecuteStoredProc("SP_GetActiveDepartments");
    }

    // ── Create / Update ───────────────────────────────────────────────────────
    public static int CreateDepartment(string deptName, string deptCode, string description, int? managerID)
    {
        const string sql = @"
            INSERT INTO tblDepartments (DeptName, DeptCode, Description, ManagerID, IsActive, CreatedAt)
            VALUES (@DeptName, @DeptCode, @Description, @ManagerID, 1, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@DeptName",    deptName),
            new SqlParameter("@DeptCode",    deptCode.ToUpper()),
            DBHelper.Param("@Description", (object)description ?? DBNull.Value),
            DBHelper.Param("@ManagerID",   (object)managerID   ?? DBNull.Value)
        });
    }

    public static bool UpdateDepartment(int deptID, string deptName, string deptCode,
                                         string description, int? managerID, bool isActive)
    {
        const string sql = @"
            UPDATE tblDepartments
            SET    DeptName    = @DeptName,
                   DeptCode    = @DeptCode,
                   Description = @Description,
                   ManagerID   = @ManagerID,
                   IsActive    = @IsActive
            WHERE  DeptID = @DeptID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@DeptID",      deptID),
            new SqlParameter("@DeptName",    deptName),
            new SqlParameter("@DeptCode",    deptCode.ToUpper()),
            DBHelper.Param("@Description", (object)description ?? DBNull.Value),
            DBHelper.Param("@ManagerID",   (object)managerID   ?? DBNull.Value),
            new SqlParameter("@IsActive",    isActive)
        }) > 0;
    }

    public static bool ToggleActive(int deptID, bool isActive)
    {
        const string sql = "UPDATE tblDepartments SET IsActive=@IsActive WHERE DeptID=@DeptID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@DeptID",   deptID),
            new SqlParameter("@IsActive", isActive)
        }) > 0;
    }

    // ── Validation ────────────────────────────────────────────────────────────
    public static bool DeptCodeExists(string code, int excludeDeptID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblDepartments WHERE DeptCode=@Code AND DeptID!=@ExID";
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Code", code.ToUpper()),
            new SqlParameter("@ExID", excludeDeptID)
        })) > 0;
    }

    // ── Stats & Dashboard ─────────────────────────────────────────────────────
    public static DataTable GetDepartmentSummary()
    {
        return DBHelper.ExecuteStoredProc("SP_GetDepartmentSummary");
    }

    public static DataTable GetOverdueProjectsByDept()
    {
        const string sql = @"
            SELECT d.DeptName, COUNT(*) AS OverdueProjects
            FROM   tblProjects p
            INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
            WHERE  p.EndDate < GETDATE()
              AND  p.Status NOT IN ('Completed','Cancelled')
            GROUP BY d.DeptName
            ORDER BY OverdueProjects DESC";
        return DBHelper.ExecuteQuery(sql);
    }

    public static int GetActiveDeptCount()
    {
        return Convert.ToInt32(DBHelper.ExecuteScalar(
            "SELECT COUNT(*) FROM tblDepartments WHERE IsActive=1"));
    }
}
