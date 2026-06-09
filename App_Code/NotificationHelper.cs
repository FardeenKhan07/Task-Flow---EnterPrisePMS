using System;
using System.Data.SqlClient;

/// <summary>
/// Inserts in-app notifications into tblNotifications and triggers email alerts.
/// </summary>
public static class NotificationHelper
{
    // ── Notification Types (must match DB conventions) ────────────────────────
    public const string TASK_ASSIGNED    = "TaskAssigned";
    public const string STATUS_CHANGE    = "StatusChange";
    public const string NEW_COMMENT      = "NewComment";
    public const string DUE_SOON        = "DueSoon";
    public const string OVERDUE          = "Overdue";
    public const string PROJECT_UPDATE   = "ProjectUpdate";
    public const string FILE_UPLOADED    = "FileUploaded";

    // ── Core Method ───────────────────────────────────────────────────────────
    /// <summary>Creates an in-app notification for the specified receiver.</summary>
    public static void Send(int receiverID, int? senderID, string message,
                            string notifType, string entityType = null, int? entityID = null)
    {
        try
        {
            const string sql = @"
                INSERT INTO tblNotifications
                    (ReceiverID, SenderID, Message, IsRead, NotifType, EntityType, EntityID, CreatedAt)
                VALUES
                    (@ReceiverID, @SenderID, @Message, 0, @NotifType, @EntityType, @EntityID, GETDATE())";

            DBHelper.ExecuteNonQuery(sql, new[]
            {
                new SqlParameter("@ReceiverID", receiverID),
                new SqlParameter("@SenderID",   (object)senderID  ?? DBNull.Value),
                new SqlParameter("@Message",    message ?? ""),
                new SqlParameter("@NotifType",  (object)notifType ?? DBNull.Value),
                new SqlParameter("@EntityType", (object)entityType ?? DBNull.Value),
                new SqlParameter("@EntityID",   (object)entityID  ?? DBNull.Value)
            });
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[NotificationHelper Error] " + ex.Message);
        }
    }

    // ── Common Event Shortcuts ────────────────────────────────────────────────

    public static void NotifyTaskAssigned(int assignedToUserID, int assignedByUserID,
                                          int taskID, string taskTitle, string projectName)
    {
        string msg = $"You have been assigned a new task: \"{taskTitle}\" in project \"{projectName}\".";
        Send(assignedToUserID, assignedByUserID, msg, TASK_ASSIGNED, "Task", taskID);

        // Optional: Send email
        try
        {
            const string sql = "SELECT FullName, Email FROM tblUsers WHERE UserID = @UID";
            var dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@UID", assignedToUserID) });
            if (dt.Rows.Count > 0)
            {
                string name  = dt.Rows[0]["FullName"].ToString();
                string email = dt.Rows[0]["Email"].ToString();
                string body  = EmailHelper.TaskAssignedTemplate(name, taskTitle, projectName, "See task details", "");
                EmailHelper.SendEmail(email, name, "New Task Assigned - " + taskTitle, body);
            }
        }
        catch { }
    }

    public static void NotifyTaskStatusChanged(int assignedByUserID, int taskID,
                                               string taskTitle, string newStatus, int changedByUserID)
    {
        string msg = $"Task \"{taskTitle}\" status changed to \"{newStatus}\".";
        Send(assignedByUserID, changedByUserID, msg, STATUS_CHANGE, "Task", taskID);
    }

    public static void NotifyNewComment(int taskOwnerID, int commenterID, int taskID, string taskTitle)
    {
        string msg = $"A new comment was added on task \"{taskTitle}\".";
        Send(taskOwnerID, commenterID, msg, NEW_COMMENT, "Task", taskID);
    }

    public static void NotifyProjectUpdate(int managerID, int unitHeadID, int projectID,
                                           string projectName, string updateMsg)
    {
        string msg = $"Project \"{projectName}\": {updateMsg}";
        Send(unitHeadID, managerID, msg, PROJECT_UPDATE, "Project", projectID);
    }

    // ── Unread Count ──────────────────────────────────────────────────────────
    public static int GetUnreadCount(int userID)
    {
        object result = DBHelper.ExecuteScalar(
            "SELECT COUNT(*) FROM tblNotifications WHERE ReceiverID = @UID AND IsRead = 0",
            new[] { new SqlParameter("@UID", userID) });
        return result != null ? Convert.ToInt32(result) : 0;
    }

    // ── Mark as Read ──────────────────────────────────────────────────────────
    public static void MarkAllRead(int userID)
    {
        DBHelper.ExecuteNonQuery(
            "UPDATE tblNotifications SET IsRead = 1 WHERE ReceiverID = @UID",
            new[] { new SqlParameter("@UID", userID) });
    }

    public static void MarkRead(int notifID, int userID)
    {
        DBHelper.ExecuteNonQuery(
            "UPDATE tblNotifications SET IsRead = 1 WHERE NotifID = @ID AND ReceiverID = @UID",
            new[] { 
                new SqlParameter("@ID", notifID),
                new SqlParameter("@UID", userID)
            });
    }

    // ── Get Notifications ─────────────────────────────────────────────────────
    public static System.Data.DataTable GetNotifications(int userID, int top = 20)
    {
        return ReportDAL.GetNotifications(userID, top);
    }
}
