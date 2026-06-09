using System;
using System.Web;
using System.Web.UI;
using System.Security.Cryptography;
using System.Text;

/// <summary>
/// Manages user session state and provides role-based access control helpers.
/// All properties read/write from HttpContext.Current.Session.
/// Role IDs: 1 = Unit Head, 2 = Manager, 3 = Employee
/// </summary>
public static class SessionHelper
{
    // ── Session Keys ─────────────────────────────────────────────────────────
    private const string KEY_USERID   = "S_UserID";
    private const string KEY_USERNAME = "S_Username";
    private const string KEY_FULLNAME = "S_FullName";
    private const string KEY_ROLEID   = "S_RoleID";
    private const string KEY_ROLENAME = "S_RoleName";
    private const string KEY_DEPTID   = "S_DeptID";
    private const string KEY_DEPTNAME = "S_DeptName";
    private const string KEY_EMAIL    = "S_Email";

    // ── Properties ───────────────────────────────────────────────────────────
    public static int UserID
    {
        get
        {
            var v = HttpContext.Current.Session[KEY_USERID];
            return (v != null) ? (int)v : 0;
        }
        set { HttpContext.Current.Session[KEY_USERID] = value; }
    }

    public static string Username
    {
        get { return HttpContext.Current.Session[KEY_USERNAME]?.ToString() ?? string.Empty; }
        set { HttpContext.Current.Session[KEY_USERNAME] = value; }
    }

    public static string FullName
    {
        get { return HttpContext.Current.Session[KEY_FULLNAME]?.ToString() ?? string.Empty; }
        set { HttpContext.Current.Session[KEY_FULLNAME] = value; }
    }

    public static int RoleID
    {
        get
        {
            var v = HttpContext.Current.Session[KEY_ROLEID];
            return (v != null) ? (int)v : 0;
        }
        set { HttpContext.Current.Session[KEY_ROLEID] = value; }
    }

    public static string RoleName
    {
        get { return HttpContext.Current.Session[KEY_ROLENAME]?.ToString() ?? string.Empty; }
        set { HttpContext.Current.Session[KEY_ROLENAME] = value; }
    }

    public static int DeptID
    {
        get
        {
            var v = HttpContext.Current.Session[KEY_DEPTID];
            return (v != null) ? (int)v : 0;
        }
        set { HttpContext.Current.Session[KEY_DEPTID] = value; }
    }

    public static string DeptName
    {
        get { return HttpContext.Current.Session[KEY_DEPTNAME]?.ToString() ?? string.Empty; }
        set { HttpContext.Current.Session[KEY_DEPTNAME] = value; }
    }

    public static string Email
    {
        get { return HttpContext.Current.Session[KEY_EMAIL]?.ToString() ?? string.Empty; }
        set { HttpContext.Current.Session[KEY_EMAIL] = value; }
    }

    // ── Role Shorthand Properties ─────────────────────────────────────────────
    public static bool IsLoggedIn  => UserID > 0;
    public static bool IsUnitHead  => RoleID == 1;
    public static bool IsManager   => RoleID == 2;
    public static bool IsEmployee  => RoleID == 3;

    // ── Session Management ────────────────────────────────────────────────────
    public static void Clear()
    {
        HttpContext.Current.Session.Clear();
        HttpContext.Current.Session.Abandon();
    }

    // ── Access Control ────────────────────────────────────────────────────────
    /// <summary>Redirects to Login if user is not authenticated.</summary>
    public static void RequireLogin(Page page)
    {
        if (!IsLoggedIn)
            page.Response.Redirect("~/Login.aspx", true);
    }

    /// <summary>
    /// Requires user to have one of the specified role IDs.
    /// Redirects to Unauthorized.aspx if the role check fails.
    /// Pass role IDs: 1=UnitHead, 2=Manager, 3=Employee
    /// </summary>
    public static void RequireRole(Page page, params int[] allowedRoles)
    {
        RequireLogin(page);
        bool allowed = false;
        foreach (int r in allowedRoles)
            if (RoleID == r) { allowed = true; break; }
        if (!allowed)
            page.Response.Redirect("~/Unauthorized.aspx", true);
    }

    /// <summary>Redirects user to their default dashboard based on role.</summary>
    public static void RedirectToDashboard(Page page)
    {
        switch (RoleID)
        {
            case 1: page.Response.Redirect("~/Admin/Dashboard.aspx",    true); break;
            case 2: page.Response.Redirect("~/Manager/Dashboard.aspx",  true); break;
            case 3: page.Response.Redirect("~/Employee/Dashboard.aspx", true); break;
            default: page.Response.Redirect("~/Login.aspx",             true); break;
        }
    }

    // ── Password Hashing ──────────────────────────────────────────────────────
    /// <summary>
    /// Hashes a plain-text password using SHA-256.
    /// Returns uppercase hex string (64 chars).
    /// Matches SQL: CONVERT(NVARCHAR, HASHBYTES('SHA2_256', CONVERT(VARBINARY, 'password')), 2)
    /// </summary>
    public static string HashPassword(string plainText)
    {
        using (SHA256CryptoServiceProvider sha256 = new SHA256CryptoServiceProvider())
        {
            byte[] inputBytes = Encoding.Default.GetBytes(plainText);
            byte[] hashBytes  = sha256.ComputeHash(inputBytes);
            return BitConverter.ToString(hashBytes).Replace("-", "").ToUpper();
        }
    }

    public static bool VerifyPassword(string plainText, string storedHash)
    {
        return HashPassword(plainText).Equals(storedHash, StringComparison.OrdinalIgnoreCase);
    }

    // ── First Login Check ─────────────────────────────────────────────────────
    public static bool IsFirstLogin
    {
        get
        {
            var v = HttpContext.Current.Session["S_IsFirstLogin"];
            return (v != null) && (bool)v;
        }
        set { HttpContext.Current.Session["S_IsFirstLogin"] = value; }
    }
}
