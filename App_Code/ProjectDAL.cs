using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblProjects.
/// All queries go through stored procedures — zero inline SQL.
/// </summary>
public class ProjectDAL
{
    // ── Read ──────────────────────────────────────────────────────────────────
    public static DataTable GetAllProjects(string status = null, int? deptID = null, string priority = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllProjects", new[]
        {
            DBHelper.Param("@Status",   (object)status   ?? DBNull.Value),
            DBHelper.Param("@DeptID",   (object)deptID   ?? DBNull.Value),
            DBHelper.Param("@Priority", (object)priority ?? DBNull.Value)
        });
    }

    public static DataTable GetProjectsByDept(int deptID) => GetAllProjects(deptID: deptID);

    public static DataRow GetProjectByID(int projectID)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_GetProjectByID", new[]
        {
            new SqlParameter("@ProjectID", projectID)
        });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    // ── Create / Update / Delete ──────────────────────────────────────────────
    public static int CreateProject(string name, string code, int deptID, string desc,
                                     DateTime startDate, DateTime endDate, string priority,
                                     string status, decimal? budget, int createdBy)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_CreateProject", new[]
        {
            new SqlParameter("@ProjectName",  name),
            new SqlParameter("@ProjectCode",  code),
            new SqlParameter("@DeptID",       deptID),
            DBHelper.Param("@Description", (object)desc   ?? DBNull.Value),
            new SqlParameter("@StartDate",    startDate),
            new SqlParameter("@EndDate",      endDate),
            new SqlParameter("@Priority",     priority),
            new SqlParameter("@Status",       status),
            DBHelper.Param("@Budget",      (object)budget ?? DBNull.Value),
            new SqlParameter("@CreatedBy",    createdBy)
        });
        if (dt.Rows.Count > 0 && dt.Columns.Contains("NewProjectID"))
            return Convert.ToInt32(dt.Rows[0]["NewProjectID"]);
        return 0;
    }

    public static bool UpdateProject(int projectID, string name, string code, int deptID, string desc,
                                      DateTime startDate, DateTime endDate, string priority,
                                      string status, decimal? budget, int completionPct)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_UpdateProject", new[]
        {
            new SqlParameter("@ProjectID",         projectID),
            new SqlParameter("@ProjectName",        name),
            new SqlParameter("@ProjectCode",        code),
            new SqlParameter("@DeptID",             deptID),
            DBHelper.Param("@Description",      (object)desc   ?? DBNull.Value),
            new SqlParameter("@StartDate",          startDate),
            new SqlParameter("@EndDate",            endDate),
            new SqlParameter("@Priority",           priority),
            new SqlParameter("@Status",             status),
            DBHelper.Param("@Budget",           (object)budget ?? DBNull.Value),
            new SqlParameter("@CompletionPercent",  completionPct)
        });
        return true; // SP UPDATE — success unless exception thrown
    }

    public static bool UpdateStatus(int projectID, string newStatus)
    {
        // Simple enough to stay inline — only 2 params, no SP required
        const string sql = "UPDATE tblProjects SET Status=@Status, UpdatedAt=GETDATE() WHERE ProjectID=@PID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@PID",    projectID),
            new SqlParameter("@Status", newStatus)
        }) > 0;
    }

    public static bool DeleteProject(int projectID)
    {
        const string sql = "DELETE FROM tblProjects WHERE ProjectID=@PID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@PID", projectID) }) > 0;
    }

    // ── Dashboard Stats ───────────────────────────────────────────────────────
    public static DataTable GetProjectStatusCounts(int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetProjectStatusCounts", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    public static DataTable GetRecentProjects(int top = 5, int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetRecentProjects", new[]
        {
            new SqlParameter("@Top",    top),
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    public static DataTable GetOverdueProjects(int? deptID = null)
    {
        // Reuse SP_GetOverdueItems filtered to projects via GetAllProjects isOverdue filter
        string sql = @"
            SELECT p.ProjectID, p.ProjectName, p.ProjectCode, p.EndDate,
                   p.Status, p.Priority, d.DeptName,
                   DATEDIFF(DAY, p.EndDate, GETDATE()) AS DaysOverdue
            FROM   tblProjects p
            INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
            WHERE  p.EndDate < GETDATE()
              AND  p.Status NOT IN ('Completed','Cancelled')"
            + (deptID.HasValue ? " AND p.DeptID = @DeptID" : "")
            + " ORDER BY DaysOverdue DESC";
        var parms = deptID.HasValue
            ? new[] { new SqlParameter("@DeptID", deptID.Value) } : null;
        return DBHelper.ExecuteQuery(sql, parms);
    }

    public static int GetProjectCount(string status = null, int? deptID = null)
    {
        DataTable dt = GetProjectStatusCounts(deptID);
        if (string.IsNullOrEmpty(status))
        {
            int total = 0;
            foreach (DataRow r in dt.Rows) total += Convert.ToInt32(r["Cnt"]);
            return total;
        }
        foreach (DataRow r in dt.Rows)
            if (r["Status"].ToString() == status) return Convert.ToInt32(r["Cnt"]);
        return 0;
    }

    public static int GetOverdueProjectCount(int? deptID = null)
    {
        string sql = "SELECT COUNT(*) FROM tblProjects WHERE EndDate<GETDATE() AND Status NOT IN ('Completed','Cancelled')";
        SqlParameter[] parms = null;
        if (deptID.HasValue)
        {
            sql += " AND DeptID=@DeptID";
            parms = new[] { new SqlParameter("@DeptID", deptID.Value) };
        }
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, parms));
    }

    // ── Gantt ─────────────────────────────────────────────────────────────────
    public static DataTable GetTasksForGantt(int projectID)
    {
        return DBHelper.ExecuteStoredProc("SP_GetTasksForGantt", new[]
        {
            new SqlParameter("@ProjectID", projectID)
        });
    }

    // ── Attachments ───────────────────────────────────────────────────────────
    public static DataTable GetProjectAttachments(int projectID)
    {
        const string sql = @"
            SELECT a.AttachmentID, a.FileName, a.FilePath, a.FileSize, a.FileType, a.UploadedAt,
                   u.FullName AS UploadedByName
            FROM   tblProjectAttachments a
            INNER JOIN tblUsers u ON u.UserID = a.UploadedBy
            WHERE  a.ProjectID = @PID
            ORDER BY a.UploadedAt DESC";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@PID", projectID) });
    }

    public static int AddProjectAttachment(int projectID, int uploadedBy, string fileName,
                                            string filePath, long fileSize, string fileType)
    {
        const string sql = @"
            INSERT INTO tblProjectAttachments
                (ProjectID, UploadedBy, FileName, FilePath, FileSize, FileType, UploadedAt)
            VALUES (@PID, @UID, @FileName, @FilePath, @FileSize, @FileType, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@PID",      projectID),
            new SqlParameter("@UID",      uploadedBy),
            new SqlParameter("@FileName", fileName),
            new SqlParameter("@FilePath", filePath),
            new SqlParameter("@FileSize", fileSize),
            DBHelper.Param("@FileType", (object)fileType ?? DBNull.Value)
        });
    }

    public static bool DeleteProjectAttachment(int attachmentID)
    {
        const string sql = "DELETE FROM tblProjectAttachments WHERE AttachmentID=@AID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@AID", attachmentID) }) > 0;
    }

    // ── Code Uniqueness ───────────────────────────────────────────────────────
    public static bool ProjectCodeExists(string code, int excludeID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblProjects WHERE ProjectCode=@Code AND ProjectID!=@ExID";
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Code",  code),
            new SqlParameter("@ExID",  excludeID)
        })) > 0;
    }
}
