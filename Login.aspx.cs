using System;
using System.Data;
using System.Web.UI;
using System.Web.Security;

public partial class Login : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // Already logged in → redirect to dashboard
        if (SessionHelper.IsLoggedIn)
        {
            SessionHelper.RedirectToDashboard(this);
            return;
        }

        // Add HTML5 placeholders programmatically to avoid ASP.NET validation warnings in ASPX
        txtUsername.Attributes.Add("placeholder", "Enter your username");
        txtPassword.Attributes.Add("placeholder", "Enter your password");

        if (!IsPostBack)
        {
            // Show info message if arriving from logout or password change
            if (Request.QueryString["msg"] == "logout")
            {
                pnlInfo.Visible = true;
                litInfo.Text    = "You have been logged out successfully.";
            }
            else if (Request.QueryString["msg"] == "pwdchanged")
            {
                pnlInfo.Visible = true;
                litInfo.Text    = "Password changed successfully. Please log in again.";
            }
        }
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string username     = txtUsername.Text.Trim();
        string plainPwd     = txtPassword.Text;
        string passwordHash = SessionHelper.HashPassword(plainPwd);

        DataRow user = UserDAL.GetUserByCredentials(username, passwordHash);

        if (user == null)
        {
            ShowError("Invalid username or password. Please try again.");
            ActivityLogger.Log(0, ActivityLogger.LOGIN, ActivityLogger.ENTITY_USER, null,
                $"Failed login attempt for username: {username}");
            return;
        }

        // Check active
        if (!Convert.ToBoolean(user["IsActive"]))
        {
            ShowError("Your account has been deactivated. Please contact your administrator.");
            return;
        }

        // ── Populate Session ──────────────────────────────────────
        SessionHelper.UserID    = Convert.ToInt32(user["UserID"]);
        SessionHelper.Username  = user["Username"].ToString();
        SessionHelper.FullName  = user["FullName"].ToString();
        SessionHelper.Email     = user["Email"].ToString();
        SessionHelper.RoleID    = Convert.ToInt32(user["RoleID"]);
        SessionHelper.RoleName  = user["RoleName"].ToString();
        SessionHelper.DeptName  = user["DeptName"].ToString();
        SessionHelper.IsFirstLogin = Convert.ToBoolean(user["IsFirstLogin"]);

        int deptIDVal = user["DeptID"] != DBNull.Value ? Convert.ToInt32(user["DeptID"]) : 0;
        SessionHelper.DeptID = deptIDVal;

        // Update last login timestamp
        UserDAL.UpdateLastLogin(SessionHelper.UserID);

        // Log the action
        ActivityLogger.LogLogin(SessionHelper.UserID, SessionHelper.Username);

        // Issue Forms Authentication Cookie
        FormsAuthentication.SetAuthCookie(username, false);

        // First login → force password change
        if (SessionHelper.IsFirstLogin)
        {
            Response.Redirect("~/ChangePassword.aspx?first=1", true);
            return;
        }

        // Redirect to appropriate dashboard
        SessionHelper.RedirectToDashboard(this);
    }

    private void ShowError(string message)
    {
        pnlError.Visible = true;
        litError.Text    = message;
    }
}
