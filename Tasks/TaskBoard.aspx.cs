using System;
using System.Data;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Tasks_TaskBoard : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Tasks", "Task Board");

        pnlAddBtn.Visible = SessionHelper.RoleID <= 2;

        if (!IsPostBack)
        {
            LoadProjectFilter();
            LoadBoard();
        }
    }

    private void LoadProjectFilter()
    {
        DataTable projects;
        if (SessionHelper.IsEmployee)
        {
            const string sql = @"SELECT DISTINCT p.ProjectID, p.ProjectName FROM tblTasks t
                                 INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
                                 WHERE t.AssignedTo = @UID ORDER BY p.ProjectName";
            projects = DBHelper.ExecuteQuery(sql, new[] { new System.Data.SqlClient.SqlParameter("@UID", SessionHelper.UserID) });
        }
        else if (SessionHelper.IsManager)
            projects = ProjectDAL.GetProjectsByDept(SessionHelper.DeptID);
        else
            projects = DBHelper.ExecuteQuery("SELECT ProjectID, ProjectName FROM tblProjects WHERE Status <> 'Cancelled' ORDER BY ProjectName");

        ddlProject.Items.Clear();
        ddlProject.Items.Add(new ListItem("All Projects", "0"));
        foreach (DataRow r in projects.Rows)
            ddlProject.Items.Add(new ListItem(r["ProjectName"].ToString(), r["ProjectID"].ToString()));
    }

    private void LoadBoard()
    {
        int? projectID = ddlProject.SelectedValue != "0" ? (int?)int.Parse(ddlProject.SelectedValue) : null;

        DataTable allTasks;
        if (projectID.HasValue)
            allTasks = TaskDAL.GetTasksByProject(projectID.Value);
        else if (SessionHelper.IsEmployee)
            allTasks = TaskDAL.GetTasksByAssignee(SessionHelper.UserID);
        else if (SessionHelper.IsManager)
            allTasks = TaskDAL.GetTasksByDept(SessionHelper.DeptID);
        else
            allTasks = TaskDAL.GetAllTasksForBoard(); // Unit Head — DAL method, no inline SQL

        // Split by status
        DataTable todo = Filter(allTasks, "ToDo");
        DataTable ip   = Filter(allTasks, "InProgress");
        DataTable rev  = Filter(allTasks, "UnderReview");
        DataTable done = Filter(allTasks, "Done");

        int todoCount = todo.Rows.Count, ipCount = ip.Rows.Count,
            revCount  = rev.Rows.Count, doneCount = done.Rows.Count;

        litTodo.Text = litTodoCol.Text = todoCount.ToString();
        litInProg.Text = litIPCol.Text = ipCount.ToString();
        litReview.Text = litReviewCol.Text = revCount.ToString();
        litDone.Text = litDoneCol.Text = doneCount.ToString();

        rptTodo.DataSource       = todo; rptTodo.DataBind();
        rptInProgress.DataSource = ip;   rptInProgress.DataBind();
        rptReview.DataSource     = rev;  rptReview.DataBind();
        rptDone.DataSource       = done; rptDone.DataBind();
    }

    protected void ddlProject_Changed(object s, EventArgs e) { LoadBoard(); }

    private DataTable Filter(DataTable dt, string status)
    {
        DataView dv = dt.DefaultView;
        dv.RowFilter = $"Status = '{status}'";
        return dv.ToTable();
    }

    protected string BuildCard(object dataItem)
    {
        DataRowView row     = (DataRowView)dataItem;
        int    taskID       = Convert.ToInt32(row["TaskID"]);
        string title        = System.Web.HttpUtility.HtmlEncode(row["TaskTitle"].ToString());
        string priority     = row["Priority"].ToString().ToLower();
        string assignee     = row["AssigneeName"] != DBNull.Value ? row["AssigneeName"].ToString() : "Unassigned";
        bool   isOverdue    = Convert.ToBoolean(row["IsOverdue"]);
        string project      = row.Row.Table.Columns.Contains("ProjectName") && row["ProjectName"] != DBNull.Value
                                ? row["ProjectName"].ToString() : "";
        string dueText      = row["DueDate"] != DBNull.Value
                                ? Convert.ToDateTime(row["DueDate"]).ToString("dd MMM")
                                : "No due date";
        int    pct          = Convert.ToInt32(row["CompletionPercent"]);
        string commentCount = row.Row.Table.Columns.Contains("CommentCount") ? row["CommentCount"].ToString() : "0";
        string initials     = GetInitials(assignee);
        string detailUrl    = Page.ResolveUrl("~/Tasks/TaskDetails.aspx") + "?id=" + taskID;

        var sb = new StringBuilder();
        sb.Append($@"<div class='kanban-card priority-{priority}' data-taskid='{taskID}' onclick=""window.location='{detailUrl}'"" title='Click to view details'>
            <div class='d-flex justify-content-between mb-1'>
                <span class='badge-priority priority-{priority}' style='font-size:10px;'>{row["Priority"]}</span>
                {(isOverdue ? "<span class='text-danger' style='font-size:10px;font-weight:700;'><i class='fas fa-exclamation-circle'></i> Overdue</span>" : "")}
            </div>
            <div class='kanban-card-title'>{title}</div>
            {(project != "" ? $"<div class='fs-12 text-muted mb-1'><i class='fas fa-folder mr-1'></i>{System.Web.HttpUtility.HtmlEncode(project)}</div>" : "")}
            <div class='progress mb-2' style='height:4px;'><div class='progress-bar bg-primary' style='width:{pct}%'></div></div>
            <div class='kanban-card-meta'>
                <div class='kanban-card-due {(isOverdue ? "overdue" : "")}'>
                    <i class='far fa-clock'></i> {dueText}
                </div>
                <div class='d-flex align-items-center' style='gap:6px;'>
                    <span class='fs-12 text-muted'><i class='fas fa-comment'></i> {commentCount}</span>
                    <div class='kanban-assignee' title='{System.Web.HttpUtility.HtmlEncode(assignee)}'>{initials}</div>
                </div>
            </div>
        </div>");
        return sb.ToString();
    }

    private string GetInitials(string name)
    {
        string[] p = (name ?? "?").Split(' ');
        return p.Length >= 2 ? (p[0][0] + "" + p[p.Length-1][0]).ToUpper() : name.Substring(0,1).ToUpper();
    }
}
