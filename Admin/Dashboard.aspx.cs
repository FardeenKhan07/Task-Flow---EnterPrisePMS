using System;
using System.Data;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Admin_Dashboard : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1); // Unit Head only

        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Main", "Dashboard");

        if (!IsPostBack)
            LoadDashboard();
    }

    private void LoadDashboard()
    {
        // ── Project Status Counts ──────────────────────────────────
        DataTable statusDt = ProjectDAL.GetProjectStatusCounts();
        int total = 0, active = 0, completed = 0, onHold = 0;
        var sLabels = new StringBuilder();
        var sData   = new StringBuilder();

        foreach (DataRow r in statusDt.Rows)
        {
            string st  = r["Status"].ToString();
            int    cnt = Convert.ToInt32(r["Cnt"]);
            total += cnt;
            if (st == "Active")    active    = cnt;
            if (st == "Completed") completed = cnt;
            if (st == "OnHold")    onHold    = cnt;

            if (sLabels.Length > 0) { sLabels.Append(","); sData.Append(","); }
            sLabels.Append($"'{st}'");
            sData.Append(cnt);
        }

        litTotalProjects.Text     = total.ToString();
        litActiveProjects.Text    = active.ToString();
        litCompletedProjects.Text = completed.ToString();
        litOnHoldProjects.Text    = onHold.ToString();
        litStatusLabels.Text      = sLabels.ToString();
        litStatusData.Text        = sData.ToString();

        // ── Task Count (DAL — no inline SQL) ──────────────────────
        litTotalTasks.Text = TaskDAL.GetTaskCount().ToString();

        // ── Overdue Count (DAL — no inline SQL) ───────────────────
        int overdueProj  = ProjectDAL.GetOverdueProjectCount();
        int overdueTasks = TaskDAL.GetOverdueTasks().Rows.Count;
        litOverdueItems.Text = (overdueProj + overdueTasks).ToString();

        // ── Dept / User counts (DAL — no inline SQL) ─────────────
        litTotalDepts.Text = DepartmentDAL.GetActiveDeptCount().ToString();
        litTotalUsers.Text = UserDAL.GetTotalUsers().ToString();

        // ── Department Summary ────────────────────────────────────
        DataTable deptDt = DepartmentDAL.GetDepartmentSummary();
        rptDeptSummary.DataSource = deptDt;
        rptDeptSummary.DataBind();

        // Department chart data
        var dLabels    = new StringBuilder();
        var dActive    = new StringBuilder();
        var dCompleted = new StringBuilder();
        var dOnHold    = new StringBuilder();

        foreach (DataRow r in deptDt.Rows)
        {
            if (dLabels.Length > 0) { dLabels.Append(","); dActive.Append(","); dCompleted.Append(","); dOnHold.Append(","); }
            dLabels.Append($"'{r["DeptCode"]}'");
            dActive.Append(r["ActiveProjects"]);
            dCompleted.Append(r["CompletedProjects"]);
            dOnHold.Append(r["OnHoldProjects"]);
        }

        litDeptLabels.Text    = dLabels.ToString();
        litDeptActive.Text    = dActive.ToString();
        litDeptCompleted.Text = dCompleted.ToString();
        litDeptOnHold.Text    = dOnHold.ToString();

        // ── Overdue Items ─────────────────────────────────────────
        DataTable overdueDt = ReportDAL.GetOverdueReport();
        if (overdueDt.Rows.Count == 0)
        {
            pnlNoOverdue.Visible = true;
        }
        else
        {
            rptOverdue.DataSource = overdueDt;
            rptOverdue.DataBind();
        }

        // ── Recent Activity (top 10, via DAL) ────────────────────
        DataTable activityDt = ReportDAL.GetActivityLogReport(top: 10);
        rptActivity.DataSource = activityDt;
        rptActivity.DataBind();
    }

    protected void rptOverdue_ItemDataBound(object sender, RepeaterItemEventArgs e) { }

    protected string GetActivityIconClass(string action)
    {
        switch (action)
        {
            case "Create": return "create";
            case "Update": case "StatusChange": return "update";
            case "Delete": return "delete";
            case "Login": case "Logout": return "login";
            case "AddComment": return "comment";
            default: return "update";
        }
    }

    protected string GetActivityIcon(string action)
    {
        switch (action)
        {
            case "Create": return "fa-plus";
            case "Update": return "fa-edit";
            case "Delete": return "fa-trash";
            case "Login":  return "fa-sign-in-alt";
            case "Logout": return "fa-sign-out-alt";
            case "StatusChange": return "fa-exchange-alt";
            case "AddComment":   return "fa-comment";
            default: return "fa-circle";
        }
    }

    protected string FormatTime(object dt)
    {
        if (dt == DBNull.Value) return "Unknown";
        DateTime logTime = Convert.ToDateTime(dt);
        TimeSpan diff    = DateTime.Now - logTime;
        if (diff.TotalMinutes < 1)  return "Just now";
        if (diff.TotalMinutes < 60) return $"{(int)diff.TotalMinutes}m ago";
        if (diff.TotalHours   < 24) return $"{(int)diff.TotalHours}h ago";
        if (diff.TotalDays    < 7)  return $"{(int)diff.TotalDays}d ago";
        return logTime.ToString("dd MMM yyyy");
    }
}
