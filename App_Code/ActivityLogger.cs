using System;
using System.Data.SqlClient;
using System.Web;

/// <summary>
/// Logs user actions to tblActivityLog for audit trail purposes.
/// </summary>
public static class ActivityLogger
{
    // ── Action Type Constants ─────────────────────────────────────────────────
    public const string CREATE        = "Create";
    public const string UPDATE        = "Update";
    public const string DELETE        = "Delete";
    public const string LOGIN         = "Login";
    public const string LOGOUT        = "Logout";
    public const string STATUS_CHANGE = "StatusChange";
    public const string FILE_UPLOAD   = "FileUpload";
    public const string FILE_DELETE   = "FileDelete";
    public const string ADD_COMMENT   = "AddComment";
    public const string ASSIGN        = "Assign";
    public const string VIEW          = "View";
    public const string EXPORT        = "Export";

    // ── Entity Type Constants ─────────────────────────────────────────────────
    public const string ENTITY_PROJECT    = "Project";
    public const string ENTITY_TASK       = "Task";
    public const string ENTITY_USER       = "User";
    public const string ENTITY_DEPARTMENT = "Department";
    public const string ENTITY_SYSTEM     = "System";
    public const string ENTITY_REPORT     = "Report";

    // ── Core Logging Method ───────────────────────────────────────────────────
    /// <summary>
    /// Writes an activity entry to tblActivityLog.
    /// Silently fails if DB is unavailable (never throws).
    /// </summary>
    public static void Log(int userID, string actionType, string entityType, int? entityID, string description)
    {
        try
        {
            string ip = "Unknown";
            try
            {
                ip = HttpContext.Current?.Request?.UserHostAddress ?? "Unknown";
            }
            catch { }

            const string sql = @"
                INSERT INTO tblActivityLog 
                    (UserID, ActionType, EntityType, EntityID, Description, IPAddress, LoggedAt)
                VALUES 
                    (@UserID, @ActionType, @EntityType, @EntityID, @Description, @IPAddress, GETDATE())";

            DBHelper.ExecuteNonQuery(sql, new[]
            {
                new SqlParameter("@UserID",      (object)userID    ?? DBNull.Value),
                new SqlParameter("@ActionType",   actionType       ?? "Unknown"),
                new SqlParameter("@EntityType",  (object)entityType ?? DBNull.Value),
                new SqlParameter("@EntityID",    (object)entityID  ?? DBNull.Value),
                new SqlParameter("@Description", (object)description ?? DBNull.Value),
                new SqlParameter("@IPAddress",    ip)
            });
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[ActivityLogger Error] " + ex.Message);
        }
    }

    // ── Convenience overloads ─────────────────────────────────────────────────

    public static void Log(string actionType, string entityType, int? entityID, string description)
    {
        Log(SessionHelper.UserID, actionType, entityType, entityID, description);
    }

    public static void LogProject(string action, int projectID, string projectName)
    {
        Log(SessionHelper.UserID, action, ENTITY_PROJECT, projectID,
            $"{action} project: {projectName} (ID: {projectID})");
    }

    public static void LogTask(string action, int taskID, string taskTitle)
    {
        Log(SessionHelper.UserID, action, ENTITY_TASK, taskID,
            $"{action} task: {taskTitle} (ID: {taskID})");
    }

    public static void LogUser(string action, int targetUserID, string targetUserName)
    {
        Log(SessionHelper.UserID, action, ENTITY_USER, targetUserID,
            $"{action} user: {targetUserName} (ID: {targetUserID})");
    }

    public static void LogLogin(int userID, string username)
    {
        Log(userID, LOGIN, ENTITY_USER, userID, $"User '{username}' logged in successfully.");
    }

    public static void LogLogout(int userID, string username)
    {
        Log(userID, LOGOUT, ENTITY_USER, userID, $"User '{username}' logged out.");
    }

    public static void LogStatusChange(string entityType, int entityID, string entityName, string oldStatus, string newStatus)
    {
        Log(SessionHelper.UserID, STATUS_CHANGE, entityType, entityID,
            $"Status changed from '{oldStatus}' to '{newStatus}' for {entityType}: {entityName}");
    }
}
