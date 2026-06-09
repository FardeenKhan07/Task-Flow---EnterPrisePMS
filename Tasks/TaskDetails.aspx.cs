using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Tasks_TaskDetails : Page
{
    private int _taskID = 0;

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
        if (!int.TryParse(Request.QueryString["id"], out _taskID) || _taskID == 0)
        { Response.Redirect("TaskList.aspx"); return; }

        if (!IsPostBack)
            LoadTask();
    }

    private void LoadTask()
    {
        DataRow t = TaskDAL.GetTaskByID(_taskID);
        if (t == null) { Response.Redirect("TaskList.aspx"); return; }

        litTitle.Text        = t["TaskTitle"].ToString();
        litTaskTitle.Text    = System.Web.HttpUtility.HtmlEncode(t["TaskTitle"].ToString());
        litPriority.Text     = t["Priority"].ToString();
        litPriorityClass.Text = t["Priority"].ToString().ToLower();
        litStatus.Text       = t["Status"].ToString();
        litStatusClass.Text  = t["Status"].ToString().ToLower();
        litProjectName.Text  = t["ProjectName"].ToString();
        litProjectID.Text    = t["ProjectID"].ToString();
        litDeptName.Text     = t["DeptName"].ToString();
        litDesc.Text         = t["Description"] != DBNull.Value
                                ? System.Web.HttpUtility.HtmlEncode(t["Description"].ToString()).Replace("\n","<br/>")
                                : "No description provided.";

        bool isOverdue = Convert.ToBoolean(t["IsOverdue"]);
        pnlOverdue.Visible = isOverdue;

        // Sidebar meta
        string assignee = t["AssigneeName"] != DBNull.Value ? t["AssigneeName"].ToString() : "Unassigned";
        litAssignee.Text        = assignee;
        litAssigneeInitials.Text = GetInitials(assignee);
        litAssignedBy.Text      = t["AssignedByName"] != DBNull.Value ? t["AssignedByName"].ToString() : "—";
        litStartDate.Text       = t["StartDate"] != DBNull.Value ? Convert.ToDateTime(t["StartDate"]).ToString("dd MMM yyyy") : "—";
        litDueDate.Text         = t["DueDate"]   != DBNull.Value ? Convert.ToDateTime(t["DueDate"]).ToString("dd MMM yyyy")   : "—";
        litEstHours.Text        = t["EstimatedHours"] != DBNull.Value ? t["EstimatedHours"] + " hrs" : "—";
        litActualHours.Text     = t["ActualHours"]    != DBNull.Value ? t["ActualHours"]    + " hrs" : "—";
        litCreated.Text         = Convert.ToDateTime(t["CreatedAt"]).ToString("dd MMM yyyy HH:mm");
        litUpdated.Text         = Convert.ToDateTime(t["UpdatedAt"]).ToString("dd MMM yyyy HH:mm");
        int pct                 = Convert.ToInt32(t["CompletionPercent"]);
        litPct.Text             = pct.ToString();
        taskProgress.Style["width"] = pct + "%";

        // ── Edit link (managers + assigned employee) ───────────────
        bool canEdit       = SessionHelper.RoleID <= 2 || Convert.ToInt32(t["AssignedTo"]) == SessionHelper.UserID;
        pnlEditBtn.Visible = canEdit;
        editLink.HRef      = $"TaskForm.aspx?id={_taskID}";

        // ── Status update panel ────────────────────────────────────
        pnlStatusUpdate.Visible = canEdit;
        PopulateStatusDropdown(t["Status"].ToString());
        txtPct.Text = pct.ToString();

        // ── Master breadcrumb ──────────────────────────────────────
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Tasks", t["TaskTitle"].ToString());

        // ── Comments ───────────────────────────────────────────────
        DataTable comments = TaskDAL.GetComments(_taskID);
        if (comments.Rows.Count == 0) pnlNoComments.Visible = true;
        else { rptComments.DataSource = comments; rptComments.DataBind(); }
        litCommentCount.Text = comments.Rows.Count.ToString();

        // ── Attachments ────────────────────────────────────────────
        DataTable attaches = TaskDAL.GetAttachments(_taskID);
        litAttachCount.Text = attaches.Rows.Count.ToString();
        if (attaches.Rows.Count == 0) pnlNoAttach.Visible = true;
        else { rptAttach.DataSource = attaches; rptAttach.DataBind(); }
    }

    private void PopulateStatusDropdown(string currentStatus)
    {
        ddlStatus.Items.Clear();
        bool isEmployee = SessionHelper.IsEmployee;
        // Employees can only move task forward
        ddlStatus.Items.Add(new ListItem("To Do",        "ToDo"));
        ddlStatus.Items.Add(new ListItem("In Progress",  "InProgress"));
        if (!isEmployee) ddlStatus.Items.Add(new ListItem("Under Review", "UnderReview"));
        ddlStatus.Items.Add(new ListItem("Done",         "Done"));
        if (ddlStatus.Items.FindByValue(currentStatus) != null)
            ddlStatus.SelectedValue = currentStatus;
    }

    protected void btnUpdateStatus_Click(object sender, EventArgs e)
    {
        string newStatus = ddlStatus.SelectedValue;
        int pct = int.TryParse(txtPct.Text, out int p) ? Math.Min(100, Math.Max(0, p)) : 0;
        if (newStatus == "Done") pct = 100;

        DataRow t = TaskDAL.GetTaskByID(_taskID);
        string oldStatus = t != null ? t["Status"].ToString() : "";

        TaskDAL.UpdateTaskStatus(_taskID, newStatus, pct);
        ActivityLogger.LogStatusChange(ActivityLogger.ENTITY_TASK, _taskID,
            t != null ? t["TaskTitle"].ToString() : "#" + _taskID, oldStatus, newStatus);

        // Notify assignedBy on completion
        if (newStatus == "Done" && t != null && t["AssignedBy"] != DBNull.Value)
        {
            int assignedBy = Convert.ToInt32(t["AssignedBy"]);
            NotificationHelper.NotifyTaskStatusChanged(assignedBy, _taskID,
                t["TaskTitle"].ToString(), newStatus, SessionHelper.UserID);
        }

        Session["SuccessMsg"] = $"Task status updated to '{newStatus}'.";
        Response.Redirect(Request.Url.ToString(), false);
    }

    protected void btnComment_Click(object sender, EventArgs e)
    {
        string text = txtComment.Text.Trim();
        if (string.IsNullOrEmpty(text)) return;

        TaskDAL.AddComment(_taskID, SessionHelper.UserID, text);
        ActivityLogger.Log(ActivityLogger.ADD_COMMENT, ActivityLogger.ENTITY_TASK, _taskID, "Comment added.");

        // Notify task owner if commenting as assignee
        DataRow t = TaskDAL.GetTaskByID(_taskID);
        if (t != null && t["AssignedBy"] != DBNull.Value && Convert.ToInt32(t["AssignedBy"]) != SessionHelper.UserID)
            NotificationHelper.NotifyNewComment(Convert.ToInt32(t["AssignedBy"]), SessionHelper.UserID,
                _taskID, t["TaskTitle"].ToString());

        txtComment.Text = "";
        Session["SuccessMsg"] = "Comment added.";
        Response.Redirect(Request.Url.ToString(), false);
    }

    protected void rptComments_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "DelComment")
        {
            TaskDAL.DeleteComment(int.Parse(e.CommandArgument.ToString()));
            Session["SuccessMsg"] = "Comment deleted.";
            Response.Redirect(Request.Url.ToString(), false);
        }
    }

    protected void btnUpload_Click(object sender, EventArgs e)
    {
        if (!fuAttach.HasFile) return;
        string err = FileHelper.ValidateFile(fuAttach.PostedFile);
        if (err != null) { Session["ErrorMsg"] = err; Response.Redirect(Request.Url.ToString(), false); return; }

        string path = FileHelper.SaveFile(fuAttach.PostedFile, "Tasks");
        if (path != null)
        {
            TaskDAL.AddAttachment(_taskID, SessionHelper.UserID, fuAttach.FileName,
                path, fuAttach.PostedFile.ContentLength, fuAttach.PostedFile.ContentType);
            ActivityLogger.Log(ActivityLogger.FILE_UPLOAD, ActivityLogger.ENTITY_TASK, _taskID, $"File uploaded: {fuAttach.FileName}");
            Session["SuccessMsg"] = "File uploaded.";
        }
        Response.Redirect(Request.Url.ToString(), false);
    }

    protected void rptAttach_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "DelAttach")
        {
            string[] parts = e.CommandArgument.ToString().Split('|');
            FileHelper.DeleteFile(parts[1]);
            TaskDAL.DeleteAttachment(int.Parse(parts[0]));
            Session["SuccessMsg"] = "File deleted.";
            Response.Redirect(Request.Url.ToString(), false);
        }
    }

    public string GetMyInitials() => GetInitials(SessionHelper.FullName);
    protected string GetInitials(string name)
    {
        string[] p = (name ?? "?").Split(' ');
        return p.Length >= 2 ? (p[0][0] + "" + p[p.Length-1][0]).ToUpper() : (name ?? "?").Substring(0,1).ToUpper();
    }
    protected string FormatTime(object dt)
    {
        if (dt == DBNull.Value) return "";
        TimeSpan diff = DateTime.Now - Convert.ToDateTime(dt);
        if (diff.TotalMinutes < 1)  return "just now";
        if (diff.TotalMinutes < 60) return $"{(int)diff.TotalMinutes}m ago";
        if (diff.TotalHours < 24)   return $"{(int)diff.TotalHours}h ago";
        return Convert.ToDateTime(dt).ToString("dd MMM yyyy");
    }
}
