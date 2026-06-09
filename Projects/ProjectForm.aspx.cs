using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Projects_ProjectForm : Page
{
    private int _projectID = 0;
    private bool _isEdit = false;

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1, 2);
        if (int.TryParse(Request.QueryString["id"], out _projectID) && _projectID > 0)
            _isEdit = true;

        var master = Master as MasterPage;
        if (master != null)
            master.SetBreadcrumb("Projects", _isEdit ? "Edit Project" : "New Project");

        if (!IsPostBack)
        {
            LoadDepartments();
            if (_isEdit)
            {
                litTitle.Text = litHeading.Text = "Edit Project";
                litSub.Text   = "Update project details";
                btnSave.Text  = "Save Changes";
                pnlCompletion.Visible = true;
                LoadProjectData();
            }
            else
            {
                // Default dates
                txtStart.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtEnd.Text   = DateTime.Today.AddMonths(3).ToString("yyyy-MM-dd");
                // Lock dept for managers
                if (SessionHelper.IsManager)
                {
                    ddlDept.SelectedValue = SessionHelper.DeptID.ToString();
                    ddlDept.Enabled       = false;
                }
            }
        }
    }

    private void LoadDepartments()
    {
        DataTable depts = DepartmentDAL.GetActiveDepartments();
        ddlDept.Items.Clear();
        ddlDept.Items.Add(new ListItem("— Select Department —", ""));
        foreach (DataRow r in depts.Rows)
            ddlDept.Items.Add(new ListItem(r["DeptName"].ToString(), r["DeptID"].ToString()));
    }

    private void LoadProjectData()
    {
        DataRow p = ProjectDAL.GetProjectByID(_projectID);
        if (p == null) { Response.Redirect("ProjectList.aspx"); return; }

        txtName.Text   = p["ProjectName"].ToString();
        txtCode.Text   = p["ProjectCode"].ToString();
        txtDesc.Text   = p["Description"] != DBNull.Value ? p["Description"].ToString() : "";
        txtStart.Text  = Convert.ToDateTime(p["StartDate"]).ToString("yyyy-MM-dd");
        txtEnd.Text    = Convert.ToDateTime(p["EndDate"]).ToString("yyyy-MM-dd");
        txtBudget.Text = p["Budget"] != DBNull.Value ? p["Budget"].ToString() : "";
        txtCompletion.Text = p["CompletionPercent"].ToString();
        hfProjectID.Value  = _projectID.ToString();

        if (ddlDept.Items.FindByValue(p["DeptID"].ToString()) != null)
            ddlDept.SelectedValue = p["DeptID"].ToString();
        if (ddlPriority.Items.FindByValue(p["Priority"].ToString()) != null)
            ddlPriority.SelectedValue = p["Priority"].ToString();
        if (ddlStatus.Items.FindByValue(p["Status"].ToString()) != null)
            ddlStatus.SelectedValue = p["Status"].ToString();

        if (SessionHelper.IsManager) { ddlDept.Enabled = false; }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string name    = txtName.Text.Trim();
        string code    = txtCode.Text.Trim().ToUpper();
        int    deptID  = int.Parse(ddlDept.SelectedValue);
        string desc    = txtDesc.Text.Trim();
        DateTime start = DateTime.Parse(txtStart.Text);
        DateTime end   = DateTime.Parse(txtEnd.Text);
        string priority = ddlPriority.SelectedValue;
        string status   = ddlStatus.SelectedValue;
        decimal? budget = null;
        if (decimal.TryParse(txtBudget.Text, out decimal b)) budget = b;
        int pct = _isEdit && int.TryParse(txtCompletion.Text, out int p2) ? p2 : 0;

        if (end <= start)
        {
            pnlError.Visible = true;
            litError.Text    = "End date must be after start date.";
            return;
        }

        if (ProjectDAL.ProjectCodeExists(code, _isEdit ? _projectID : 0))
        {
            pnlError.Visible = true;
            litError.Text    = $"Project code '{code}' already exists.";
            return;
        }

        if (_isEdit)
        {
            ProjectDAL.UpdateProject(_projectID, name, code, deptID, desc, start, end, priority, status, budget, pct);
            ActivityLogger.LogProject(ActivityLogger.UPDATE, _projectID, name);
            Session["SuccessMsg"] = $"Project '{name}' updated.";
        }
        else
        {
            int newID = ProjectDAL.CreateProject(name, code, deptID, desc, start, end, priority, status, budget, SessionHelper.UserID);
            ActivityLogger.LogProject(ActivityLogger.CREATE, newID, name);
            NotificationHelper.NotifyProjectUpdate(SessionHelper.UserID, 1, newID, name, "New project created.");
            Session["SuccessMsg"] = $"Project '{name}' created successfully.";
            Response.Redirect($"ProjectDetails.aspx?id={newID}");
            return;
        }
        Response.Redirect("ProjectList.aspx");
    }
}
