using System;
using System.Data;
using System.Text;
using System.Web.UI;

public partial class Reports_Reports : Page
{
    protected string PSLabels = "", PSData = "";
    protected string TSLabels = "", TSData = "";
    protected string DPLabels = "", DPData = "";

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1, 2);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Reports", "Reports & Analytics");

        if (!IsPostBack)
        {
            LoadDeptFilter();
            LoadAll();
        }
    }

    private void LoadDeptFilter()
    {
        ddlDept.Items.Clear();

        if (SessionHelper.IsUnitHead)
        {
            DataTable depts = DepartmentDAL.GetActiveDepartments();
            ddlDept.Items.Add(new System.Web.UI.WebControls.ListItem("All Departments", "0"));
            foreach (DataRow r in depts.Rows)
                ddlDept.Items.Add(new System.Web.UI.WebControls.ListItem(r["DeptName"].ToString(), r["DeptID"].ToString()));
        }
        else
        {
            // For managers, just put their own department in the dropdown and disable it
            ddlDept.Items.Add(new System.Web.UI.WebControls.ListItem(SessionHelper.DeptName, SessionHelper.DeptID.ToString()));
            ddlDept.SelectedValue = SessionHelper.DeptID.ToString();
            ddlDept.Enabled = false;
        }
    }

    private void LoadAll()
    {
        int? deptID = null;
        if (SessionHelper.IsManager)
            deptID = SessionHelper.DeptID;
        else if (ddlDept.SelectedValue != "0")
            deptID = int.Parse(ddlDept.SelectedValue);

        string status = ddlStatus.SelectedValue;

        // ── Project Progress Repeater ──────────────────────────────
        DataTable progress = ReportDAL.GetProjectProgressReport(deptID, string.IsNullOrEmpty(status) ? null : status);
        EnsureColumns(progress, "ProjectCode", "TotalTasks", "DoneTasks", "OverdueTasks",
                                "TotalEstHours", "TotalActualHours", "DurationDays", "Budget",
                                "DeptName", "Priority", "Status", "CompletionPercent", "IsOverdue");
        rptProgress.DataSource = progress;
        rptProgress.DataBind();

        // ── Employee Performance Repeater ──────────────────────────
        DataTable perf = ReportDAL.GetEmployeePerformanceReport(deptID);
        EnsureColumns(perf, "FullName", "Email", "DeptName", "TotalAssigned",
                            "Completed", "InProgress", "Overdue",
                            "TotalEstHours", "TotalActualHours", "CompletionRate");
        rptPerformance.DataSource = perf;
        rptPerformance.DataBind();

        // ── Department Summary Repeater ────────────────────────────
        DataTable deptSum = ReportDAL.GetDepartmentSummaryReport();
        EnsureColumns(deptSum, "DeptName", "DeptCode", "TotalProjects",
                               "ActiveProjects", "CompletedProjects", "OnHoldProjects",
                               "TeamSize", "TotalTasks", "DoneTasks", "TotalBudget", "AvgCompletion");
        rptDeptSummary.DataSource = deptSum;
        rptDeptSummary.DataBind();

        // ── Overdue Repeater ───────────────────────────────────────
        DataTable overdue = ReportDAL.GetOverdueReport(deptID);
        EnsureColumns(overdue, "ItemType", "EntityName", "DeptName",
                               "Priority", "Status", "DueDate", "DaysOverdue", "ResponsiblePerson");
        rptOverdue.DataSource = overdue;
        rptOverdue.DataBind();

        // ── Project Status chart ───────────────────────────────────
        DataTable ps = ProjectDAL.GetProjectStatusCounts(deptID);
        var psL = new StringBuilder(); var psD = new StringBuilder();
        foreach (DataRow r in ps.Rows)
        {
            if (psL.Length > 0) { psL.Append(","); psD.Append(","); }
            psL.Append($"'{r["Status"]}'"); psD.Append(r["Cnt"]);
        }
        PSLabels = psL.ToString(); PSData = psD.ToString();

        // ── Task Status chart ──────────────────────────────────────
        DataTable ts = TaskDAL.GetTaskStatusCounts(deptID: deptID);
        var tsL = new StringBuilder(); var tsD = new StringBuilder();
        foreach (DataRow r in ts.Rows)
        {
            if (tsL.Length > 0) { tsL.Append(","); tsD.Append(","); }
            tsL.Append($"'{r["Status"]}'"); tsD.Append(r["Cnt"]);
        }
        TSLabels = tsL.ToString(); TSData = tsD.ToString();

        // ── Dept Progress chart ────────────────────────────────────
        var dpL = new StringBuilder(); var dpD = new StringBuilder();
        foreach (DataRow r in deptSum.Rows)
        {
            if (dpL.Length > 0) { dpL.Append(","); dpD.Append(","); }
            dpL.Append($"'{r["DeptCode"]}'");
            dpD.Append(string.Format("{0:0}", r["AvgCompletion"]));
        }
        DPLabels = dpL.ToString(); DPData = dpD.ToString();
    }

    /// <summary>
    /// Adds any missing columns to the DataTable so Eval() in Repeaters never throws.
    /// The live DB stored procedures may be older than the code — this bridges the gap.
    /// </summary>
    private static void EnsureColumns(DataTable dt, params string[] columns)
    {
        foreach (string col in columns)
            if (!dt.Columns.Contains(col))
                dt.Columns.Add(col, typeof(string));
    }

    protected void ApplyFilter(object s, EventArgs e) { LoadAll(); }

    protected void btnReset_Click(object s, EventArgs e)
    {
        if (!SessionHelper.IsManager) ddlDept.SelectedIndex = 0;
        ddlStatus.SelectedIndex = 0;
        LoadAll();
    }

    protected void btnExport_Click(object sender, EventArgs e)
    {
        int? deptID = SessionHelper.IsManager ? (int?)SessionHelper.DeptID
                    : ddlDept.SelectedValue != "0" ? (int?)int.Parse(ddlDept.SelectedValue) : null;

        DataTable dt = ReportDAL.GetProjectProgressReport(deptID);
        EnsureColumns(dt, "ProjectCode", "DeptName", "Status", "Priority",
                          "CompletionPercent", "TotalTasks", "DoneTasks", "OverdueTasks",
                          "TotalEstHours", "TotalActualHours", "DurationDays", "Budget");

        var sb = new StringBuilder();
        sb.AppendLine("ProjectName,ProjectCode,Department,Status,Priority,CompletionPercent,TotalTasks,DoneTasks,OverdueTasks,TotalEstHours,TotalActualHours,DurationDays,Budget");
        foreach (DataRow r in dt.Rows)
            sb.AppendLine(string.Join(",", new[]{
                Q(r["ProjectName"]), Q(r["ProjectCode"]), Q(r["DeptName"]), Q(r["Status"]),
                Q(r["Priority"]), r["CompletionPercent"].ToString(),
                r["TotalTasks"].ToString(), r["DoneTasks"].ToString(), r["OverdueTasks"].ToString(),
                r["TotalEstHours"].ToString(), r["TotalActualHours"].ToString(),
                r["DurationDays"].ToString(),
                r["Budget"] != DBNull.Value ? r["Budget"].ToString() : ""
            }));

        Response.Clear();
        Response.ContentType = "text/csv";
        Response.AddHeader("Content-Disposition", $"attachment; filename=ProjectReport_{DateTime.Now:yyyyMMdd}.csv");
        Response.Write(sb.ToString());
        Response.End();
    }

    private string Q(object val) => val == null || val == DBNull.Value ? "" :
        "\"" + val.ToString().Replace("\"","\"\"") + "\"";
}
