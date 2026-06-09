using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Admin_Departments : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Administration", "Departments");

        if (!IsPostBack)
            LoadAll();
    }

    private void LoadAll()
    {
        rptDepts.DataSource = DepartmentDAL.GetAllDepartments();
        rptDepts.DataBind();
        LoadManagers();
    }

    private void LoadManagers()
    {
        const string sql = @"SELECT UserID, FullName FROM tblUsers WHERE RoleID=2 AND IsActive=1 ORDER BY FullName";
        DataTable managers = DBHelper.ExecuteQuery(sql);
        ddlManager.Items.Clear();
        ddlManager.Items.Add(new ListItem("— No Manager —", ""));
        foreach (DataRow r in managers.Rows)
            ddlManager.Items.Add(new ListItem(r["FullName"].ToString(), r["UserID"].ToString()));
    }

    protected void rptDepts_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "Toggle")
        {
            string[] parts = e.CommandArgument.ToString().Split('|');
            int  deptID = int.Parse(parts[0]);
            bool isActive = bool.Parse(parts[1]);
            DepartmentDAL.ToggleActive(deptID, !isActive);
            Session["SuccessMsg"] = "Department status updated.";
            Response.Redirect(Request.Url.ToString(), false);
        }
        else if (e.CommandName == "Edit")
        {
            int deptID = int.Parse(e.CommandArgument.ToString());
            DataRow dept = DepartmentDAL.GetDepartmentByID(deptID);
            if (dept != null)
            {
                hfDeptID.Value   = deptID.ToString();
                txtDeptName.Text = dept["DeptName"].ToString();
                txtDeptCode.Text = dept["DeptCode"].ToString();
                txtDeptDesc.Text = dept["Description"] != DBNull.Value ? dept["Description"].ToString() : "";
                LoadManagers();
                if (dept["ManagerID"] != DBNull.Value)
                {
                    string mgrVal = dept["ManagerID"].ToString();
                    if (ddlManager.Items.FindByValue(mgrVal) != null)
                        ddlManager.SelectedValue = mgrVal;
                }
                ViewState["OpenModal"] = true;
                LoadAll();
            }
        }
    }

    protected void btnSaveDept_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) { ViewState["OpenModal"] = true; LoadAll(); return; }

        int    deptID = int.Parse(hfDeptID.Value);
        string name   = txtDeptName.Text.Trim();
        string code   = txtDeptCode.Text.Trim().ToUpper();
        string desc   = txtDeptDesc.Text.Trim();
        int?   mgrID  = string.IsNullOrEmpty(ddlManager.SelectedValue) ? (int?)null : int.Parse(ddlManager.SelectedValue);

        // Duplicate code check
        if (DepartmentDAL.DeptCodeExists(code, deptID))
        {
            pnlDeptError.Visible = true;
            litDeptError.Text    = $"Department code '{code}' already exists.";
            ViewState["OpenModal"] = true;
            LoadAll();
            return;
        }

        if (deptID == 0)
        {
            int newID = DepartmentDAL.CreateDepartment(name, code, desc, mgrID);
            ActivityLogger.Log(ActivityLogger.CREATE, ActivityLogger.ENTITY_DEPARTMENT, newID, $"Created department: {name}");
            Session["SuccessMsg"] = $"Department '{name}' created.";
        }
        else
        {
            DepartmentDAL.UpdateDepartment(deptID, name, code, desc, mgrID, true);
            ActivityLogger.Log(ActivityLogger.UPDATE, ActivityLogger.ENTITY_DEPARTMENT, deptID, $"Updated department: {name}");
            Session["SuccessMsg"] = $"Department '{name}' updated.";
        }

        ViewState["OpenModal"] = false;
        Response.Redirect(Request.Url.ToString(), false);
    }

    protected string GetDeptColor(string code)
    {
        switch (code)
        {
            case "CIVIL": return "#36B37E";
            case "MECH":  return "#FF8B00";
            case "ELEC":  return "#FFAB00";
            case "SAFE":  return "#DE350B";
            case "IT":    return "#0052CC";
            default:      return "#6554C0";
        }
    }

    protected string GetInitials(object nameObj)
    {
        if (nameObj == DBNull.Value || nameObj == null) return "?";
        string name   = nameObj.ToString();
        string[] pts  = name.Split(' ');
        return pts.Length >= 2
            ? (pts[0][0].ToString() + pts[pts.Length-1][0].ToString()).ToUpper()
            : name.Substring(0, Math.Min(2, name.Length)).ToUpper();
    }
}
