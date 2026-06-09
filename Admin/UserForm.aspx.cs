using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Admin_UserForm : Page
{
    private int _userID = 0;
    private bool _isEdit = false;

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1);

        if (int.TryParse(Request.QueryString["id"], out _userID) && _userID > 0)
            _isEdit = true;

        var master = Master as MasterPage;
        if (master != null)
            master.SetBreadcrumb("Administration", _isEdit ? "Edit User" : "Add User");

        if (!IsPostBack)
        {
            LoadDepartments();
            hfUserID.Value = _userID.ToString();

            if (_isEdit)
            {
                litHeading.Text    = "Edit User";
                litSubheading.Text = "Update user details";
                litFormTitle.Text  = "Edit User";
                pnlPassword.Visible = false;   // No password change here
                pnlIsActive.Visible = true;
                rfvPwd.Enabled  = false;
                revPwd.Enabled  = false;
                rfvCPwd.Enabled = false;
                cvPwd.Enabled   = false;
                LoadUserData();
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

    private void LoadUserData()
    {
        DataRow user = UserDAL.GetUserByID(_userID);
        if (user == null) { Response.Redirect("Users.aspx"); return; }

        txtFullName.Text = user["FullName"].ToString();
        txtEmail.Text    = user["Email"].ToString();
        txtUsername.Text = user["Username"].ToString();
        txtPhone.Text    = user["Phone"] != DBNull.Value ? user["Phone"].ToString() : "";
        ddlRole.SelectedValue = user["RoleID"].ToString();
        chkIsActive.Checked   = Convert.ToBoolean(user["IsActive"]);

        if (user["DeptID"] != DBNull.Value)
        {
            string deptVal = user["DeptID"].ToString();
            if (ddlDept.Items.FindByValue(deptVal) != null)
                ddlDept.SelectedValue = deptVal;
        }

        // Show/hide dept panel based on role
        pnlDept.Visible = ddlRole.SelectedValue != "1";
    }

    protected void ddlRole_Changed(object sender, EventArgs e)
    {
        bool isUnitHead = ddlRole.SelectedValue == "1";
        pnlDept.Visible = !isUnitHead;
        rfvDept.Enabled = !isUnitHead;
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string fullName = txtFullName.Text.Trim();
        string email    = txtEmail.Text.Trim();
        string username = txtUsername.Text.Trim().ToLower();
        string phone    = txtPhone.Text.Trim();
        int    roleID   = int.Parse(ddlRole.SelectedValue);
        int?   deptID   = null;

        if (roleID != 1 && !string.IsNullOrEmpty(ddlDept.SelectedValue))
            deptID = int.Parse(ddlDept.SelectedValue);

        // Duplicate checks
        if (UserDAL.UsernameExists(username, _isEdit ? _userID : 0))
        {
            ShowError("Username already exists. Please choose a different username.");
            return;
        }
        if (UserDAL.EmailExists(email, _isEdit ? _userID : 0))
        {
            ShowError("Email address already registered.");
            return;
        }

        if (_isEdit)
        {
            bool ok = UserDAL.UpdateUser(_userID, fullName, email, roleID, deptID, phone, chkIsActive.Checked);
            if (ok)
            {
                ActivityLogger.LogUser(ActivityLogger.UPDATE, _userID, fullName);
                Session["SuccessMsg"] = $"User '{fullName}' updated successfully.";
                Response.Redirect("Users.aspx");
            }
            else ShowError("Update failed. Please try again.");
        }
        else
        {
            string password = txtPassword.Text;
            string hash     = SessionHelper.HashPassword(password);
            int newID = UserDAL.CreateUser(fullName, email, username, hash, roleID, deptID, phone);
            if (newID > 0)
            {
                ActivityLogger.LogUser(ActivityLogger.CREATE, newID, fullName);

                // Send welcome email
                string appUrl = Request.Url.GetLeftPart(UriPartial.Authority) + Request.ApplicationPath;
                string body   = EmailHelper.WelcomeTemplate(fullName, username, password, appUrl + "/Login.aspx");
                EmailHelper.SendEmail(email, fullName, "Welcome to Enterprise PM System", body);

                Session["SuccessMsg"] = $"User '{fullName}' created. Login: {username}";
                Response.Redirect("Users.aspx");
            }
            else ShowError("Failed to create user. Please try again.");
        }
    }

    private void ShowError(string msg)
    {
        pnlError.Visible = true;
        litError.Text    = msg;
    }
}
