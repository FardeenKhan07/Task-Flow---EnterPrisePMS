using System;
using System.Web.UI;

public partial class ChangePassword : Page
{
    private bool _isFirstLogin = false;

    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);

        _isFirstLogin = Request.QueryString["first"] == "1" || SessionHelper.IsFirstLogin;

        if (!IsPostBack)
        {
            if (_isFirstLogin)
            {
                pnlFirstLogin.Visible = true;
                pnlCurrentPwd.Visible = false; // No current pwd needed on first login
                rfvCurrentPwd.Enabled = false;

                // Set master page breadcrumb
                var master = Master as MasterPage;
                if (master != null) master.SetBreadcrumb("Account", "Set Password");
            }
            else
            {
                var master = Master as MasterPage;
                if (master != null) master.SetBreadcrumb("Account", "Change Password");
            }
        }
    }

    protected void btnChange_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        int userID   = SessionHelper.UserID;
        string newPwd = txtNewPwd.Text.Trim();

        // On normal change: verify current password
        if (!_isFirstLogin && pnlCurrentPwd.Visible)
        {
            string currentHash = SessionHelper.HashPassword(txtCurrentPwd.Text);
            var user = UserDAL.GetUserByID(userID);
            if (user == null || user["PasswordHash"].ToString() != currentHash)
            {
                pnlError.Visible = true;
                litError.Text    = "Current password is incorrect.";
                return;
            }
        }

        string newHash = SessionHelper.HashPassword(newPwd);
        bool success   = UserDAL.UpdatePassword(userID, newHash);

        if (success)
        {
            SessionHelper.IsFirstLogin = false;
            ActivityLogger.Log(userID, ActivityLogger.UPDATE, ActivityLogger.ENTITY_USER, userID, "Password changed.");

            if (_isFirstLogin)
            {
                Session["SuccessMsg"] = "Password set successfully. Welcome!";
                SessionHelper.RedirectToDashboard(this);
            }
            else
            {
                SessionHelper.Clear();
                Response.Redirect("~/Login.aspx?msg=pwdchanged", true);
            }
        }
        else
        {
            pnlError.Visible = true;
            litError.Text    = "An error occurred. Please try again.";
        }
    }
}
