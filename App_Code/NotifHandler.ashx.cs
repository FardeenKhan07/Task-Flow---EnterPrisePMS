using System;
using System.Data;
using System.Text;
using System.Web;

/// <summary>
/// ASHX handler for in-app notifications.
/// GET  ?action=list   → JSON array of recent notifications
/// GET  ?action=count  → { count: N }
/// POST action=markread  id=N
/// POST action=markall
/// </summary>
public class NotifHandler : IHttpHandler, System.Web.SessionState.IRequiresSessionState
{
    public void ProcessRequest(HttpContext ctx)
    {
        ctx.Response.ContentType = "application/json";
        if (SessionHelper.UserID == 0)
        { ctx.Response.Write("{\"error\":\"Unauthorized\"}"); return; }

        string action = ctx.Request["action"] ?? "";
        int userID = SessionHelper.UserID;

        switch (action)
        {
            case "list":
                ListNotifications(ctx, userID);
                break;
            case "count":
                int cnt = NotificationHelper.GetUnreadCount(userID);
                ctx.Response.Write("{\"count\":" + cnt + "}");
                break;
            case "markread":
                if (int.TryParse(ctx.Request["id"], out int notifID))
                    NotificationHelper.MarkRead(notifID, userID);
                ctx.Response.Write("{\"ok\":true}");
                break;
            case "markall":
                NotificationHelper.MarkAllRead(userID);
                ctx.Response.Write("{\"ok\":true}");
                break;
            default:
                ctx.Response.Write("{\"error\":\"Unknown action\"}");
                break;
        }
    }

    private void ListNotifications(HttpContext ctx, int userID)
    {
        DataTable dt = ReportDAL.GetNotifications(userID, 15);
        var sb = new StringBuilder("[");
        bool first = true;
        foreach (DataRow r in dt.Rows)
        {
            if (!first) sb.Append(",");
            first = false;
            DateTime created = Convert.ToDateTime(r["CreatedAt"]);
            TimeSpan diff    = DateTime.Now - created;
            string timeSince = diff.TotalMinutes < 1  ? "just now"
                             : diff.TotalMinutes < 60 ? $"{(int)diff.TotalMinutes}m ago"
                             : diff.TotalHours   < 24 ? $"{(int)diff.TotalHours}h ago"
                             : created.ToString("dd MMM");

            string msg = Js(r["Message"].ToString());
            sb.Append($"{{\"NotifID\":{r["NotifID"]},\"Message\":\"{msg}\",\"IsRead\":{(Convert.ToBoolean(r["IsRead"])?"true":"false")},\"NotifType\":\"{r["NotifType"]}\",\"TimeSince\":\"{timeSince}\"}}");
        }
        sb.Append("]");
        ctx.Response.Write(sb.ToString());
    }

    private string Js(string s) => s?.Replace("\\","\\\\").Replace("\"","\\\"").Replace("\r","").Replace("\n"," ") ?? "";
    public bool IsReusable => false;
}
