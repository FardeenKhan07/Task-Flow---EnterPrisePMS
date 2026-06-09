using System;
using System.Web;

/// <summary>
/// ASHX handler — drag-and-drop status update from Kanban board.
/// POST: taskID, newStatus  → JSON { success: true }
/// </summary>
public class TaskStatusHandler : IHttpHandler, System.Web.SessionState.IRequiresSessionState
{
    private static readonly System.Collections.Generic.HashSet<string> ValidStatuses =
        new System.Collections.Generic.HashSet<string> { "ToDo","InProgress","UnderReview","Done" };

    public void ProcessRequest(HttpContext ctx)
    {
        ctx.Response.ContentType = "application/json";

        // Auth check
        if (SessionHelper.UserID == 0)
        { ctx.Response.Write("{\"success\":false,\"error\":\"Unauthorized\"}"); return; }

        int taskID; string newStatus;
        if (!int.TryParse(ctx.Request.Form["taskID"], out taskID) || taskID == 0)
        { ctx.Response.Write("{\"success\":false,\"error\":\"Invalid taskID\"}"); return; }

        newStatus = ctx.Request.Form["newStatus"];
        if (!ValidStatuses.Contains(newStatus))
        { ctx.Response.Write("{\"success\":false,\"error\":\"Invalid status\"}"); return; }

        // Permission: managers/admins can move any; employees only their own
        var task = TaskDAL.GetTaskByID(taskID);
        if (task == null)
        { ctx.Response.Write("{\"success\":false,\"error\":\"Task not found\"}"); return; }

        if (SessionHelper.IsEmployee && task["AssignedTo"].ToString() != SessionHelper.UserID.ToString())
        { ctx.Response.Write("{\"success\":false,\"error\":\"Forbidden\"}"); return; }

        string oldStatus = task["Status"].ToString();
        int pct = newStatus == "Done" ? 100
                : newStatus == "InProgress" ? 50
                : newStatus == "UnderReview" ? 75
                : Convert.ToInt32(task["CompletionPercent"]);

        bool ok = TaskDAL.UpdateTaskStatus(taskID, newStatus, pct);
        if (ok)
        {
            ActivityLogger.LogStatusChange(ActivityLogger.ENTITY_TASK, taskID,
                task["TaskTitle"].ToString(), oldStatus, newStatus);

            if (newStatus == "Done" && task["AssignedBy"] != System.DBNull.Value)
                NotificationHelper.NotifyTaskStatusChanged(
                    Convert.ToInt32(task["AssignedBy"]), taskID,
                    task["TaskTitle"].ToString(), newStatus, SessionHelper.UserID);
        }

        ctx.Response.Write(ok ? "{\"success\":true}" : "{\"success\":false,\"error\":\"DB update failed\"}");
    }

    public bool IsReusable => false;
}
