using System;
using System.Data;
using System.Web.UI;

public partial class Employee_Dashboard : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 3); // Employee only

        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Main", "Dashboard");

        if (!IsPostBack)
            LoadDashboard();
    }

    private void LoadDashboard()
    {
        int userID = SessionHelper.UserID;
        litName.Text = SessionHelper.FullName.Split(' ')[0]; // First name

        // ── Task counts ───────────────────────────────────────────
        DataTable statusCounts = TaskDAL.GetTaskStatusCounts(userID: userID);
        int total = 0, inProgress = 0, done = 0;
        foreach (DataRow r in statusCounts.Rows)
        {
            int cnt = Convert.ToInt32(r["Cnt"]);
            total += cnt;
            if (r["Status"].ToString() == "InProgress") inProgress = cnt;
            if (r["Status"].ToString() == "Done")       done       = cnt;
        }
        litTotal.Text      = total.ToString();
        litInProgress.Text = inProgress.ToString();
        litDone.Text       = done.ToString();

        DataTable overdueDt = TaskDAL.GetOverdueTasks(userID: userID);
        litOverdue.Text = overdueDt.Rows.Count.ToString();

        // ── Donut chart data for personal status ─────────────────────────
        var donutLabels = new System.Collections.Generic.List<string>();
        var donutVals   = new System.Collections.Generic.List<string>();
        int toDo = 0, review = 0;
        foreach (System.Data.DataRow r in statusCounts.Rows)
        {
            int cnt2 = System.Convert.ToInt32(r["Cnt"]);
            string st = r["Status"].ToString();
            if (st == "ToDo")        toDo   += cnt2;
            if (st == "UnderReview") review += cnt2;
        }
        if (toDo > 0)       { donutLabels.Add("'To Do'");       donutVals.Add(toDo.ToString()); }
        if (inProgress > 0) { donutLabels.Add("'In Progress'"); donutVals.Add(inProgress.ToString()); }
        if (review > 0)     { donutLabels.Add("'Review'");      donutVals.Add(review.ToString()); }
        if (done > 0)       { donutLabels.Add("'Done'");        donutVals.Add(done.ToString()); }
        int ov = overdueDt.Rows.Count;
        if (ov > 0)         { donutLabels.Add("'Overdue'");     donutVals.Add(ov.ToString()); }
        if (donutLabels.Count == 0) { donutLabels.Add("'No Tasks'"); donutVals.Add("1"); }
        litEmpDonutLabels.Text = string.Join(",", donutLabels);
        litEmpDonutData.Text   = string.Join(",", donutVals);

        // ── Task list (non-done first) ────────────────────────────
        DataTable tasks = TaskDAL.GetTasksByAssignee(userID);
        if (tasks.Rows.Count == 0)
            pnlNoTasks.Visible = true;
        else
        {
            rptTasks.DataSource = tasks;
            rptTasks.DataBind();
        }

        // ── Due soon ──────────────────────────────────────────────
        DataTable dueSoon = TaskDAL.GetUpcomingDeadlines(7, userID: userID);
        if (dueSoon.Rows.Count == 0)
            pnlNoDue.Visible = true;
        else
        {
            rptDueSoon.DataSource = dueSoon;
            rptDueSoon.DataBind();
        }
    }
}
