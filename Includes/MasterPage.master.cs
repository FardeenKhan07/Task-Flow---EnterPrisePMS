using System;
using System.Web.UI;

public partial class MasterPage : System.Web.UI.MasterPage
{
    // ── Role flags exposed to the .master markup ──────────────────
    public bool IsUnitHead       => SessionHelper.IsUnitHead;
    public bool IsManager        => SessionHelper.IsManager;
    public bool IsEmployee       => SessionHelper.IsEmployee;
    public bool IsManagerOrAbove => SessionHelper.RoleID <= 2;

    protected void Page_Load(object sender, EventArgs e)
    {
        // Enforce login
        if (!SessionHelper.IsLoggedIn)
        {
            Response.Redirect("~/Login.aspx", true);
            return;
        }

        // Default breadcrumb (if not overridden by child page Page_Load)
        if (string.IsNullOrEmpty(litBreadcrumb.Text))
            litBreadcrumb.Text = $"<a href='{GetDashboardUrl()}'>Home</a>";

        // Populate user info in top navbar
        string fullName = SessionHelper.FullName;
        litUserName.Text  = fullName;
        litUserRole.Text  = SessionHelper.RoleName;

        // Avatar initials (first letter of first + last name)
        string[] parts = fullName.Split(' ');
        string initials = parts.Length >= 2
            ? (parts[0].Substring(0, 1) + parts[parts.Length - 1].Substring(0, 1)).ToUpper()
            : fullName.Substring(0, Math.Min(2, fullName.Length)).ToUpper();
        litAvatarInitials.Text = initials;

        // Notification bell removed — badge count not needed

        // Flash messages from Session (set by other pages)
        if (Session["SuccessMsg"] != null)
        {
            litToastrScript.Text = $"<script>toastr.success('{EscapeJs(Session["SuccessMsg"].ToString())}');</script>";
            Session.Remove("SuccessMsg");
        }
        else if (Session["ErrorMsg"] != null)
        {
            litToastrScript.Text = $"<script>toastr.error('{EscapeJs(Session["ErrorMsg"].ToString())}');</script>";
            Session.Remove("ErrorMsg");
        }
        else if (Session["InfoMsg"] != null)
        {
            litToastrScript.Text = $"<script>toastr.info('{EscapeJs(Session["InfoMsg"].ToString())}');</script>";
            Session.Remove("InfoMsg");
        }
    }

    /// <summary>Returns the dashboard URL for the current user's role.</summary>
    public string GetDashboardUrl()
    {
        switch (SessionHelper.RoleID)
        {
            case 1:  return ResolveUrl("~/Admin/Dashboard.aspx");
            case 2:  return ResolveUrl("~/Manager/Dashboard.aspx");
            default: return ResolveUrl("~/Employee/Dashboard.aspx");
        }
    }

    /// <summary>Escapes a string for safe use in JS string literals.</summary>
    private string EscapeJs(string s)
    {
        if (string.IsNullOrEmpty(s)) return string.Empty;
        return s.Replace("\\", "\\\\").Replace("'", "\\'").Replace("\"", "\\\"")
                .Replace("\r", "").Replace("\n", " ");
    }

    /// <summary>
    /// Called by child pages to set the breadcrumb and title.
    /// Example: SetBreadcrumb("Projects", "Project List");
    /// </summary>
    public void SetBreadcrumb(string section, string page)
    {
        litPageTitle.Text = page;
        litBreadcrumb.Text = $@"
            <a href='{GetDashboardUrl()}'>Home</a>
            <i class='fas fa-chevron-right mx-1'></i>
            <span>{section}</span>
            <i class='fas fa-chevron-right mx-1'></i>
            <span>{page}</span>";
    }

    /// <summary>Convenience — set a flash success message on next page load.</summary>
    public static void SetSuccess(string message) { System.Web.HttpContext.Current.Session["SuccessMsg"] = message; }
    public static void SetError(string message)   { System.Web.HttpContext.Current.Session["ErrorMsg"]   = message; }
    public static void SetInfo(string message)    { System.Web.HttpContext.Current.Session["InfoMsg"]    = message; }
}
