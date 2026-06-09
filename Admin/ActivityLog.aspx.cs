using System;
using System.Data;
using System.Text;
using System.Web.UI;

public partial class Admin_ActivityLog : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1, 2); // Unit Head or Manager
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Administration", "Activity Log");

        if (!IsPostBack)
        {
            txtFrom.Text = DateTime.Now.AddDays(-30).ToString("yyyy-MM-dd");
            txtTo.Text   = DateTime.Now.ToString("yyyy-MM-dd");
            LoadLog();
        }
    }

    protected void ApplyFilters(object s, EventArgs e) { LoadLog(); }

    private void LoadLog()
    {
        string action = ddlAction.SelectedValue;
        string entity = ddlEntity.SelectedValue;
        DateTime? from = string.IsNullOrEmpty(txtFrom.Text) ? (DateTime?)null : DateTime.Parse(txtFrom.Text);
        DateTime? to   = string.IsNullOrEmpty(txtTo.Text)   ? (DateTime?)null : DateTime.Parse(txtTo.Text);

        // Managers see only their dept users
        int? filterUserID = null;

        DataTable dt = ReportDAL.GetActivityLogReport(filterUserID, entity.Length > 0 ? entity : null, from, to);

        // Filter by action in memory if needed
        if (!string.IsNullOrEmpty(action))
        {
            DataView dv = dt.DefaultView;
            dv.RowFilter = $"ActionType = '{action}'";
            dt = dv.ToTable();
        }

        litCount.Text    = dt.Rows.Count.ToString();
        rptLog.DataSource = dt;
        rptLog.DataBind();
    }

    protected void btnExport_Click(object sender, EventArgs e)
    {
        DataTable dt = ReportDAL.GetActivityLogReport();
        var sb = new StringBuilder();
        sb.AppendLine("Time,User,Username,Department,Action,Entity,EntityID,Description,IP");
        foreach (DataRow r in dt.Rows)
        {
            sb.AppendLine(string.Format("{0},{1},{2},{3},{4},{5},{6},{7},{8}",
                EscCsv(Convert.ToDateTime(r["LoggedAt"]).ToString("dd/MM/yyyy HH:mm")),
                EscCsv(r["FullName"] != DBNull.Value ? r["FullName"].ToString() : "System"),
                EscCsv(r["Username"] != DBNull.Value ? r["Username"].ToString() : ""),
                EscCsv(r["DeptName"] != DBNull.Value ? r["DeptName"].ToString() : ""),
                EscCsv(r["ActionType"].ToString()),
                EscCsv(r["EntityType"] != DBNull.Value ? r["EntityType"].ToString() : ""),
                r["EntityID"] != DBNull.Value ? r["EntityID"].ToString() : "",
                EscCsv(r["Description"] != DBNull.Value ? r["Description"].ToString() : ""),
                EscCsv(r["IPAddress"] != DBNull.Value ? r["IPAddress"].ToString() : "")
            ));
        }

        Response.Clear();
        Response.ContentType = "text/csv";
        Response.AddHeader("Content-Disposition", $"attachment; filename=ActivityLog_{DateTime.Now:yyyyMMdd}.csv");
        Response.Write(sb.ToString());
        Response.End();
    }

    private string EscCsv(string val)
    {
        if (val == null) return "";
        if (val.Contains(",") || val.Contains("\"") || val.Contains("\n"))
            return $"\"{val.Replace("\"", "\"\"")}\"";
        return val;
    }

    protected string GetActionBadge(string action)
    {
        switch (action)
        {
            case "Create":       return "status-active";
            case "Update":       return "status-inprogress";
            case "Delete":       return "status-overdue";
            case "Login":        return "status-completed";
            case "Logout":       return "status-todo";
            case "StatusChange": return "status-underreview";
            default:             return "status-planning";
        }
    }
}
