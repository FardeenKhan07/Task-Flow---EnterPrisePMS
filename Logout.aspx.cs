using System;
using System.Web.UI;
using System.Web.Security;

public partial class Logout : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        int uid      = SessionHelper.UserID;
        string uname = SessionHelper.Username;

        if (uid > 0)
            ActivityLogger.LogLogout(uid, uname);

        FormsAuthentication.SignOut();
        SessionHelper.Clear();
        Response.Redirect("~/Login.aspx?msg=logout", true);
    }
}
