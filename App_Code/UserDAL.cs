using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblUsers — login, CRUD, password management.
/// </summary>
public class UserDAL
{
    // ── Authentication ────────────────────────────────────────────────────────
    public static DataRow GetUserByCredentials(string username, string passwordHash)
    {
        const string sql = @"
            SELECT u.UserID, u.FullName, u.Email, u.Username, u.PasswordHash,
                   u.RoleID, r.RoleName, u.DeptID, d.DeptName,
                   u.IsActive, u.IsFirstLogin, u.Phone, u.ProfilePicture
            FROM   tblUsers u
            INNER JOIN tblRoles r      ON r.RoleID = u.RoleID
            LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
            WHERE  u.Username     = @Username
              AND  u.PasswordHash = @PwdHash
              AND  u.IsActive     = 1";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[]
        {
            new SqlParameter("@Username", username),
            new SqlParameter("@PwdHash",  passwordHash)
        });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static DataRow GetUserByEmail(string email)
    {
        const string sql = "SELECT * FROM tblUsers WHERE Email = @Email AND IsActive = 1";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@Email", email) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static DataRow GetUserByID(int userID)
    {
        const string sql = @"
            SELECT u.*, r.RoleName, d.DeptName
            FROM   tblUsers u
            INNER JOIN tblRoles r       ON r.RoleID = u.RoleID
            LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
            WHERE  u.UserID = @UID";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@UID", userID) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    // ── List Users ────────────────────────────────────────────────────────────
    public static DataTable GetAllUsers()
    {
        const string sql = @"
            SELECT u.UserID, u.FullName, u.Email, u.Username,
                   r.RoleName, d.DeptName, u.IsActive, u.CreatedAt, u.LastLoginAt, u.Phone
            FROM   tblUsers u
            INNER JOIN tblRoles r       ON r.RoleID = u.RoleID
            LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
            ORDER BY u.CreatedAt DESC";
        return DBHelper.ExecuteQuery(sql);
    }

    public static DataTable GetUsersByDept(int deptID)
    {
        const string sql = @"
            SELECT u.UserID, u.FullName, u.Email, u.Username,
                   r.RoleName, u.IsActive, u.CreatedAt, u.LastLoginAt
            FROM   tblUsers u
            INNER JOIN tblRoles r ON r.RoleID = u.RoleID
            WHERE  u.DeptID  = @DeptID
              AND  u.IsActive = 1
            ORDER BY r.RoleID, u.FullName";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@DeptID", deptID) });
    }

    public static DataTable GetEmployeesByDept(int deptID)
    {
        const string sql = @"
            SELECT UserID, FullName, Email, Username
            FROM   tblUsers
            WHERE  DeptID = @DeptID AND RoleID = 3 AND IsActive = 1
            ORDER BY FullName";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@DeptID", deptID) });
    }

    // ── Create / Update ───────────────────────────────────────────────────────
    public static int CreateUser(string fullName, string email, string username,
                                  string passwordHash, int roleID, int? deptID, string phone)
    {
        const string sql = @"
            INSERT INTO tblUsers (FullName, Email, Username, PasswordHash, RoleID, DeptID, Phone, IsActive, IsFirstLogin, CreatedAt)
            VALUES (@FullName, @Email, @Username, @PwdHash, @RoleID, @DeptID, @Phone, 1, 1, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@FullName",  fullName),
            new SqlParameter("@Email",     email),
            new SqlParameter("@Username",  username),
            new SqlParameter("@PwdHash",   passwordHash),
            new SqlParameter("@RoleID",    roleID),
            new SqlParameter("@DeptID",   (object)deptID ?? DBNull.Value),
            new SqlParameter("@Phone",    (object)phone  ?? DBNull.Value)
        });
    }

    public static bool UpdateUser(int userID, string fullName, string email,
                                   int roleID, int? deptID, string phone, bool isActive)
    {
        const string sql = @"
            UPDATE tblUsers
            SET    FullName  = @FullName,
                   Email     = @Email,
                   RoleID    = @RoleID,
                   DeptID    = @DeptID,
                   Phone     = @Phone,
                   IsActive  = @IsActive
            WHERE  UserID = @UserID";
        int rows = DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UserID",   userID),
            new SqlParameter("@FullName", fullName),
            new SqlParameter("@Email",    email),
            new SqlParameter("@RoleID",   roleID),
            new SqlParameter("@DeptID",  (object)deptID ?? DBNull.Value),
            new SqlParameter("@Phone",   (object)phone  ?? DBNull.Value),
            new SqlParameter("@IsActive", isActive)
        });
        return rows > 0;
    }

    public static bool UpdatePassword(int userID, string newPasswordHash)
    {
        const string sql = @"
            UPDATE tblUsers
            SET    PasswordHash = @PwdHash,
                   IsFirstLogin = 0
            WHERE  UserID = @UserID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UserID",  userID),
            new SqlParameter("@PwdHash", newPasswordHash)
        }) > 0;
    }

    public static bool ToggleActive(int userID, bool isActive)
    {
        const string sql = "UPDATE tblUsers SET IsActive = @IsActive WHERE UserID = @UserID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UserID",   userID),
            new SqlParameter("@IsActive", isActive)
        }) > 0;
    }

    public static void UpdateLastLogin(int userID)
    {
        DBHelper.ExecuteNonQuery("UPDATE tblUsers SET LastLoginAt = GETDATE() WHERE UserID = @UID",
            new[] { new SqlParameter("@UID", userID) });
    }

    public static bool UpdateProfilePicture(int userID, string filePath)
    {
        const string sql = "UPDATE tblUsers SET ProfilePicture = @Path WHERE UserID = @UID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UID",  userID),
            new SqlParameter("@Path", filePath)
        }) > 0;
    }

    // ── Duplicate Checks ──────────────────────────────────────────────────────
    public static bool UsernameExists(string username, int excludeUserID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblUsers WHERE Username = @Username AND UserID != @ExcludeID";
        object result = DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Username",  username),
            new SqlParameter("@ExcludeID", excludeUserID)
        });
        return Convert.ToInt32(result) > 0;
    }

    public static bool EmailExists(string email, int excludeUserID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblUsers WHERE Email = @Email AND UserID != @ExcludeID";
        object result = DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Email",     email),
            new SqlParameter("@ExcludeID", excludeUserID)
        });
        return Convert.ToInt32(result) > 0;
    }

    // ── Stats ─────────────────────────────────────────────────────────────────
    public static int GetTotalUsers()
    {
        return Convert.ToInt32(DBHelper.ExecuteScalar("SELECT COUNT(*) FROM tblUsers WHERE IsActive=1"));
    }

    public static DataTable GetUserStats()
    {
        const string sql = @"
            SELECT r.RoleName, COUNT(*) AS UserCount
            FROM   tblUsers u
            INNER JOIN tblRoles r ON r.RoleID = u.RoleID
            WHERE  u.IsActive = 1
            GROUP BY r.RoleName";
        return DBHelper.ExecuteQuery(sql);
    }
}
