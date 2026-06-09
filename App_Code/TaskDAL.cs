using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblTasks — all queries via stored procedures.
/// </summary>
public class TaskDAL
{
    // ── Read ──────────────────────────────────────────────────────────────────
    public static DataTable GetTasksByProject(int projectID)
    {
        return DBHelper.ExecuteStoredProc("SP_GetTasksByProject", new[]
        {
            new SqlParameter("@ProjectID", projectID)
        });
    }

    public static DataTable GetTasksByAssignee(int userID, string status = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllTasks", new[]
        {
            new SqlParameter("@UserID",   userID),
            DBHelper.Param("@DeptID",   DBNull.Value),
            DBHelper.Param("@Status",   (object)status ?? DBNull.Value),
            DBHelper.Param("@Priority", DBNull.Value),
            new SqlParameter("@OverdueOnly", 0)
        });
    }

    public static DataTable GetTasksByDept(int deptID, string status = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllTasks", new[]
        {
            DBHelper.Param("@UserID",   DBNull.Value),
            new SqlParameter("@DeptID",  deptID),
            DBHelper.Param("@Status",   (object)status ?? DBNull.Value),
            DBHelper.Param("@Priority", DBNull.Value),
            new SqlParameter("@OverdueOnly", 0)
        });
    }

    public static DataTable GetAllTasksForBoard()
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllTasks", new[]
        {
            DBHelper.Param("@UserID",    DBNull.Value),
            DBHelper.Param("@DeptID",    DBNull.Value),
            DBHelper.Param("@Status",    DBNull.Value),
            DBHelper.Param("@Priority",  DBNull.Value),
            new SqlParameter("@OverdueOnly", 0)
        });
    }

    public static DataRow GetTaskByID(int taskID)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_GetTaskByID", new[]
        {
            new SqlParameter("@TaskID", taskID)
        });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    // ── Create / Update / Delete ──────────────────────────────────────────────
    public static int CreateTask(int projectID, string title, string desc, int? assignedTo,
                                  int assignedBy, string priority, string status,
                                  DateTime? startDate, DateTime? dueDate, decimal? estHours)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_CreateTask", new[]
        {
            new SqlParameter("@ProjectID",      projectID),
            new SqlParameter("@TaskTitle",       title),
            DBHelper.Param("@Description",   (object)desc       ?? DBNull.Value),
            DBHelper.Param("@AssignedTo",    (object)assignedTo ?? DBNull.Value),
            new SqlParameter("@AssignedBy",      assignedBy),
            new SqlParameter("@Priority",        priority),
            new SqlParameter("@Status",          status),
            DBHelper.Param("@StartDate",     (object)startDate  ?? DBNull.Value),
            DBHelper.Param("@DueDate",       (object)dueDate    ?? DBNull.Value),
            DBHelper.Param("@EstimatedHours",(object)estHours   ?? DBNull.Value)
        });
        if (dt.Rows.Count > 0 && dt.Columns.Contains("NewTaskID"))
            return Convert.ToInt32(dt.Rows[0]["NewTaskID"]);
        return 0;
    }

    public static bool UpdateTask(int taskID, string title, string desc, int? assignedTo,
                                   string priority, string status, DateTime? startDate,
                                   DateTime? dueDate, int completionPct, decimal? estHours,
                                   decimal? actualHours)
    {
        DBHelper.ExecuteStoredProc("SP_UpdateTask", new[]
        {
            new SqlParameter("@TaskID",            taskID),
            new SqlParameter("@TaskTitle",          title),
            DBHelper.Param("@Description",      (object)desc        ?? DBNull.Value),
            DBHelper.Param("@AssignedTo",       (object)assignedTo  ?? DBNull.Value),
            new SqlParameter("@Priority",           priority),
            new SqlParameter("@Status",             status),
            DBHelper.Param("@StartDate",        (object)startDate   ?? DBNull.Value),
            DBHelper.Param("@DueDate",          (object)dueDate     ?? DBNull.Value),
            new SqlParameter("@CompletionPercent",  completionPct),
            DBHelper.Param("@EstimatedHours",   (object)estHours    ?? DBNull.Value),
            DBHelper.Param("@ActualHours",      (object)actualHours ?? DBNull.Value)
        });
        return true;
    }

    public static bool UpdateTaskStatus(int taskID, string newStatus, int completionPct)
    {
        DBHelper.ExecuteStoredProc("SP_UpdateTaskStatus", new[]
        {
            new SqlParameter("@TaskID",            taskID),
            new SqlParameter("@NewStatus",          newStatus),
            new SqlParameter("@CompletionPercent",  completionPct)
        });
        return true;
    }

    public static bool DeleteTask(int taskID)
    {
        const string sql = "DELETE FROM tblTasks WHERE TaskID=@TID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@TID", taskID) }) > 0;
    }

    // ── Comments ──────────────────────────────────────────────────────────────
    public static DataTable GetComments(int taskID)
    {
        const string sql = @"
            SELECT c.CommentID, c.CommentText, c.CreatedAt, c.IsEdited,
                   u.UserID, u.FullName, u.ProfilePicture
            FROM   tblTaskComments c
            INNER JOIN tblUsers u ON u.UserID = c.UserID
            WHERE  c.TaskID = @TID
            ORDER BY c.CreatedAt ASC";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@TID", taskID) });
    }

    public static int AddComment(int taskID, int userID, string commentText)
    {
        const string sql = @"
            INSERT INTO tblTaskComments (TaskID, UserID, CommentText, CreatedAt)
            VALUES (@TID, @UID, @Text, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@TID",  taskID),
            new SqlParameter("@UID",  userID),
            new SqlParameter("@Text", commentText)
        });
    }

    public static bool DeleteComment(int commentID)
    {
        const string sql = "DELETE FROM tblTaskComments WHERE CommentID=@CID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@CID", commentID) }) > 0;
    }

    // ── Attachments ───────────────────────────────────────────────────────────
    public static DataTable GetAttachments(int taskID)
    {
        const string sql = @"
            SELECT a.AttachmentID, a.FileName, a.FilePath, a.FileSize, a.FileType, a.UploadedAt,
                   u.FullName AS UploadedByName
            FROM   tblTaskAttachments a
            INNER JOIN tblUsers u ON u.UserID = a.UploadedBy
            WHERE  a.TaskID = @TID
            ORDER BY a.UploadedAt DESC";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@TID", taskID) });
    }

    public static int AddAttachment(int taskID, int uploadedBy, string fileName,
                                     string filePath, long fileSize, string fileType)
    {
        const string sql = @"
            INSERT INTO tblTaskAttachments
                (TaskID, UploadedBy, FileName, FilePath, FileSize, FileType, UploadedAt)
            VALUES (@TID, @UID, @FileName, @FilePath, @FileSize, @FileType, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@TID",      taskID),
            new SqlParameter("@UID",      uploadedBy),
            new SqlParameter("@FileName", fileName),
            new SqlParameter("@FilePath", filePath),
            new SqlParameter("@FileSize", fileSize),
            DBHelper.Param("@FileType", (object)fileType ?? DBNull.Value)
        });
    }

    public static DataRow GetAttachmentByID(int attachmentID)
    {
        const string sql = "SELECT * FROM tblTaskAttachments WHERE AttachmentID=@AID";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@AID", attachmentID) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static bool DeleteAttachment(int attachmentID)
    {
        const string sql = "DELETE FROM tblTaskAttachments WHERE AttachmentID=@AID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@AID", attachmentID) }) > 0;
    }

    // ── Dashboard Stats ───────────────────────────────────────────────────────
    public static DataTable GetTaskStatusCounts(int? userID = null, int? deptID = null)
    {
        string sql = "SELECT t.Status, COUNT(*) AS Cnt FROM tblTasks t";
        if (deptID.HasValue) sql += " INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID";
        sql += " WHERE 1=1";
        var parms = new List<SqlParameter>();
        if (userID.HasValue) { sql += " AND t.AssignedTo=@UID";  parms.Add(new SqlParameter("@UID",    userID.Value)); }
        if (deptID.HasValue) { sql += " AND p.DeptID=@DeptID";   parms.Add(new SqlParameter("@DeptID", deptID.Value)); }
        sql += " GROUP BY t.Status";
        return DBHelper.ExecuteQuery(sql, parms.ToArray());
    }

    public static DataTable GetUpcomingDeadlines(int daysAhead = 7, int? userID = null, int? deptID = null)
    {
        string sql = @"
            SELECT t.TaskID, t.TaskTitle, t.DueDate, t.Status, t.Priority,
                   p.ProjectName, u.FullName AS AssigneeName
            FROM   tblTasks t
            INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
            LEFT  JOIN tblUsers    u ON u.UserID     = t.AssignedTo
            WHERE  t.Status <> 'Done'
              AND  t.DueDate BETWEEN GETDATE() AND DATEADD(DAY, @Days, GETDATE())";
        var parms = new List<SqlParameter> { new SqlParameter("@Days", daysAhead) };
        if (userID.HasValue) { sql += " AND t.AssignedTo=@UID";  parms.Add(new SqlParameter("@UID",    userID.Value)); }
        if (deptID.HasValue) { sql += " AND p.DeptID=@DeptID";   parms.Add(new SqlParameter("@DeptID", deptID.Value)); }
        sql += " ORDER BY t.DueDate ASC";
        return DBHelper.ExecuteQuery(sql, parms.ToArray());
    }

    public static DataTable GetOverdueTasks(int? userID = null, int? deptID = null)
    {
        string sql = @"
            SELECT t.TaskID, t.TaskTitle, t.DueDate, t.Status, t.Priority,
                   p.ProjectName, u.FullName AS AssigneeName,
                   DATEDIFF(DAY, t.DueDate, GETDATE()) AS DaysOverdue
            FROM   tblTasks t
            INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
            LEFT  JOIN tblUsers    u ON u.UserID     = t.AssignedTo
            WHERE  t.DueDate < GETDATE() AND t.Status <> 'Done'";
        var parms = new List<SqlParameter>();
        if (userID.HasValue) { sql += " AND t.AssignedTo=@UID";  parms.Add(new SqlParameter("@UID",    userID.Value)); }
        if (deptID.HasValue) { sql += " AND p.DeptID=@DeptID";   parms.Add(new SqlParameter("@DeptID", deptID.Value)); }
        sql += " ORDER BY DaysOverdue DESC";
        return DBHelper.ExecuteQuery(sql, parms.ToArray());
    }

    public static DataTable GetTeamWorkload(int deptID)
    {
        return DBHelper.ExecuteStoredProc("SP_GetTeamWorkload", new[]
        {
            new SqlParameter("@DeptID", deptID)
        });
    }

    public static int GetTaskCount(int? deptID = null)
    {
        string sql = "SELECT COUNT(*) FROM tblTasks t";
        if (deptID.HasValue) sql += " INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID WHERE p.DeptID=@DeptID";
        var parms = deptID.HasValue ? new[] { new SqlParameter("@DeptID", deptID.Value) } : null;
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, parms));
    }

    public static int GetOpenTaskCount(int deptID)
    {
        const string sql = @"
            SELECT COUNT(*) FROM tblTasks t
            INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID
            WHERE p.DeptID=@DeptID AND t.Status<>'Done'";
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, new[] { new SqlParameter("@DeptID", deptID) }));
    }
}
