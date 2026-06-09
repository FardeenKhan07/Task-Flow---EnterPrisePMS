using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Projects_ProjectList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Projects", "All Projects");

        if (!IsPostBack)
        {
            LoadDeptFilter();
            pnlAddBtn.Visible = SessionHelper.RoleID <= 2;

            if (SessionHelper.IsManager)
            {
                ddlDept.SelectedValue = SessionHelper.DeptID.ToString();
                ddlDept.Enabled = false;
                litSubtitle.Text = $"Projects in {SessionHelper.DeptName} Department";
            }
            LoadProjects();
        }
    }

    private void LoadDeptFilter()
    {
        if (SessionHelper.IsUnitHead)
        {
            DataTable depts = DepartmentDAL.GetActiveDepartments();
            ddlDept.Items.Clear();
            ddlDept.Items.Add(new ListItem("All Departments", "0"));
            foreach (DataRow r in depts.Rows)
                ddlDept.Items.Add(new ListItem(r["DeptName"].ToString(), r["DeptID"].ToString()));
        }
    }

    private void LoadProjects()
    {
        int?   deptID   = null;
        string status   = ddlStatus.SelectedValue;
        string priority = ddlPriority.SelectedValue;

        if (SessionHelper.IsManager)
            deptID = SessionHelper.DeptID;
        else if (ddlDept.SelectedValue != "0")
            deptID = int.Parse(ddlDept.SelectedValue);

        DataTable dt = ProjectDAL.GetAllProjects(
            string.IsNullOrEmpty(status)   ? null : status,
            deptID,
            string.IsNullOrEmpty(priority) ? null : priority);

        // Quick stats
        int total = dt.Rows.Count, active = 0, onHold = 0, overdue = 0;
        foreach (DataRow r in dt.Rows)
        {
            if (r["Status"].ToString() == "Active")    active++;
            if (r["Status"].ToString() == "OnHold")    onHold++;
            if (Convert.ToBoolean(r["IsOverdue"]))     overdue++;
        }
        litTotal.Text  = total.ToString();
        litActive.Text = active.ToString();
        litOnHold.Text = onHold.ToString();
        litOverdue.Text = overdue.ToString();
        litCount.Text  = total.ToString();

        rptProjects.DataSource = dt;
        rptProjects.DataBind();
        rptCards.DataSource = dt;
        rptCards.DataBind();
    }

    protected void ApplyFilter(object s, EventArgs e) { LoadProjects(); }
    protected void btnReset_Click(object s, EventArgs e)
    {
        if (!SessionHelper.IsManager) ddlDept.SelectedIndex = 0;
        ddlStatus.SelectedIndex   = 0;
        ddlPriority.SelectedIndex = 0;
        LoadProjects();
    }

    protected string GetPriorityColor(string priority)
    {
        switch (priority)
        {
            case "Critical": return "var(--danger)";
            case "High":     return "var(--warning)";
            case "Medium":   return "var(--primary)";
            default:         return "var(--success)";
        }
    }

    protected string GetInitials(object nameObj)
    {
        if (nameObj == null || nameObj == DBNull.Value) return "U";
        string name = nameObj.ToString().Trim();
        if (string.IsNullOrEmpty(name)) return "U";
        var parts = name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpper();
        return (parts[0].Substring(0, 1) + parts[parts.Length - 1].Substring(0, 1)).ToUpper();
    }

    protected bool IsManagerOrAbove => SessionHelper.RoleID <= 2;
}
