using System;
using System.Data;
using System.Text;
using System.Web.UI;

public partial class Projects_ProjectDetails : Page
{
    private int _projectID = 0;

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
        if (!int.TryParse(Request.QueryString["id"], out _projectID) || _projectID == 0)
        { Response.Redirect("ProjectList.aspx"); return; }

        if (!IsPostBack)
            LoadProject();
    }

    private void LoadProject()
    {
        DataRow p = ProjectDAL.GetProjectByID(_projectID);
        if (p == null) { Response.Redirect("ProjectList.aspx"); return; }

        // ── Header ────────────────────────────────────────────────
        litTitle.Text        = p["ProjectName"].ToString();
        litProjectName.Text  = p["ProjectName"].ToString();
        litCode.Text         = p["ProjectCode"].ToString();
        litDeptName.Text     = p["DeptName"].ToString();
        litPriority.Text     = p["Priority"].ToString();
        litPriorityClass.Text = p["Priority"].ToString().ToLower();
        litStatus.Text       = p["Status"].ToString();
        litStatusClass.Text  = p["Status"].ToString().ToLower();
        litCreatedBy.Text    = p["CreatedByName"].ToString();
        litDates.Text        = $"{Convert.ToDateTime(p["StartDate"]):dd MMM yyyy} → {Convert.ToDateTime(p["EndDate"]):dd MMM yyyy}";
        litDescription.Text  = p["Description"] != DBNull.Value ? p["Description"].ToString() : "No description provided.";

        // ── Progress ──────────────────────────────────────────────
        int pct = Convert.ToInt32(p["CompletionPercent"]);
        litPct.Text              = pct.ToString();
        mainProgress.Style["width"] = pct + "%";
        litTotalTasks.Text       = p["TotalTasks"].ToString();
        litDoneTasks.Text        = p["DoneTasks"].ToString();
        litIPTasks.Text          = p["InProgressTasks"].ToString();
        litBudget.Text           = p["Budget"] != DBNull.Value
                                    ? "₹" + string.Format("{0:N0}", p["Budget"])
                                    : "—";

        // ── Status dropdown ───────────────────────────────────────
        bool canEdit           = SessionHelper.RoleID <= 2;
        pnlStatusUpdate.Visible = canEdit;
        pnlEditBtn.Visible      = canEdit;
        pnlAddTask.Visible      = canEdit;
        pnlUploadBtn.Visible    = canEdit;
        editLink.HRef          = $"ProjectForm.aspx?id={_projectID}";
        addTaskLink.HRef       = $"../Tasks/TaskForm.aspx?projectID={_projectID}";
        ganttFullLink.HRef     = $"GanttChart.aspx?id={_projectID}";

        if (ddlStatus.Items.FindByValue(p["Status"].ToString()) != null)
            ddlStatus.SelectedValue = p["Status"].ToString();

        // ── Master Breadcrumb ─────────────────────────────────────
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Projects", p["ProjectName"].ToString());

        // ── Tasks ─────────────────────────────────────────────────
        DataTable tasks = TaskDAL.GetTasksByProject(_projectID);
        litTaskCount.Text      = tasks.Rows.Count.ToString();
        rptTasks.DataSource    = tasks;
        rptTasks.DataBind();

        // ── Files ─────────────────────────────────────────────────
        DataTable files = ProjectDAL.GetProjectAttachments(_projectID);
        litFileCount.Text = files.Rows.Count.ToString();
        if (files.Rows.Count == 0) pnlNoFiles.Visible = true;
        else { rptFiles.DataSource = files; rptFiles.DataBind(); }

        // ── Gantt Data ────────────────────────────────────────────
        DataTable ganttDt = ProjectDAL.GetTasksForGantt(_projectID);
        var sb = new StringBuilder();
        int i  = 0;
        foreach (DataRow r in ganttDt.Rows)
        {
            if (i++ > 0) sb.Append(",");
            DateTime sd = r["StartDate"] != DBNull.Value ? Convert.ToDateTime(r["StartDate"]) : DateTime.Today;
            DateTime ed = r["DueDate"]   != DBNull.Value ? Convert.ToDateTime(r["DueDate"])   : sd.AddDays(7);
            int dur     = Math.Max(1, (ed - sd).Days);
            sb.Append($"{{id:{r["TaskID"]},text:\"{Escape(r["TaskTitle"].ToString())}\",start_date:\"{sd:yyyy-MM-dd}\",duration:{dur},progress:{Convert.ToInt32(r["CompletionPercent"])/100.0}}}");
        }
        litGanttData.Text = sb.ToString();
    }

    protected void btnUpdateStatus_Click(object sender, EventArgs e)
    {
        string newStatus = ddlStatus.SelectedValue;
        DataRow p        = ProjectDAL.GetProjectByID(_projectID);
        string oldStatus = p != null ? p["Status"].ToString() : "";

        ProjectDAL.UpdateStatus(_projectID, newStatus);
        ActivityLogger.LogStatusChange(ActivityLogger.ENTITY_PROJECT, _projectID,
            p != null ? p["ProjectName"].ToString() : "#" + _projectID, oldStatus, newStatus);

        if (p != null && newStatus == "Completed")
        {
            // Notify manager and unit head
            int mgrID = Convert.ToInt32(DBHelper.ExecuteScalar(
                "SELECT ManagerID FROM tblDepartments WHERE DeptID = @D",
                new[] { new System.Data.SqlClient.SqlParameter("@D", p["DeptID"]) }));
            if (mgrID > 0)
                NotificationHelper.NotifyProjectUpdate(mgrID, 1, _projectID,
                    p["ProjectName"].ToString(), $"Status changed to '{newStatus}'.");
        }

        Session["SuccessMsg"] = $"Project status updated to '{newStatus}'.";
        Response.Redirect(Request.Url.ToString(), false);
    }

    protected void btnUpload_Click(object sender, EventArgs e)
    {
        if (!fuProjectFile.HasFile) { Session["ErrorMsg"] = "No file selected."; return; }
        string err = FileHelper.ValidateFile(fuProjectFile.PostedFile);
        if (err != null) { Session["ErrorMsg"] = err; Response.Redirect(Request.Url.ToString(), false); return; }

        string path = FileHelper.SaveFile(fuProjectFile.PostedFile, "Projects");
        if (path != null)
        {
            ProjectDAL.AddProjectAttachment(_projectID, SessionHelper.UserID,
                fuProjectFile.FileName, path,
                fuProjectFile.PostedFile.ContentLength,
                fuProjectFile.PostedFile.ContentType);
            ActivityLogger.Log(ActivityLogger.FILE_UPLOAD, ActivityLogger.ENTITY_PROJECT, _projectID, $"File uploaded: {fuProjectFile.FileName}");
            Session["SuccessMsg"] = "File uploaded successfully.";
        }
        else Session["ErrorMsg"] = "File upload failed. Please try again.";
        Response.Redirect(Request.Url.ToString(), false);
    }

    protected void rptFiles_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "DelFile")
        {
            string[] parts = e.CommandArgument.ToString().Split('|');
            int aid = int.Parse(parts[0]);
            string path = parts[1];
            FileHelper.DeleteFile(path);
            ProjectDAL.DeleteProjectAttachment(aid);
            ActivityLogger.Log(ActivityLogger.FILE_DELETE, ActivityLogger.ENTITY_PROJECT, _projectID, "Project file deleted.");
            Session["SuccessMsg"] = "File deleted.";
            Response.Redirect(Request.Url.ToString(), false);
        }
    }

    protected string GetInitials(object nameObj)
    {
        if (nameObj == DBNull.Value || nameObj == null) return "?";
        string[] p = nameObj.ToString().Split(' ');
        return p.Length >= 2 ? (p[0][0] + "" + p[p.Length-1][0]).ToUpper() : nameObj.ToString().Substring(0,1).ToUpper();
    }
    private string Escape(string s) => s?.Replace("\"", "\\\"").Replace("'", "\\'") ?? "";
}
