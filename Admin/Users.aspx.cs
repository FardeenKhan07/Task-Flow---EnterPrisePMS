using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Admin_Users : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Administration", "User Management");

        if (!IsPostBack)
        {
            LoadDepartmentFilter();
            LoadUsers();
        }
    }

    private void LoadDepartmentFilter()
    {
        DataTable depts = DepartmentDAL.GetActiveDepartments();
        ddlDeptFilter.Items.Clear();
        ddlDeptFilter.Items.Add(new ListItem("All Departments", "0"));
        foreach (DataRow r in depts.Rows)
            ddlDeptFilter.Items.Add(new ListItem(r["DeptName"].ToString(), r["DeptID"].ToString()));
    }

    private void LoadUsers()
    {
        string sql = @"SELECT u.UserID, u.FullName, u.Email, u.Username,
                              r.RoleName, d.DeptName, u.IsActive, u.LastLoginAt, u.Phone
                       FROM  tblUsers u
                       INNER JOIN tblRoles r ON r.RoleID = u.RoleID
                       LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
                       WHERE 1=1";

        var parms = new System.Collections.Generic.List<System.Data.SqlClient.SqlParameter>();

        if (!string.IsNullOrEmpty(ddlRoleFilter.SelectedValue))
        {
            sql += " AND u.RoleID = @RoleID";
            parms.Add(new System.Data.SqlClient.SqlParameter("@RoleID", int.Parse(ddlRoleFilter.SelectedValue)));
        }
        if (ddlDeptFilter.SelectedValue != "0")
        {
            sql += " AND u.DeptID = @DeptID";
            parms.Add(new System.Data.SqlClient.SqlParameter("@DeptID", int.Parse(ddlDeptFilter.SelectedValue)));
        }
        if (!string.IsNullOrEmpty(ddlStatusFilter.SelectedValue))
        {
            sql += " AND u.IsActive = @IsActive";
            parms.Add(new System.Data.SqlClient.SqlParameter("@IsActive", int.Parse(ddlStatusFilter.SelectedValue)));
        }
        sql += " ORDER BY r.RoleID, u.FullName";

        DataTable dt = DBHelper.ExecuteQuery(sql, parms.ToArray());
        litCount.Text        = dt.Rows.Count.ToString();
        rptUsers.DataSource  = dt;
        rptUsers.DataBind();
    }

    protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "Toggle")
        {
            string[] parts  = e.CommandArgument.ToString().Split('|');
            int  userID     = int.Parse(parts[0]);
            bool isActive   = bool.Parse(parts[1]);
            UserDAL.ToggleActive(userID, !isActive);
            ActivityLogger.LogUser(isActive ? ActivityLogger.UPDATE : ActivityLogger.UPDATE, userID, "User #" + userID);
            Session["SuccessMsg"] = "User status updated.";
            Response.Redirect(Request.Url.ToString(), false);
        }
    }

    protected void ddlRoleFilter_Changed(object s, EventArgs e)   { LoadUsers(); }
    protected void ddlDeptFilter_Changed(object s, EventArgs e)   { LoadUsers(); }
    protected void ddlStatusFilter_Changed(object s, EventArgs e) { LoadUsers(); }

    protected void btnReset_Click(object s, EventArgs e)
    {
        ddlRoleFilter.SelectedIndex   = 0;
        ddlDeptFilter.SelectedIndex   = 0;
        ddlStatusFilter.SelectedIndex = 0;
        LoadUsers();
    }

    protected string GetInitials(string fullName)
    {
        string[] parts = (fullName ?? "?").Split(' ');
        return parts.Length >= 2
            ? (parts[0].Substring(0,1) + parts[parts.Length-1].Substring(0,1)).ToUpper()
            : fullName.Substring(0, Math.Min(2, fullName.Length)).ToUpper();
    }

    protected string GetAvatarColor(string roleName)
    {
        switch (roleName)
        {
            case "Unit Head": return "#6554C0";
            case "Manager":   return "#0052CC";
            default:          return "#253858";
        }
    }

    protected string GetRoleBadge(string roleName)
    {
        switch (roleName)
        {
            case "Unit Head": return "status-planning";
            case "Manager":   return "status-inprogress";
            default:          return "status-todo";
        }
    }
}
