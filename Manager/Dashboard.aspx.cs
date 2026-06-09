using System;
using System.Data;
using System.Text;
using System.Web.UI;

public partial class Manager_Dashboard : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 2); // Manager only

        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Main", "Dashboard");

        if (!IsPostBack)
            LoadDashboard();
    }

    private void LoadDashboard()
    {
        int deptID = SessionHelper.DeptID;
        litDeptHeader.Text = $"{SessionHelper.DeptName} Department Overview";

        // ── Project stats (DAL) ───────────────────────────────────
        litTotalProjects.Text  = ProjectDAL.GetProjectCount(deptID: deptID).ToString();
        litActiveProjects.Text = ProjectDAL.GetProjectCount("Active", deptID).ToString();

        // ── Task stats (DAL — no inline SQL) ──────────────────────
        litOpenTasks.Text    = TaskDAL.GetOpenTaskCount(deptID).ToString();
        litOverdueTasks.Text = TaskDAL.GetOverdueTasks(deptID: deptID).Rows.Count.ToString();

        // ── Task Status chart ─────────────────────────────────────
        DataTable taskStatus = TaskDAL.GetTaskStatusCounts(deptID: deptID);
        var tsLabels = new StringBuilder();
        var tsData   = new StringBuilder();
        foreach (DataRow r in taskStatus.Rows)
        {
            if (tsLabels.Length > 0) { tsLabels.Append(","); tsData.Append(","); }
            tsLabels.Append($"'{r["Status"]}'");
            tsData.Append(r["Cnt"]);
        }
        litTaskStatusLabels.Text = tsLabels.ToString();
        litTaskStatusData.Text   = tsData.ToString();

        // ── Team Workload chart ───────────────────────────────────
        DataTable workload = TaskDAL.GetTeamWorkload(deptID);
        var wLabels = new StringBuilder();
        var wToDo   = new StringBuilder();
        var wIP     = new StringBuilder();
        var wReview = new StringBuilder();

        foreach (DataRow r in workload.Rows)
        {
            if (wLabels.Length > 0) { wLabels.Append(","); wToDo.Append(","); wIP.Append(","); wReview.Append(","); }
            string firstName = r["FullName"].ToString().Split(' ')[0];
            wLabels.Append($"'{firstName}'");
            wToDo.Append(r["ToDo"]);
            wIP.Append(r["InProgress"]);
            wReview.Append(r["UnderReview"]);
        }
        litWorkloadLabels.Text = wLabels.ToString();
        litWorkloadToDo.Text   = wToDo.ToString();
        litWorkloadIP.Text     = wIP.ToString();
        litWorkloadReview.Text = wReview.ToString();

        // ── My Projects ───────────────────────────────────────────────────────────────
        DataTable projects = ProjectDAL.GetRecentProjects(10, deptID);
        // Defensive: older DB SP may not return ProjectCode — add it to avoid DataBinding crash
        if (!projects.Columns.Contains("ProjectCode"))
            projects.Columns.Add("ProjectCode", typeof(string));
        rptProjects.DataSource = projects;
        rptProjects.DataBind();

        // ── Upcoming Deadlines ────────────────────────────────────
        DataTable deadlines = TaskDAL.GetUpcomingDeadlines(7, deptID: deptID);
        if (deadlines.Rows.Count == 0)
            pnlNoDeadlines.Visible = true;
        else
        {
            rptDeadlines.DataSource = deadlines;
            rptDeadlines.DataBind();
        }
    }
}
