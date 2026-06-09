using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;

public partial class Employee_MyReport : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 3); // Employee only

        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Reports", "My Performance");

        if (!IsPostBack)
            LoadReport();
    }

    private void LoadReport()
    {
        int userID = SessionHelper.UserID;
        string firstName = SessionHelper.FullName.Split(' ')[0];
        litPeriod.Text = "All Time · " + SessionHelper.FullName;
        litScoreGreeting.Text = "Hello, " + firstName + "!";

        // ── Task Status Counts ────────────────────────────────────────────────
        DataTable statusCounts = TaskDAL.GetTaskStatusCounts(userID: userID);

        int total = 0, done = 0, inProgress = 0, toDo = 0, review = 0;
        foreach (DataRow r in statusCounts.Rows)
        {
            int cnt = Convert.ToInt32(r["Cnt"]);
            total += cnt;
            string st = r["Status"].ToString();
            if (st == "Done")       done       = cnt;
            if (st == "InProgress") inProgress = cnt;
            if (st == "ToDo")       toDo       = cnt;
            if (st == "UnderReview") review    = cnt;
        }

        // Overdue count
        DataTable overdueDt = TaskDAL.GetOverdueTasks(userID: userID);
        int overdue = overdueDt.Rows.Count;

        // ── Performance Score (completion rate) ───────────────────────────────
        int score = total > 0 ? (int)Math.Round((double)done / total * 100) : 0;

        // KPI strip
        litKpiTotal.Text      = total.ToString();
        litKpiDone.Text       = done.ToString();
        litKpiInProgress.Text = inProgress.ToString();
        litKpiOverdue.Text    = overdue.ToString();

        // Score card
        litScoreVal.Text     = score.ToString();
        litScoreJS.Text      = score.ToString();
        litScoreTotal.Text   = total.ToString();
        litScoreDone.Text    = done.ToString();
        litScoreOverdue.Text = overdue.ToString();

        // Score tier
        string tierHtml;
        if (score >= 75)
            tierHtml = "<span class='score-tier tier-a'><i class='fas fa-trophy'></i> Excellent Performer</span>";
        else if (score >= 40)
            tierHtml = "<span class='score-tier tier-b'><i class='fas fa-star'></i> Good Progress</span>";
        else
            tierHtml = "<span class='score-tier tier-c'><i class='fas fa-exclamation-circle'></i> Needs Attention</span>";
        litScoreTier.Text = tierHtml;

        // ── Donut chart data ──────────────────────────────────────────────────
        var donutLabels = new List<string>();
        var donutVals   = new List<string>();
        if (toDo > 0)       { donutLabels.Add("'To Do'");       donutVals.Add(toDo.ToString()); }
        if (inProgress > 0) { donutLabels.Add("'In Progress'"); donutVals.Add(inProgress.ToString()); }
        if (review > 0)     { donutLabels.Add("'Under Review'"); donutVals.Add(review.ToString()); }
        if (done > 0)       { donutLabels.Add("'Done'");        donutVals.Add(done.ToString()); }
        if (overdue > 0)    { donutLabels.Add("'Overdue'");     donutVals.Add(overdue.ToString()); }
        if (donutLabels.Count == 0) { donutLabels.Add("'No Tasks'"); donutVals.Add("1"); }

        litDonutLabels.Text = string.Join(",", donutLabels);
        litDonutData.Text   = string.Join(",", donutVals);

        // ── Weekly Completion Trend (last 8 weeks) ────────────────────────────
        var weeklyLabels = new List<string>();
        var weeklyData   = new List<string>();

        DataTable weekly = GetWeeklyCompletionTrend(userID);
        foreach (DataRow r in weekly.Rows)
        {
            weeklyLabels.Add("'" + r["WeekLabel"].ToString() + "'");
            weeklyData.Add(r["CompletedCount"].ToString());
        }
        litWeeklyLabels.Text = weeklyLabels.Count > 0 ? string.Join(",", weeklyLabels) : "'W1','W2'";
        litWeeklyData.Text   = weeklyData.Count   > 0 ? string.Join(",", weeklyData)   : "0,0";

        // ── Full task history ─────────────────────────────────────────────────
        DataTable allTasks = TaskDAL.GetTasksByAssignee(userID);
        litTaskCount.Text = allTasks.Rows.Count.ToString();

        if (allTasks.Rows.Count > 0)
        {
            rptAllTasks.DataSource = allTasks;
            rptAllTasks.DataBind();
        }
    }

    /// <summary>
    /// Fetches completed task counts grouped by calendar week for the last 8 weeks.
    /// </summary>
    private DataTable GetWeeklyCompletionTrend(int userID)
    {
        string sql = @"
            SELECT
                'Wk ' + CAST(DATEPART(WEEK, ISNULL(UpdatedAt, CreatedAt)) AS VARCHAR) AS WeekLabel,
                COUNT(*) AS CompletedCount
            FROM tblTasks
            WHERE AssignedTo = @UserID
              AND Status IN ('Done','Completed')
              AND ISNULL(UpdatedAt, CreatedAt) >= DATEADD(WEEK, -8, GETDATE())
            GROUP BY DATEPART(WEEK, ISNULL(UpdatedAt, CreatedAt)),
                     DATEPART(YEAR,  ISNULL(UpdatedAt, CreatedAt))
            ORDER BY DATEPART(YEAR, ISNULL(UpdatedAt, CreatedAt)),
                     DATEPART(WEEK, ISNULL(UpdatedAt, CreatedAt))";

        return DBHelper.ExecuteQuery(sql, new[] {
            new SqlParameter("@UserID", userID)
        });
    }
}
