using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Tasks_TaskList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Tasks", "Task List");
        pnlAddBtn.Visible = SessionHelper.RoleID <= 2;

        if (!IsPostBack) LoadTasks();
    }

    private void LoadTasks()
    {
        string status   = ddlStatus.SelectedValue;
        string priority = ddlPriority.SelectedValue;
        string show     = ddlAssigned.SelectedValue;

        DataTable all;
        if (SessionHelper.IsEmployee || show == "mine")
            all = TaskDAL.GetTasksByAssignee(SessionHelper.UserID,
                    string.IsNullOrEmpty(status) ? null : status);
        else if (SessionHelper.IsManager)
            all = TaskDAL.GetTasksByDept(SessionHelper.DeptID,
                    string.IsNullOrEmpty(status) ? null : status);
        else
        {
            all = DBHelper.ExecuteQuery(@"
                SELECT t.TaskID, t.TaskTitle, t.Priority, t.Status, t.DueDate,
                       t.CompletionPercent, t.UpdatedAt,
                       p.ProjectName, p.ProjectCode, d.DeptName,
                       ua.FullName AS AssigneeName,
                       CASE WHEN t.DueDate < GETDATE() AND t.Status<>'Done' THEN 1 ELSE 0 END AS IsOverdue,
                       (SELECT COUNT(*) FROM tblTaskComments c WHERE c.TaskID=t.TaskID) AS CommentCount
                FROM  tblTasks t
                INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID
                INNER JOIN tblDepartments d ON d.DeptID=p.DeptID
                LEFT JOIN tblUsers ua ON ua.UserID=t.AssignedTo
                ORDER BY t.DueDate ASC");
        }

        // In-memory filter for priority & overdue
        if (!string.IsNullOrEmpty(priority))
        {
            DataView dv = all.DefaultView;
            dv.RowFilter = $"Priority = '{priority}'";
            all = dv.ToTable();
        }

        if (show == "overdue")
        {
            DataView dv = all.DefaultView;
            dv.RowFilter = "IsOverdue = 1";
            all = dv.ToTable();
        }

        litCount.Text      = all.Rows.Count.ToString();
        rptTasks.DataSource = all;
        rptTasks.DataBind();
    }

    protected void ApplyFilter(object s, EventArgs e) { LoadTasks(); }
    protected void btnReset_Click(object s, EventArgs e)
    {
        ddlStatus.SelectedIndex   = 0;
        ddlPriority.SelectedIndex = 0;
        ddlAssigned.SelectedIndex = 0;
        LoadTasks();
    }

    protected string GetInitials(object nameObj)
    {
        if (nameObj == DBNull.Value || nameObj == null) return "?";
        string[] p = nameObj.ToString().Split(' ');
        return p.Length >= 2 ? (p[0][0] + "" + p[p.Length-1][0]).ToUpper() : nameObj.ToString().Substring(0,1).ToUpper();
    }
}
