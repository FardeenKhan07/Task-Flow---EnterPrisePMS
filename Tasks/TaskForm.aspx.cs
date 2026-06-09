using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Tasks_TaskForm : Page
{
    private int _taskID = 0, _projectID = 0;
    private bool _isEdit = false;

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1, 2);

        if (int.TryParse(Request.QueryString["id"], out _taskID) && _taskID > 0)
            _isEdit = true;
        int.TryParse(Request.QueryString["projectID"], out _projectID);

        var master = Master as MasterPage;
        if (master != null)
            master.SetBreadcrumb("Tasks", _isEdit ? "Edit Task" : "New Task");

        if (!IsPostBack)
        {
            LoadProjects();
            if (_projectID > 0)
            {
                if (ddlProject.Items.FindByValue(_projectID.ToString()) != null)
                    ddlProject.SelectedValue = _projectID.ToString();
                LoadAssignees(_projectID);
            }
            if (_isEdit)
            {
                litTitle.Text = litHeading.Text = "Edit Task";
                btnSave.Text  = "Save Changes";
                hfTaskID.Value = _taskID.ToString();
                LoadTaskData();
            }
            else
            {
                txtStart.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtDue.Text   = DateTime.Today.AddDays(7).ToString("yyyy-MM-dd");
            }
        }
    }

    private void LoadProjects()
    {
        DataTable projects = SessionHelper.IsManager
            ? ProjectDAL.GetProjectsByDept(SessionHelper.DeptID)
            : DBHelper.ExecuteQuery("SELECT ProjectID, ProjectName FROM tblProjects WHERE Status <> 'Cancelled' ORDER BY ProjectName");

        ddlProject.Items.Clear();
        ddlProject.Items.Add(new ListItem("— Select Project —", ""));
        foreach (DataRow r in projects.Rows)
            ddlProject.Items.Add(new ListItem(r["ProjectName"].ToString(), r["ProjectID"].ToString()));
    }

    private void LoadAssignees(int projectID)
    {
        DataRow proj = ProjectDAL.GetProjectByID(projectID);
        if (proj == null) return;
        int deptID = Convert.ToInt32(proj["DeptID"]);

        DataTable emps = UserDAL.GetEmployeesByDept(deptID);
        ddlAssignee.Items.Clear();
        ddlAssignee.Items.Add(new ListItem("— Unassigned —", ""));
        foreach (DataRow r in emps.Rows)
            ddlAssignee.Items.Add(new ListItem(r["FullName"].ToString(), r["UserID"].ToString()));
    }

    private void LoadTaskData()
    {
        DataRow t = TaskDAL.GetTaskByID(_taskID);
        if (t == null) { Response.Redirect("TaskList.aspx"); return; }

        txtTitle.Text = t["TaskTitle"].ToString();
        txtDesc.Text  = t["Description"] != DBNull.Value ? t["Description"].ToString() : "";
        txtStart.Text = t["StartDate"] != DBNull.Value ? Convert.ToDateTime(t["StartDate"]).ToString("yyyy-MM-dd") : "";
        txtDue.Text   = t["DueDate"]   != DBNull.Value ? Convert.ToDateTime(t["DueDate"]).ToString("yyyy-MM-dd")   : "";
        txtEstHours.Text = t["EstimatedHours"] != DBNull.Value ? t["EstimatedHours"].ToString() : "";

        if (ddlProject.Items.FindByValue(t["ProjectID"].ToString()) != null)
            ddlProject.SelectedValue = t["ProjectID"].ToString();
        LoadAssignees(Convert.ToInt32(t["ProjectID"]));

        if (t["AssignedTo"] != DBNull.Value)
        {
            string uid = t["AssignedTo"].ToString();
            if (ddlAssignee.Items.FindByValue(uid) != null)
                ddlAssignee.SelectedValue = uid;
        }
        if (ddlPriority.Items.FindByValue(t["Priority"].ToString()) != null)
            ddlPriority.SelectedValue = t["Priority"].ToString();
        if (ddlStatus.Items.FindByValue(t["Status"].ToString()) != null)
            ddlStatus.SelectedValue = t["Status"].ToString();
    }

    protected void ddlProject_Changed(object sender, EventArgs e)
    {
        if (!string.IsNullOrEmpty(ddlProject.SelectedValue))
            LoadAssignees(int.Parse(ddlProject.SelectedValue));
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string title    = txtTitle.Text.Trim();
        int    projectID = int.Parse(ddlProject.SelectedValue);
        int?   assignedTo = string.IsNullOrEmpty(ddlAssignee.SelectedValue)
                            ? (int?)null : int.Parse(ddlAssignee.SelectedValue);
        string priority = ddlPriority.SelectedValue;
        string status   = ddlStatus.SelectedValue;
        DateTime? start = string.IsNullOrEmpty(txtStart.Text) ? (DateTime?)null : DateTime.Parse(txtStart.Text);
        DateTime? due   = string.IsNullOrEmpty(txtDue.Text)   ? (DateTime?)null : DateTime.Parse(txtDue.Text);
        decimal? est    = decimal.TryParse(txtEstHours.Text, out decimal h) ? h : (decimal?)null;
        string desc     = txtDesc.Text.Trim();

        if (due.HasValue && start.HasValue && due < start)
        {
            pnlError.Visible = true;
            litError.Text    = "Due date cannot be before start date.";
            return;
        }

        if (_isEdit)
        {
            DataRow old = TaskDAL.GetTaskByID(_taskID);
            TaskDAL.UpdateTask(_taskID, title, desc, assignedTo, priority, status, start, due,
                old != null ? Convert.ToInt32(old["CompletionPercent"]) : 0, est,
                old != null && old["ActualHours"] != DBNull.Value ? (decimal?)Convert.ToDecimal(old["ActualHours"]) : null);
            ActivityLogger.LogTask(ActivityLogger.UPDATE, _taskID, title);
            Session["SuccessMsg"] = $"Task '{title}' updated.";
            Response.Redirect($"TaskDetails.aspx?id={_taskID}");
        }
        else
        {
            int newID = TaskDAL.CreateTask(projectID, title, desc, assignedTo, SessionHelper.UserID,
                priority, status, start, due, est);
            ActivityLogger.LogTask(ActivityLogger.CREATE, newID, title);

            // Notify assignee
            if (assignedTo.HasValue)
            {
                DataRow proj = ProjectDAL.GetProjectByID(projectID);
                string projName = proj != null ? proj["ProjectName"].ToString() : "#" + projectID;
                string dueStr   = due.HasValue ? due.Value.ToString("dd MMM yyyy") : "—";
                NotificationHelper.NotifyTaskAssigned(assignedTo.Value, SessionHelper.UserID, newID, title, projName);
            }

            Session["SuccessMsg"] = $"Task '{title}' created.";
            Response.Redirect($"TaskDetails.aspx?id={newID}");
        }
    }
}
