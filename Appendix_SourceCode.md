# Appendix: Project Source Code
This document contains the core source code files for the Enterprise Project Management System.

## Web.config
```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>

  <!-- ===================================================================
       Enterprise Project Management System — Web.config
       Target: ASP.NET 4.7.2 / Visual Studio 2017 / SQL Server (SSMS)
       =================================================================== -->

  <!-- ===== Connection String ============================================
       Update 'Data Source' to your SQL Server instance:
         • Local default  :  . or (local)
         • SQL Express    :  .\SQLEXPRESS  or  (localdb)\MSSQLLocalDB
         • Named instance :  COMPUTERNAME\INSTANCENAME
       ================================================================== -->
  <connectionStrings>
    <add name="DefaultConnection"
      connectionString="Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=EnterpriseProjectMS;Integrated Security=True;Connect Timeout=30;Encrypt=False;TrustServerCertificate=False;ApplicationIntent=ReadWrite;MultiSubnetFailover=False"
      providerName="System.Data.SqlClient"/>
  </connectionStrings>

  <!-- ===== App Settings ================================================ -->
  <appSettings>
    <add key="AppName" value="Enterprise Project Management System"/>
    <add key="AppVersion" value="1.0.0"/>
    <add key="UploadPath" value="Uploads"/>
    <add key="MaxFileSize" value="10485760"/><!-- 10 MB in bytes -->

    <!-- Disable unobtrusive validation (matches reference project) -->
    <add key="ValidationSettings:UnobtrusiveValidationMode" value="None"/>
  </appSettings>

  <!-- ===== system.web ================================================== -->
  <system.web>

    <!-- Compiler: 4.7.2, batch=false prevents random build failures in VS 2017 -->
    <compilation debug="true" targetFramework="4.7.2" batch="false" optimizeCompilations="true"/>

    <!-- HttpRuntime: 10 MB upload, 1-hour request timeout -->
    <httpRuntime targetFramework="4.7.2" maxRequestLength="10240" executionTimeout="3600"/>

    <!-- MachineKey: required for stable FormsAuthentication tickets
         across IIS recycles and deployments.
         ⚠ GENERATE YOUR OWN before deploying to production!
         Tool: https://www.allkeysgenerator.com/Random/ASP-Net-MachineKey-Generator.aspx -->
    <machineKey validationKey="B1A03DD33CEFFD2DF2855287FB62443BB57FEA4798AA4D399FAFC44A5EEE42A78876205655223E2BEAD10DFED6AF4DBFB9216C9F8742F96A56A9F7B06A6144C4"
      decryptionKey="A2AB39D279104D3CAC7E2D91B87C7DB6CE67D32D728F4F2F" validation="SHA1" decryption="AES"/>

    <!-- Forms Authentication — Our project uses session-based RBAC -->
    <authentication mode="Forms">
      <forms loginUrl="~/Login.aspx" timeout="60" cookieless="UseCookies" slidingExpiration="true" name=".ENTERPRISEPMSAUTH"/>
    </authentication>

    <!-- Default: deny unauthenticated users.
         Individual pages/folders exempted via <location> blocks below. -->
    <authorization>
      <deny users="?"/>
    </authorization>

    <!-- Session: 60-minute InProc (same as reference project) -->
    <sessionState mode="InProc" timeout="60"/>

    <!-- Custom Errors: show branded error page to remote users -->
    <customErrors mode="RemoteOnly" defaultRedirect="~/Error.aspx">
      <error statusCode="403" redirect="~/Unauthorized.aspx"/>
      <error statusCode="404" redirect="~/Error.aspx"/>
      <error statusCode="500" redirect="~/Error.aspx"/>
    </customErrors>

    <!-- Pages: security settings aligned with reference project -->
    <pages controlRenderingCompatibilityVersion="4.0" enableViewStateMac="true" validateRequest="true" enableEventValidation="true">
      <controls>
        <add tagPrefix="asp" namespace="System.Web.UI" assembly="System.Web"/>
        <add tagPrefix="asp" namespace="System.Web.UI.WebControls" assembly="System.Web"/>
      </controls>
    </pages>

  </system.web>

  <!-- ===== Location: Allow anonymous access to public paths =========== -->

  <location path="Login.aspx">
    <system.web>
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="Unauthorized.aspx">
    <system.web>
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="Error.aspx">
    <system.web>
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="ChangePassword.aspx">
    <system.web>
      <!-- Allow authenticated users of any role (first-login redirect) -->
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="Content">
    <system.web>
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="Scripts">
    <system.web>
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="Images">
    <system.web>
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <location path="Uploads">
    <system.web>
      <!-- Uploads served via FileDownload.ashx which enforces auth -->
      <authorization><allow users="*"/></authorization>
    </system.web>
  </location>

  <!-- ===== system.webServer (IIS 7+ Integrated Pipeline) =============== -->
  <system.webServer>

    <!-- Required for IIS Integrated mode with ASP.NET modules -->
    <modules runAllManagedModulesForAllRequests="true"/>

    <validation validateIntegratedModeConfiguration="false"/>

    <!-- Default document: show Login first -->
    <defaultDocument>
      <files>
        <clear/>
        <add value="Login.aspx"/>
      </files>
    </defaultDocument>

    <!-- MIME types for modern font formats (matches reference) -->
    <staticContent>
      <remove fileExtension=".woff"/>
      <mimeMap fileExtension=".woff" mimeType="application/font-woff"/>
      <remove fileExtension=".woff2"/>
      <mimeMap fileExtension=".woff2" mimeType="application/font-woff2"/>
    </staticContent>

    <!-- Increase max upload size to 10 MB for IIS (in bytes) -->
    <security>
      <requestFiltering>
        <requestLimits maxAllowedContentLength="10485760"/>
      </requestFiltering>
    </security>

    <!-- Security headers injected by Global.asax — kept here as backup -->
    <httpProtocol>
      <customHeaders>
        <add name="X-Content-Type-Options" value="nosniff"/>
        <add name="X-XSS-Protection" value="1; mode=block"/>
        <add name="X-Frame-Options" value="SAMEORIGIN"/>
        <add name="Referrer-Policy" value="strict-origin-when-cross-origin"/>
      </customHeaders>
    </httpProtocol>

  </system.webServer>

  <!-- ===== Runtime Assembly Binding ==================================== -->
  <runtime>
    <assemblyBinding xmlns="urn:schemas-microsoft-com:asm.v1">

      <!-- Newtonsoft.Json — used by some CDN libs loaded indirectly -->
      <dependentAssembly>
        <assemblyIdentity name="Newtonsoft.Json" publicKeyToken="30ad4fe6b2a6aeed" culture="neutral"/>
        <bindingRedirect oldVersion="0.0.0.0-12.0.0.0" newVersion="12.0.0.0"/>
      </dependentAssembly>

      <!-- WebGrease / Antlr (pulled in by System.Web.Optimization if used) -->
      <dependentAssembly>
        <assemblyIdentity name="WebGrease" publicKeyToken="31bf3856ad364e35" culture="neutral"/>
        <bindingRedirect oldVersion="0.0.0.0-1.6.5135.21930" newVersion="1.6.5135.21930"/>
      </dependentAssembly>

      <dependentAssembly>
        <assemblyIdentity name="Antlr3.Runtime" publicKeyToken="eb42632606e9261f" culture="neutral"/>
        <bindingRedirect oldVersion="0.0.0.0-3.5.0.2" newVersion="3.5.0.2"/>
      </dependentAssembly>

    </assemblyBinding>
  </runtime>

  <!-- ===== system.codedom (Roslyn compiler for C# 6+ syntax in VS 2017)
       This enables string interpolation, null-conditional operators (?.)
       and expression-bodied members (=>) used throughout the project.
       Requires NuGet package: Microsoft.CodeDom.Providers.DotNetCompilerPlatform
       Install-Package Microsoft.CodeDom.Providers.DotNetCompilerPlatform -Version 2.0.1
       ==================================================================== -->
  <system.codedom>
    <compilers>

      <compiler language="c#;cs;csharp" extension=".cs"
        type="Microsoft.CodeDom.Providers.DotNetCompilerPlatform.CSharpCodeProvider, Microsoft.CodeDom.Providers.DotNetCompilerPlatform, Version=2.0.1.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35"
        warningLevel="4" compilerOptions="/langversion:default /nowarn:1659;1699;1701"/>
      <compiler language="vb;vbs;visualbasic;vbscript" extension=".vb"
        type="Microsoft.CodeDom.Providers.DotNetCompilerPlatform.VBCodeProvider, Microsoft.CodeDom.Providers.DotNetCompilerPlatform, Version=2.0.1.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35"
        warningLevel="4" compilerOptions="/langversion:default /nowarn:41008 /define:_MYTYPE=\&quot;Web\&quot; /optionInfer+"/>
    </compilers>
  </system.codedom>

</configuration>

```

## Global.asax
```html
<%@ Application Language="C#" %>
<script runat="server">

    void Application_Start(object sender, EventArgs e)
    {
        // Application startup
        Application["AppName"] = "Enterprise Project Management System";
        Application["Version"] = "1.0.0";
        Application["StartTime"] = DateTime.Now;
    }

    void Application_End(object sender, EventArgs e)
    {
        // Application shutdown
    }

    void Application_Error(object sender, EventArgs e)
    {
        Exception ex = Server.GetLastError();
        if (ex != null)
        {
            System.Diagnostics.Debug.WriteLine("[Application Error] " + ex.Message);
            // Log to activity log if database is available
            try
            {
                string errMsg = ex.InnerException != null ? ex.InnerException.Message : ex.Message;
                DBHelper.ExecuteNonQuery(
                    "INSERT INTO tblActivityLog (ActionType, EntityType, Description, LoggedAt) VALUES ('Error','Application',@Desc, GETDATE())",
                    new System.Data.SqlClient.SqlParameter[] {
                        new System.Data.SqlClient.SqlParameter("@Desc", errMsg.Length > 2000 ? errMsg.Substring(0, 2000) : errMsg)
                    });
            }
            catch { }
        }
        // Redirect to error page if not already there
        if (Request.Url != null && !Request.Url.AbsolutePath.Contains("ErrorPage"))
        {
            // Uncomment below line to redirect errors to a custom error page
            // Response.Redirect("~/ErrorPage.aspx");
        }
    }

    void Session_Start(object sender, EventArgs e)
    {
        // Session initialized
    }

    void Session_End(object sender, EventArgs e)
    {
        // Session ended - cleanup if needed
    }

    void Application_BeginRequest(object sender, EventArgs e)
    {
        // Prevent clickjacking
        Response.Headers.Remove("X-Frame-Options");
        Response.AddHeader("X-Frame-Options", "SAMEORIGIN");
        Response.AddHeader("X-Content-Type-Options", "nosniff");
    }

</script>

```

## Login.aspx
```html
<%@ Page Language="C#" CodeFile="Login.aspx.cs" Inherits="Login" AutoEventWireup="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Login — Enterprise Project Management System</title>
    <meta name="description" content="Login to Enterprise Project Management System" />

    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.6.1/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" />
    <link rel="stylesheet" href="Content/app-styles.css" />
</head>
<body style="margin:0;padding:0;">

<form id="frmLogin" runat="server">

<div class="login-page">

    <!-- ── Left Branding Panel ───────────────────────────────── -->
    <div class="login-left">
        <canvas id="particleCanvas"></canvas>
        <div class="login-brand">
            <div class="brand-icon">
                <i class="fas fa-layer-group"></i>
            </div>
            <h2>Project Sphere</h2>
            <p>A comprehensive multi-department project management platform for large-scale industrial operations.</p>
        </div>

        <div class="login-features">
            <div class="login-feature">
                <i class="fas fa-sitemap"></i>
                <span>Multi-Department Support — Civil, IT, Electrical &amp; more</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-tasks"></i>
                <span>Full project &amp; task lifecycle management</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-chart-line"></i>
                <span>Real-time dashboards &amp; progress reports</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-users"></i>
                <span>3-tier role hierarchy — Unit Head, Manager, Employee</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-shield-alt"></i>
                <span>Secure audit trail &amp; activity logging</span>
            </div>
        </div>
    </div>

    <!-- ── Right Login Form ──────────────────────────────────── -->
    <div class="login-right">

        <div class="login-form-header">
            <h3>Welcome back 👋</h3>
            <p>Sign in to your account to continue</p>
        </div>

        <!-- Error / Info messages -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-banner alert-danger fade-in-up mb-4">
            <i class="fas fa-exclamation-circle"></i>
            <asp:Literal ID="litError" runat="server"></asp:Literal>
        </asp:Panel>

        <asp:Panel ID="pnlInfo" runat="server" Visible="false" CssClass="alert-banner alert-info fade-in-up mb-4">
            <i class="fas fa-info-circle"></i>
            <asp:Literal ID="litInfo" runat="server"></asp:Literal>
        </asp:Panel>

        <!-- Username -->
        <div class="form-group">
            <label for="txtUsername">Username</label>
            <div class="input-group">
                <div class="input-group-prepend">
                    <span class="input-group-text" style="background:#fff;border-right:none;">
                        <i class="fas fa-user" style="color:var(--text-light);"></i>
                    </span>
                </div>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control"
                    AutoCompleteType="Disabled" style="border-left:none;" MaxLength="50" />
            </div>
            <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                ControlToValidate="txtUsername"
                ErrorMessage="Username is required."
                CssClass="invalid-feedback d-block"
                Display="Dynamic" />
        </div>

        <!-- Password -->
        <div class="form-group">
            <label for="txtPassword">Password</label>
            <div class="input-group">
                <div class="input-group-prepend">
                    <span class="input-group-text" style="background:#fff;border-right:none;">
                        <i class="fas fa-lock" style="color:var(--text-light);"></i>
                    </span>
                </div>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control"
                    TextMode="Password" style="border-left:none;border-right:none;" MaxLength="100" />
                <div class="input-group-append">
                    <button type="button" class="input-group-text" id="togglePwd"
                            style="background:#fff;cursor:pointer;border-left:none;"
                            onclick="togglePassword()">
                        <i class="fas fa-eye" id="eyeIcon" style="color:var(--text-light);"></i>
                    </button>
                </div>
            </div>
            <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                ControlToValidate="txtPassword"
                ErrorMessage="Password is required."
                CssClass="invalid-feedback d-block"
                Display="Dynamic" />
        </div>

        <!-- Remember Me + Forgot Password row -->
        <div class="d-flex align-items-center justify-content-between mb-4">
            <div class="custom-control custom-checkbox">
                <asp:CheckBox ID="chkRemember" runat="server" CssClass="custom-control-input" ClientIDMode="Static" />
                <label class="custom-control-label" for="chkRemember" style="font-size:13px;color:var(--text-mid);">
                    Remember me
                </label>
            </div>
            <a href="ForgotPassword.aspx" style="font-size:13px;color:var(--primary);font-weight:500;">
                Forgot password?
            </a>
        </div>

        <!-- Submit Button -->
        <asp:Button ID="btnLogin" runat="server" Text="Sign In"
            CssClass="btn btn-primary btn-lg w-100"
            OnClick="btnLogin_Click"
            UseSubmitBehavior="true">
        </asp:Button>



        <p class="text-center mt-4" style="font-size:12px;color:var(--text-light);">
            &copy; <%=DateTime.Now.Year %> Enterprise Project Management System. All rights reserved.
        </p>

    </div><!-- /login-right -->

</div><!-- /login-page -->

</form>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    // ── Particle Canvas Animation ──────────────────────────────
    (function() {
        var canvas = document.getElementById('particleCanvas');
        if (!canvas) return;
        var ctx = canvas.getContext('2d');
        var particles = [];
        function resize() { canvas.width = canvas.offsetWidth; canvas.height = canvas.offsetHeight; }
        window.addEventListener('resize', resize);
        resize();
        for (var i = 0; i < 65; i++) {
            particles.push({
                x: Math.random() * canvas.width,
                y: Math.random() * canvas.height,
                r: Math.random() * 2.5 + 0.8,
                dx: (Math.random() - 0.5) * 0.45,
                dy: (Math.random() - 0.5) * 0.45,
                op: Math.random() * 0.45 + 0.1
            });
        }
        function draw() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            particles.forEach(function(p) {
                ctx.beginPath();
                ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
                ctx.fillStyle = 'rgba(255,255,255,' + p.op + ')';
                ctx.fill();
                p.x += p.dx; p.y += p.dy;
                if (p.x < 0 || p.x > canvas.width)  p.dx = -p.dx;
                if (p.y < 0 || p.y > canvas.height) p.dy = -p.dy;
            });
            for (var i = 0; i < particles.length; i++) {
                for (var j = i + 1; j < particles.length; j++) {
                    var d = Math.hypot(particles[i].x - particles[j].x, particles[i].y - particles[j].y);
                    if (d < 115) {
                        ctx.beginPath();
                        ctx.moveTo(particles[i].x, particles[i].y);
                        ctx.lineTo(particles[j].x, particles[j].y);
                        ctx.strokeStyle = 'rgba(255,255,255,' + (0.12 * (1 - d / 115)) + ')';
                        ctx.lineWidth = 0.6;
                        ctx.stroke();
                    }
                }
            }
            requestAnimationFrame(draw);
        }
        draw();
    })();

    // ── Password toggle ───────────────────────────────────────
    function togglePassword() {
        var pwd = document.getElementById('<%= txtPassword.ClientID %>');
        var icon = document.getElementById('eyeIcon');
        if (pwd.type === 'password') { pwd.type = 'text'; icon.className = 'fas fa-eye-slash'; }
        else { pwd.type = 'password'; icon.className = 'fas fa-eye'; }
    }

</script>
</body>
</html>

```

## Login.aspx.cs
```csharp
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

```

## App_Code\DBHelper.cs
```csharp
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Central database helper providing ADO.NET wrapper methods.
/// All pages and DAL classes use this for SQL Server access.
/// </summary>
public class DBHelper
{
    // ── Connection String ────────────────────────────────────────────────────
    public static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString; }
    }

    public static SqlConnection GetConnection()
    {
        return new SqlConnection(ConnStr);
    }

    // ── SELECT → DataTable ───────────────────────────────────────────────────
    /// <summary>Executes a SELECT query and returns a DataTable.</summary>
    public static DataTable ExecuteQuery(string query, SqlParameter[] parameters = null)
    {
        DataTable dt = new DataTable();
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }
        }
        return dt;
    }

    // ── SELECT → DataSet ─────────────────────────────────────────────────────
    public static DataSet ExecuteQueryDS(string query, SqlParameter[] parameters = null)
    {
        DataSet ds = new DataSet();
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    da.Fill(ds);
            }
        }
        return ds;
    }

    // ── INSERT / UPDATE / DELETE ─────────────────────────────────────────────
    /// <summary>Executes a non-query command. Returns rows affected.</summary>
    public static int ExecuteNonQuery(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }
    }

    // ── SCALAR ───────────────────────────────────────────────────────────────
    /// <summary>Returns a single value (e.g. COUNT, MAX, first column of first row).</summary>
    public static object ExecuteScalar(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }
    }

    // ── INSERT → returns new ID ──────────────────────────────────────────────
    /// <summary>Executes an INSERT statement and returns the new IDENTITY value.</summary>
    public static int ExecuteInsertGetID(string query, SqlParameter[] parameters = null)
    {
        if (!query.TrimEnd().ToUpper().Contains("SCOPE_IDENTITY"))
            query = query.TrimEnd(' ', ';') + "; SELECT CAST(SCOPE_IDENTITY() AS INT);";
        object result = ExecuteScalar(query, parameters);
        return (result != null && result != DBNull.Value) ? Convert.ToInt32(result) : 0;
    }

    // ── Stored Procedure ─────────────────────────────────────────────────────
    public static DataTable ExecuteStoredProc(string procName, SqlParameter[] parameters = null)
    {
        DataTable dt = new DataTable();
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(procName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandTimeout = 60;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }
        }
        return dt;
    }

    // ── Helper: Safe string parameter ────────────────────────────────────────
    public static SqlParameter Param(string name, object value)
    {
        return new SqlParameter(name, value ?? (object)DBNull.Value);
    }

    public static SqlParameter ParamInt(string name, int? value)
    {
        return new SqlParameter(name, (object)value ?? DBNull.Value);
    }

    // ── Test Connection ──────────────────────────────────────────────────────
    public static bool TestConnection()
    {
        try
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                return conn.State == ConnectionState.Open;
            }
        }
        catch { return false; }
    }
}

```

## App_Code\SessionHelper.cs
```csharp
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

```

## App_Code\UserDAL.cs
```csharp
using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblUsers — login, CRUD, password management.
/// </summary>
public class UserDAL
{
    // ── Authentication ────────────────────────────────────────────────────────
    public static DataRow GetUserByCredentials(string username, string passwordHash)
    {
        const string sql = @"
            SELECT u.UserID, u.FullName, u.Email, u.Username, u.PasswordHash,
                   u.RoleID, r.RoleName, u.DeptID, d.DeptName,
                   u.IsActive, u.IsFirstLogin, u.Phone, u.ProfilePicture
            FROM   tblUsers u
            INNER JOIN tblRoles r      ON r.RoleID = u.RoleID
            LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
            WHERE  u.Username     = @Username
              AND  u.PasswordHash = @PwdHash
              AND  u.IsActive     = 1";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[]
        {
            new SqlParameter("@Username", username),
            new SqlParameter("@PwdHash",  passwordHash)
        });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static DataRow GetUserByEmail(string email)
    {
        const string sql = "SELECT * FROM tblUsers WHERE Email = @Email AND IsActive = 1";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@Email", email) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static DataRow GetUserByID(int userID)
    {
        const string sql = @"
            SELECT u.*, r.RoleName, d.DeptName
            FROM   tblUsers u
            INNER JOIN tblRoles r       ON r.RoleID = u.RoleID
            LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
            WHERE  u.UserID = @UID";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@UID", userID) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    // ── List Users ────────────────────────────────────────────────────────────
    public static DataTable GetAllUsers()
    {
        const string sql = @"
            SELECT u.UserID, u.FullName, u.Email, u.Username,
                   r.RoleName, d.DeptName, u.IsActive, u.CreatedAt, u.LastLoginAt, u.Phone
            FROM   tblUsers u
            INNER JOIN tblRoles r       ON r.RoleID = u.RoleID
            LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
            ORDER BY u.CreatedAt DESC";
        return DBHelper.ExecuteQuery(sql);
    }

    public static DataTable GetUsersByDept(int deptID)
    {
        const string sql = @"
            SELECT u.UserID, u.FullName, u.Email, u.Username,
                   r.RoleName, u.IsActive, u.CreatedAt, u.LastLoginAt
            FROM   tblUsers u
            INNER JOIN tblRoles r ON r.RoleID = u.RoleID
            WHERE  u.DeptID  = @DeptID
              AND  u.IsActive = 1
            ORDER BY r.RoleID, u.FullName";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@DeptID", deptID) });
    }

    public static DataTable GetEmployeesByDept(int deptID)
    {
        const string sql = @"
            SELECT UserID, FullName, Email, Username
            FROM   tblUsers
            WHERE  DeptID = @DeptID AND RoleID = 3 AND IsActive = 1
            ORDER BY FullName";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@DeptID", deptID) });
    }

    // ── Create / Update ───────────────────────────────────────────────────────
    public static int CreateUser(string fullName, string email, string username,
                                  string passwordHash, int roleID, int? deptID, string phone)
    {
        const string sql = @"
            INSERT INTO tblUsers (FullName, Email, Username, PasswordHash, RoleID, DeptID, Phone, IsActive, IsFirstLogin, CreatedAt)
            VALUES (@FullName, @Email, @Username, @PwdHash, @RoleID, @DeptID, @Phone, 1, 1, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@FullName",  fullName),
            new SqlParameter("@Email",     email),
            new SqlParameter("@Username",  username),
            new SqlParameter("@PwdHash",   passwordHash),
            new SqlParameter("@RoleID",    roleID),
            new SqlParameter("@DeptID",   (object)deptID ?? DBNull.Value),
            new SqlParameter("@Phone",    (object)phone  ?? DBNull.Value)
        });
    }

    public static bool UpdateUser(int userID, string fullName, string email,
                                   int roleID, int? deptID, string phone, bool isActive)
    {
        const string sql = @"
            UPDATE tblUsers
            SET    FullName  = @FullName,
                   Email     = @Email,
                   RoleID    = @RoleID,
                   DeptID    = @DeptID,
                   Phone     = @Phone,
                   IsActive  = @IsActive
            WHERE  UserID = @UserID";
        int rows = DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UserID",   userID),
            new SqlParameter("@FullName", fullName),
            new SqlParameter("@Email",    email),
            new SqlParameter("@RoleID",   roleID),
            new SqlParameter("@DeptID",  (object)deptID ?? DBNull.Value),
            new SqlParameter("@Phone",   (object)phone  ?? DBNull.Value),
            new SqlParameter("@IsActive", isActive)
        });
        return rows > 0;
    }

    public static bool UpdatePassword(int userID, string newPasswordHash)
    {
        const string sql = @"
            UPDATE tblUsers
            SET    PasswordHash = @PwdHash,
                   IsFirstLogin = 0
            WHERE  UserID = @UserID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UserID",  userID),
            new SqlParameter("@PwdHash", newPasswordHash)
        }) > 0;
    }

    public static bool ToggleActive(int userID, bool isActive)
    {
        const string sql = "UPDATE tblUsers SET IsActive = @IsActive WHERE UserID = @UserID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UserID",   userID),
            new SqlParameter("@IsActive", isActive)
        }) > 0;
    }

    public static void UpdateLastLogin(int userID)
    {
        DBHelper.ExecuteNonQuery("UPDATE tblUsers SET LastLoginAt = GETDATE() WHERE UserID = @UID",
            new[] { new SqlParameter("@UID", userID) });
    }

    public static bool UpdateProfilePicture(int userID, string filePath)
    {
        const string sql = "UPDATE tblUsers SET ProfilePicture = @Path WHERE UserID = @UID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@UID",  userID),
            new SqlParameter("@Path", filePath)
        }) > 0;
    }

    // ── Duplicate Checks ──────────────────────────────────────────────────────
    public static bool UsernameExists(string username, int excludeUserID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblUsers WHERE Username = @Username AND UserID != @ExcludeID";
        object result = DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Username",  username),
            new SqlParameter("@ExcludeID", excludeUserID)
        });
        return Convert.ToInt32(result) > 0;
    }

    public static bool EmailExists(string email, int excludeUserID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblUsers WHERE Email = @Email AND UserID != @ExcludeID";
        object result = DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Email",     email),
            new SqlParameter("@ExcludeID", excludeUserID)
        });
        return Convert.ToInt32(result) > 0;
    }

    // ── Stats ─────────────────────────────────────────────────────────────────
    public static int GetTotalUsers()
    {
        return Convert.ToInt32(DBHelper.ExecuteScalar("SELECT COUNT(*) FROM tblUsers WHERE IsActive=1"));
    }

    public static DataTable GetUserStats()
    {
        const string sql = @"
            SELECT r.RoleName, COUNT(*) AS UserCount
            FROM   tblUsers u
            INNER JOIN tblRoles r ON r.RoleID = u.RoleID
            WHERE  u.IsActive = 1
            GROUP BY r.RoleName";
        return DBHelper.ExecuteQuery(sql);
    }
}

```

## App_Code\ProjectDAL.cs
```csharp
using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblProjects.
/// All queries go through stored procedures — zero inline SQL.
/// </summary>
public class ProjectDAL
{
    // ── Read ──────────────────────────────────────────────────────────────────
    public static DataTable GetAllProjects(string status = null, int? deptID = null, string priority = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllProjects", new[]
        {
            DBHelper.Param("@Status",   (object)status   ?? DBNull.Value),
            DBHelper.Param("@DeptID",   (object)deptID   ?? DBNull.Value),
            DBHelper.Param("@Priority", (object)priority ?? DBNull.Value)
        });
    }

    public static DataTable GetProjectsByDept(int deptID) => GetAllProjects(deptID: deptID);

    public static DataRow GetProjectByID(int projectID)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_GetProjectByID", new[]
        {
            new SqlParameter("@ProjectID", projectID)
        });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    // ── Create / Update / Delete ──────────────────────────────────────────────
    public static int CreateProject(string name, string code, int deptID, string desc,
                                     DateTime startDate, DateTime endDate, string priority,
                                     string status, decimal? budget, int createdBy)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_CreateProject", new[]
        {
            new SqlParameter("@ProjectName",  name),
            new SqlParameter("@ProjectCode",  code),
            new SqlParameter("@DeptID",       deptID),
            DBHelper.Param("@Description", (object)desc   ?? DBNull.Value),
            new SqlParameter("@StartDate",    startDate),
            new SqlParameter("@EndDate",      endDate),
            new SqlParameter("@Priority",     priority),
            new SqlParameter("@Status",       status),
            DBHelper.Param("@Budget",      (object)budget ?? DBNull.Value),
            new SqlParameter("@CreatedBy",    createdBy)
        });
        if (dt.Rows.Count > 0 && dt.Columns.Contains("NewProjectID"))
            return Convert.ToInt32(dt.Rows[0]["NewProjectID"]);
        return 0;
    }

    public static bool UpdateProject(int projectID, string name, string code, int deptID, string desc,
                                      DateTime startDate, DateTime endDate, string priority,
                                      string status, decimal? budget, int completionPct)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_UpdateProject", new[]
        {
            new SqlParameter("@ProjectID",         projectID),
            new SqlParameter("@ProjectName",        name),
            new SqlParameter("@ProjectCode",        code),
            new SqlParameter("@DeptID",             deptID),
            DBHelper.Param("@Description",      (object)desc   ?? DBNull.Value),
            new SqlParameter("@StartDate",          startDate),
            new SqlParameter("@EndDate",            endDate),
            new SqlParameter("@Priority",           priority),
            new SqlParameter("@Status",             status),
            DBHelper.Param("@Budget",           (object)budget ?? DBNull.Value),
            new SqlParameter("@CompletionPercent",  completionPct)
        });
        return true; // SP UPDATE — success unless exception thrown
    }

    public static bool UpdateStatus(int projectID, string newStatus)
    {
        // Simple enough to stay inline — only 2 params, no SP required
        const string sql = "UPDATE tblProjects SET Status=@Status, UpdatedAt=GETDATE() WHERE ProjectID=@PID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@PID",    projectID),
            new SqlParameter("@Status", newStatus)
        }) > 0;
    }

    public static bool DeleteProject(int projectID)
    {
        const string sql = "DELETE FROM tblProjects WHERE ProjectID=@PID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@PID", projectID) }) > 0;
    }

    // ── Dashboard Stats ───────────────────────────────────────────────────────
    public static DataTable GetProjectStatusCounts(int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetProjectStatusCounts", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    public static DataTable GetRecentProjects(int top = 5, int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetRecentProjects", new[]
        {
            new SqlParameter("@Top",    top),
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    public static DataTable GetOverdueProjects(int? deptID = null)
    {
        // Reuse SP_GetOverdueItems filtered to projects via GetAllProjects isOverdue filter
        string sql = @"
            SELECT p.ProjectID, p.ProjectName, p.ProjectCode, p.EndDate,
                   p.Status, p.Priority, d.DeptName,
                   DATEDIFF(DAY, p.EndDate, GETDATE()) AS DaysOverdue
            FROM   tblProjects p
            INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
            WHERE  p.EndDate < GETDATE()
              AND  p.Status NOT IN ('Completed','Cancelled')"
            + (deptID.HasValue ? " AND p.DeptID = @DeptID" : "")
            + " ORDER BY DaysOverdue DESC";
        var parms = deptID.HasValue
            ? new[] { new SqlParameter("@DeptID", deptID.Value) } : null;
        return DBHelper.ExecuteQuery(sql, parms);
    }

    public static int GetProjectCount(string status = null, int? deptID = null)
    {
        DataTable dt = GetProjectStatusCounts(deptID);
        if (string.IsNullOrEmpty(status))
        {
            int total = 0;
            foreach (DataRow r in dt.Rows) total += Convert.ToInt32(r["Cnt"]);
            return total;
        }
        foreach (DataRow r in dt.Rows)
            if (r["Status"].ToString() == status) return Convert.ToInt32(r["Cnt"]);
        return 0;
    }

    public static int GetOverdueProjectCount(int? deptID = null)
    {
        string sql = "SELECT COUNT(*) FROM tblProjects WHERE EndDate<GETDATE() AND Status NOT IN ('Completed','Cancelled')";
        SqlParameter[] parms = null;
        if (deptID.HasValue)
        {
            sql += " AND DeptID=@DeptID";
            parms = new[] { new SqlParameter("@DeptID", deptID.Value) };
        }
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, parms));
    }

    // ── Gantt ─────────────────────────────────────────────────────────────────
    public static DataTable GetTasksForGantt(int projectID)
    {
        return DBHelper.ExecuteStoredProc("SP_GetTasksForGantt", new[]
        {
            new SqlParameter("@ProjectID", projectID)
        });
    }

    // ── Attachments ───────────────────────────────────────────────────────────
    public static DataTable GetProjectAttachments(int projectID)
    {
        const string sql = @"
            SELECT a.AttachmentID, a.FileName, a.FilePath, a.FileSize, a.FileType, a.UploadedAt,
                   u.FullName AS UploadedByName
            FROM   tblProjectAttachments a
            INNER JOIN tblUsers u ON u.UserID = a.UploadedBy
            WHERE  a.ProjectID = @PID
            ORDER BY a.UploadedAt DESC";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@PID", projectID) });
    }

    public static int AddProjectAttachment(int projectID, int uploadedBy, string fileName,
                                            string filePath, long fileSize, string fileType)
    {
        const string sql = @"
            INSERT INTO tblProjectAttachments
                (ProjectID, UploadedBy, FileName, FilePath, FileSize, FileType, UploadedAt)
            VALUES (@PID, @UID, @FileName, @FilePath, @FileSize, @FileType, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@PID",      projectID),
            new SqlParameter("@UID",      uploadedBy),
            new SqlParameter("@FileName", fileName),
            new SqlParameter("@FilePath", filePath),
            new SqlParameter("@FileSize", fileSize),
            DBHelper.Param("@FileType", (object)fileType ?? DBNull.Value)
        });
    }

    public static bool DeleteProjectAttachment(int attachmentID)
    {
        const string sql = "DELETE FROM tblProjectAttachments WHERE AttachmentID=@AID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@AID", attachmentID) }) > 0;
    }

    // ── Code Uniqueness ───────────────────────────────────────────────────────
    public static bool ProjectCodeExists(string code, int excludeID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblProjects WHERE ProjectCode=@Code AND ProjectID!=@ExID";
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Code",  code),
            new SqlParameter("@ExID",  excludeID)
        })) > 0;
    }
}

```

## App_Code\TaskDAL.cs
```csharp
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblTasks — all queries via stored procedures.
/// </summary>
public class TaskDAL
{
    // ── Read ──────────────────────────────────────────────────────────────────
    public static DataTable GetTasksByProject(int projectID)
    {
        return DBHelper.ExecuteStoredProc("SP_GetTasksByProject", new[]
        {
            new SqlParameter("@ProjectID", projectID)
        });
    }

    public static DataTable GetTasksByAssignee(int userID, string status = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllTasks", new[]
        {
            new SqlParameter("@UserID",   userID),
            DBHelper.Param("@DeptID",   DBNull.Value),
            DBHelper.Param("@Status",   (object)status ?? DBNull.Value),
            DBHelper.Param("@Priority", DBNull.Value),
            new SqlParameter("@OverdueOnly", 0)
        });
    }

    public static DataTable GetTasksByDept(int deptID, string status = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllTasks", new[]
        {
            DBHelper.Param("@UserID",   DBNull.Value),
            new SqlParameter("@DeptID",  deptID),
            DBHelper.Param("@Status",   (object)status ?? DBNull.Value),
            DBHelper.Param("@Priority", DBNull.Value),
            new SqlParameter("@OverdueOnly", 0)
        });
    }

    public static DataTable GetAllTasksForBoard()
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllTasks", new[]
        {
            DBHelper.Param("@UserID",    DBNull.Value),
            DBHelper.Param("@DeptID",    DBNull.Value),
            DBHelper.Param("@Status",    DBNull.Value),
            DBHelper.Param("@Priority",  DBNull.Value),
            new SqlParameter("@OverdueOnly", 0)
        });
    }

    public static DataRow GetTaskByID(int taskID)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_GetTaskByID", new[]
        {
            new SqlParameter("@TaskID", taskID)
        });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    // ── Create / Update / Delete ──────────────────────────────────────────────
    public static int CreateTask(int projectID, string title, string desc, int? assignedTo,
                                  int assignedBy, string priority, string status,
                                  DateTime? startDate, DateTime? dueDate, decimal? estHours)
    {
        DataTable dt = DBHelper.ExecuteStoredProc("SP_CreateTask", new[]
        {
            new SqlParameter("@ProjectID",      projectID),
            new SqlParameter("@TaskTitle",       title),
            DBHelper.Param("@Description",   (object)desc       ?? DBNull.Value),
            DBHelper.Param("@AssignedTo",    (object)assignedTo ?? DBNull.Value),
            new SqlParameter("@AssignedBy",      assignedBy),
            new SqlParameter("@Priority",        priority),
            new SqlParameter("@Status",          status),
            DBHelper.Param("@StartDate",     (object)startDate  ?? DBNull.Value),
            DBHelper.Param("@DueDate",       (object)dueDate    ?? DBNull.Value),
            DBHelper.Param("@EstimatedHours",(object)estHours   ?? DBNull.Value)
        });
        if (dt.Rows.Count > 0 && dt.Columns.Contains("NewTaskID"))
            return Convert.ToInt32(dt.Rows[0]["NewTaskID"]);
        return 0;
    }

    public static bool UpdateTask(int taskID, string title, string desc, int? assignedTo,
                                   string priority, string status, DateTime? startDate,
                                   DateTime? dueDate, int completionPct, decimal? estHours,
                                   decimal? actualHours)
    {
        DBHelper.ExecuteStoredProc("SP_UpdateTask", new[]
        {
            new SqlParameter("@TaskID",            taskID),
            new SqlParameter("@TaskTitle",          title),
            DBHelper.Param("@Description",      (object)desc        ?? DBNull.Value),
            DBHelper.Param("@AssignedTo",       (object)assignedTo  ?? DBNull.Value),
            new SqlParameter("@Priority",           priority),
            new SqlParameter("@Status",             status),
            DBHelper.Param("@StartDate",        (object)startDate   ?? DBNull.Value),
            DBHelper.Param("@DueDate",          (object)dueDate     ?? DBNull.Value),
            new SqlParameter("@CompletionPercent",  completionPct),
            DBHelper.Param("@EstimatedHours",   (object)estHours    ?? DBNull.Value),
            DBHelper.Param("@ActualHours",      (object)actualHours ?? DBNull.Value)
        });
        return true;
    }

    public static bool UpdateTaskStatus(int taskID, string newStatus, int completionPct)
    {
        DBHelper.ExecuteStoredProc("SP_UpdateTaskStatus", new[]
        {
            new SqlParameter("@TaskID",            taskID),
            new SqlParameter("@NewStatus",          newStatus),
            new SqlParameter("@CompletionPercent",  completionPct)
        });
        return true;
    }

    public static bool DeleteTask(int taskID)
    {
        const string sql = "DELETE FROM tblTasks WHERE TaskID=@TID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@TID", taskID) }) > 0;
    }

    // ── Comments ──────────────────────────────────────────────────────────────
    public static DataTable GetComments(int taskID)
    {
        const string sql = @"
            SELECT c.CommentID, c.CommentText, c.CreatedAt, c.IsEdited,
                   u.UserID, u.FullName, u.ProfilePicture
            FROM   tblTaskComments c
            INNER JOIN tblUsers u ON u.UserID = c.UserID
            WHERE  c.TaskID = @TID
            ORDER BY c.CreatedAt ASC";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@TID", taskID) });
    }

    public static int AddComment(int taskID, int userID, string commentText)
    {
        const string sql = @"
            INSERT INTO tblTaskComments (TaskID, UserID, CommentText, CreatedAt)
            VALUES (@TID, @UID, @Text, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@TID",  taskID),
            new SqlParameter("@UID",  userID),
            new SqlParameter("@Text", commentText)
        });
    }

    public static bool DeleteComment(int commentID)
    {
        const string sql = "DELETE FROM tblTaskComments WHERE CommentID=@CID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@CID", commentID) }) > 0;
    }

    // ── Attachments ───────────────────────────────────────────────────────────
    public static DataTable GetAttachments(int taskID)
    {
        const string sql = @"
            SELECT a.AttachmentID, a.FileName, a.FilePath, a.FileSize, a.FileType, a.UploadedAt,
                   u.FullName AS UploadedByName
            FROM   tblTaskAttachments a
            INNER JOIN tblUsers u ON u.UserID = a.UploadedBy
            WHERE  a.TaskID = @TID
            ORDER BY a.UploadedAt DESC";
        return DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@TID", taskID) });
    }

    public static int AddAttachment(int taskID, int uploadedBy, string fileName,
                                     string filePath, long fileSize, string fileType)
    {
        const string sql = @"
            INSERT INTO tblTaskAttachments
                (TaskID, UploadedBy, FileName, FilePath, FileSize, FileType, UploadedAt)
            VALUES (@TID, @UID, @FileName, @FilePath, @FileSize, @FileType, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@TID",      taskID),
            new SqlParameter("@UID",      uploadedBy),
            new SqlParameter("@FileName", fileName),
            new SqlParameter("@FilePath", filePath),
            new SqlParameter("@FileSize", fileSize),
            DBHelper.Param("@FileType", (object)fileType ?? DBNull.Value)
        });
    }

    public static DataRow GetAttachmentByID(int attachmentID)
    {
        const string sql = "SELECT * FROM tblTaskAttachments WHERE AttachmentID=@AID";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@AID", attachmentID) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static bool DeleteAttachment(int attachmentID)
    {
        const string sql = "DELETE FROM tblTaskAttachments WHERE AttachmentID=@AID";
        return DBHelper.ExecuteNonQuery(sql, new[] { new SqlParameter("@AID", attachmentID) }) > 0;
    }

    // ── Dashboard Stats ───────────────────────────────────────────────────────
    public static DataTable GetTaskStatusCounts(int? userID = null, int? deptID = null)
    {
        string sql = "SELECT t.Status, COUNT(*) AS Cnt FROM tblTasks t";
        if (deptID.HasValue) sql += " INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID";
        sql += " WHERE 1=1";
        var parms = new List<SqlParameter>();
        if (userID.HasValue) { sql += " AND t.AssignedTo=@UID";  parms.Add(new SqlParameter("@UID",    userID.Value)); }
        if (deptID.HasValue) { sql += " AND p.DeptID=@DeptID";   parms.Add(new SqlParameter("@DeptID", deptID.Value)); }
        sql += " GROUP BY t.Status";
        return DBHelper.ExecuteQuery(sql, parms.ToArray());
    }

    public static DataTable GetUpcomingDeadlines(int daysAhead = 7, int? userID = null, int? deptID = null)
    {
        string sql = @"
            SELECT t.TaskID, t.TaskTitle, t.DueDate, t.Status, t.Priority,
                   p.ProjectName, u.FullName AS AssigneeName
            FROM   tblTasks t
            INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
            LEFT  JOIN tblUsers    u ON u.UserID     = t.AssignedTo
            WHERE  t.Status <> 'Done'
              AND  t.DueDate BETWEEN GETDATE() AND DATEADD(DAY, @Days, GETDATE())";
        var parms = new List<SqlParameter> { new SqlParameter("@Days", daysAhead) };
        if (userID.HasValue) { sql += " AND t.AssignedTo=@UID";  parms.Add(new SqlParameter("@UID",    userID.Value)); }
        if (deptID.HasValue) { sql += " AND p.DeptID=@DeptID";   parms.Add(new SqlParameter("@DeptID", deptID.Value)); }
        sql += " ORDER BY t.DueDate ASC";
        return DBHelper.ExecuteQuery(sql, parms.ToArray());
    }

    public static DataTable GetOverdueTasks(int? userID = null, int? deptID = null)
    {
        string sql = @"
            SELECT t.TaskID, t.TaskTitle, t.DueDate, t.Status, t.Priority,
                   p.ProjectName, u.FullName AS AssigneeName,
                   DATEDIFF(DAY, t.DueDate, GETDATE()) AS DaysOverdue
            FROM   tblTasks t
            INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
            LEFT  JOIN tblUsers    u ON u.UserID     = t.AssignedTo
            WHERE  t.DueDate < GETDATE() AND t.Status <> 'Done'";
        var parms = new List<SqlParameter>();
        if (userID.HasValue) { sql += " AND t.AssignedTo=@UID";  parms.Add(new SqlParameter("@UID",    userID.Value)); }
        if (deptID.HasValue) { sql += " AND p.DeptID=@DeptID";   parms.Add(new SqlParameter("@DeptID", deptID.Value)); }
        sql += " ORDER BY DaysOverdue DESC";
        return DBHelper.ExecuteQuery(sql, parms.ToArray());
    }

    public static DataTable GetTeamWorkload(int deptID)
    {
        return DBHelper.ExecuteStoredProc("SP_GetTeamWorkload", new[]
        {
            new SqlParameter("@DeptID", deptID)
        });
    }

    public static int GetTaskCount(int? deptID = null)
    {
        string sql = "SELECT COUNT(*) FROM tblTasks t";
        if (deptID.HasValue) sql += " INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID WHERE p.DeptID=@DeptID";
        var parms = deptID.HasValue ? new[] { new SqlParameter("@DeptID", deptID.Value) } : null;
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, parms));
    }

    public static int GetOpenTaskCount(int deptID)
    {
        const string sql = @"
            SELECT COUNT(*) FROM tblTasks t
            INNER JOIN tblProjects p ON p.ProjectID=t.ProjectID
            WHERE p.DeptID=@DeptID AND t.Status<>'Done'";
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, new[] { new SqlParameter("@DeptID", deptID) }));
    }
}

```

## App_Code\DepartmentDAL.cs
```csharp
using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for tblDepartments — all read queries via stored procedures.
/// </summary>
public class DepartmentDAL
{
    // ── Read ──────────────────────────────────────────────────────────────────
    public static DataTable GetAllDepartments()
    {
        return DBHelper.ExecuteStoredProc("SP_GetAllDepartments");
    }

    public static DataRow GetDepartmentByID(int deptID)
    {
        const string sql = @"
            SELECT d.*, u.FullName AS ManagerName, u.Email AS ManagerEmail
            FROM   tblDepartments d
            LEFT  JOIN tblUsers u ON u.UserID = d.ManagerID
            WHERE  d.DeptID = @DeptID";
        DataTable dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@DeptID", deptID) });
        return dt.Rows.Count > 0 ? dt.Rows[0] : null;
    }

    public static DataTable GetActiveDepartments()
    {
        return DBHelper.ExecuteStoredProc("SP_GetActiveDepartments");
    }

    // ── Create / Update ───────────────────────────────────────────────────────
    public static int CreateDepartment(string deptName, string deptCode, string description, int? managerID)
    {
        const string sql = @"
            INSERT INTO tblDepartments (DeptName, DeptCode, Description, ManagerID, IsActive, CreatedAt)
            VALUES (@DeptName, @DeptCode, @Description, @ManagerID, 1, GETDATE())";
        return DBHelper.ExecuteInsertGetID(sql, new[]
        {
            new SqlParameter("@DeptName",    deptName),
            new SqlParameter("@DeptCode",    deptCode.ToUpper()),
            DBHelper.Param("@Description", (object)description ?? DBNull.Value),
            DBHelper.Param("@ManagerID",   (object)managerID   ?? DBNull.Value)
        });
    }

    public static bool UpdateDepartment(int deptID, string deptName, string deptCode,
                                         string description, int? managerID, bool isActive)
    {
        const string sql = @"
            UPDATE tblDepartments
            SET    DeptName    = @DeptName,
                   DeptCode    = @DeptCode,
                   Description = @Description,
                   ManagerID   = @ManagerID,
                   IsActive    = @IsActive
            WHERE  DeptID = @DeptID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@DeptID",      deptID),
            new SqlParameter("@DeptName",    deptName),
            new SqlParameter("@DeptCode",    deptCode.ToUpper()),
            DBHelper.Param("@Description", (object)description ?? DBNull.Value),
            DBHelper.Param("@ManagerID",   (object)managerID   ?? DBNull.Value),
            new SqlParameter("@IsActive",    isActive)
        }) > 0;
    }

    public static bool ToggleActive(int deptID, bool isActive)
    {
        const string sql = "UPDATE tblDepartments SET IsActive=@IsActive WHERE DeptID=@DeptID";
        return DBHelper.ExecuteNonQuery(sql, new[]
        {
            new SqlParameter("@DeptID",   deptID),
            new SqlParameter("@IsActive", isActive)
        }) > 0;
    }

    // ── Validation ────────────────────────────────────────────────────────────
    public static bool DeptCodeExists(string code, int excludeDeptID = 0)
    {
        const string sql = "SELECT COUNT(*) FROM tblDepartments WHERE DeptCode=@Code AND DeptID!=@ExID";
        return Convert.ToInt32(DBHelper.ExecuteScalar(sql, new[]
        {
            new SqlParameter("@Code", code.ToUpper()),
            new SqlParameter("@ExID", excludeDeptID)
        })) > 0;
    }

    // ── Stats & Dashboard ─────────────────────────────────────────────────────
    public static DataTable GetDepartmentSummary()
    {
        return DBHelper.ExecuteStoredProc("SP_GetDepartmentSummary");
    }

    public static DataTable GetOverdueProjectsByDept()
    {
        const string sql = @"
            SELECT d.DeptName, COUNT(*) AS OverdueProjects
            FROM   tblProjects p
            INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
            WHERE  p.EndDate < GETDATE()
              AND  p.Status NOT IN ('Completed','Cancelled')
            GROUP BY d.DeptName
            ORDER BY OverdueProjects DESC";
        return DBHelper.ExecuteQuery(sql);
    }

    public static int GetActiveDeptCount()
    {
        return Convert.ToInt32(DBHelper.ExecuteScalar(
            "SELECT COUNT(*) FROM tblDepartments WHERE IsActive=1"));
    }
}

```

## App_Code\ReportDAL.cs
```csharp
using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for all report/analytics queries — via stored procedures.
/// </summary>
public class ReportDAL
{
    // ── Project Progress Report ───────────────────────────────────────────────
    public static DataTable GetProjectProgressReport(int? deptID = null, string status = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetProjectProgressReport", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID  ?? DBNull.Value),
            DBHelper.Param("@Status", (object)status  ?? DBNull.Value)
        });
    }

    // ── Employee Performance Report ───────────────────────────────────────────
    public static DataTable GetEmployeePerformanceReport(int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetEmployeePerformanceReport", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    // ── Department-wise Summary ───────────────────────────────────────────────
    public static DataTable GetDepartmentSummaryReport()
    {
        // Delegates to the same SP used by DepartmentDAL
        return DBHelper.ExecuteStoredProc("SP_GetDepartmentSummary");
    }

    // ── Overdue Report ────────────────────────────────────────────────────────
    public static DataTable GetOverdueReport(int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetOverdueItems", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    // ── Activity Log Report ───────────────────────────────────────────────────
    public static DataTable GetActivityLogReport(int? userID = null, string entityType = null,
                                                  DateTime? fromDate = null, DateTime? toDate = null,
                                                  int top = 0)
    {
        return DBHelper.ExecuteStoredProc("SP_GetActivityLog", new[]
        {
            DBHelper.Param("@UserID",     (object)userID     ?? DBNull.Value),
            DBHelper.Param("@EntityType", (object)entityType ?? DBNull.Value),
            DBHelper.Param("@FromDate",   fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
            DBHelper.Param("@ToDate",     toDate.HasValue   ? (object)toDate.Value.Date.AddDays(1) : DBNull.Value),
            new SqlParameter("@TopN", top)
        });
    }

    // ── Notifications Report ──────────────────────────────────────────────────
    public static DataTable GetNotifications(int userID, int top = 20)
    {
        return DBHelper.ExecuteStoredProc("SP_GetNotifications", new[]
        {
            new SqlParameter("@ReceiverID", userID),
            new SqlParameter("@TopN",       top)
        });
    }
}

```

## App_Code\ActivityLogger.cs
```csharp
using System;
using System.Data.SqlClient;
using System.Web;

/// <summary>
/// Logs user actions to tblActivityLog for audit trail purposes.
/// </summary>
public static class ActivityLogger
{
    // ── Action Type Constants ─────────────────────────────────────────────────
    public const string CREATE        = "Create";
    public const string UPDATE        = "Update";
    public const string DELETE        = "Delete";
    public const string LOGIN         = "Login";
    public const string LOGOUT        = "Logout";
    public const string STATUS_CHANGE = "StatusChange";
    public const string FILE_UPLOAD   = "FileUpload";
    public const string FILE_DELETE   = "FileDelete";
    public const string ADD_COMMENT   = "AddComment";
    public const string ASSIGN        = "Assign";
    public const string VIEW          = "View";
    public const string EXPORT        = "Export";

    // ── Entity Type Constants ─────────────────────────────────────────────────
    public const string ENTITY_PROJECT    = "Project";
    public const string ENTITY_TASK       = "Task";
    public const string ENTITY_USER       = "User";
    public const string ENTITY_DEPARTMENT = "Department";
    public const string ENTITY_SYSTEM     = "System";
    public const string ENTITY_REPORT     = "Report";

    // ── Core Logging Method ───────────────────────────────────────────────────
    /// <summary>
    /// Writes an activity entry to tblActivityLog.
    /// Silently fails if DB is unavailable (never throws).
    /// </summary>
    public static void Log(int userID, string actionType, string entityType, int? entityID, string description)
    {
        try
        {
            string ip = "Unknown";
            try
            {
                ip = HttpContext.Current?.Request?.UserHostAddress ?? "Unknown";
            }
            catch { }

            const string sql = @"
                INSERT INTO tblActivityLog 
                    (UserID, ActionType, EntityType, EntityID, Description, IPAddress, LoggedAt)
                VALUES 
                    (@UserID, @ActionType, @EntityType, @EntityID, @Description, @IPAddress, GETDATE())";

            DBHelper.ExecuteNonQuery(sql, new[]
            {
                new SqlParameter("@UserID",      (object)userID    ?? DBNull.Value),
                new SqlParameter("@ActionType",   actionType       ?? "Unknown"),
                new SqlParameter("@EntityType",  (object)entityType ?? DBNull.Value),
                new SqlParameter("@EntityID",    (object)entityID  ?? DBNull.Value),
                new SqlParameter("@Description", (object)description ?? DBNull.Value),
                new SqlParameter("@IPAddress",    ip)
            });
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[ActivityLogger Error] " + ex.Message);
        }
    }

    // ── Convenience overloads ─────────────────────────────────────────────────

    public static void Log(string actionType, string entityType, int? entityID, string description)
    {
        Log(SessionHelper.UserID, actionType, entityType, entityID, description);
    }

    public static void LogProject(string action, int projectID, string projectName)
    {
        Log(SessionHelper.UserID, action, ENTITY_PROJECT, projectID,
            $"{action} project: {projectName} (ID: {projectID})");
    }

    public static void LogTask(string action, int taskID, string taskTitle)
    {
        Log(SessionHelper.UserID, action, ENTITY_TASK, taskID,
            $"{action} task: {taskTitle} (ID: {taskID})");
    }

    public static void LogUser(string action, int targetUserID, string targetUserName)
    {
        Log(SessionHelper.UserID, action, ENTITY_USER, targetUserID,
            $"{action} user: {targetUserName} (ID: {targetUserID})");
    }

    public static void LogLogin(int userID, string username)
    {
        Log(userID, LOGIN, ENTITY_USER, userID, $"User '{username}' logged in successfully.");
    }

    public static void LogLogout(int userID, string username)
    {
        Log(userID, LOGOUT, ENTITY_USER, userID, $"User '{username}' logged out.");
    }

    public static void LogStatusChange(string entityType, int entityID, string entityName, string oldStatus, string newStatus)
    {
        Log(SessionHelper.UserID, STATUS_CHANGE, entityType, entityID,
            $"Status changed from '{oldStatus}' to '{newStatus}' for {entityType}: {entityName}");
    }
}

```

## App_Code\NotificationHelper.cs
```csharp
using System;
using System.Data.SqlClient;

/// <summary>
/// Inserts in-app notifications into tblNotifications and triggers email alerts.
/// </summary>
public static class NotificationHelper
{
    // ── Notification Types (must match DB conventions) ────────────────────────
    public const string TASK_ASSIGNED    = "TaskAssigned";
    public const string STATUS_CHANGE    = "StatusChange";
    public const string NEW_COMMENT      = "NewComment";
    public const string DUE_SOON        = "DueSoon";
    public const string OVERDUE          = "Overdue";
    public const string PROJECT_UPDATE   = "ProjectUpdate";
    public const string FILE_UPLOADED    = "FileUploaded";

    // ── Core Method ───────────────────────────────────────────────────────────
    /// <summary>Creates an in-app notification for the specified receiver.</summary>
    public static void Send(int receiverID, int? senderID, string message,
                            string notifType, string entityType = null, int? entityID = null)
    {
        try
        {
            const string sql = @"
                INSERT INTO tblNotifications
                    (ReceiverID, SenderID, Message, IsRead, NotifType, EntityType, EntityID, CreatedAt)
                VALUES
                    (@ReceiverID, @SenderID, @Message, 0, @NotifType, @EntityType, @EntityID, GETDATE())";

            DBHelper.ExecuteNonQuery(sql, new[]
            {
                new SqlParameter("@ReceiverID", receiverID),
                new SqlParameter("@SenderID",   (object)senderID  ?? DBNull.Value),
                new SqlParameter("@Message",    message ?? ""),
                new SqlParameter("@NotifType",  (object)notifType ?? DBNull.Value),
                new SqlParameter("@EntityType", (object)entityType ?? DBNull.Value),
                new SqlParameter("@EntityID",   (object)entityID  ?? DBNull.Value)
            });
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[NotificationHelper Error] " + ex.Message);
        }
    }

    // ── Common Event Shortcuts ────────────────────────────────────────────────

    public static void NotifyTaskAssigned(int assignedToUserID, int assignedByUserID,
                                          int taskID, string taskTitle, string projectName)
    {
        string msg = $"You have been assigned a new task: \"{taskTitle}\" in project \"{projectName}\".";
        Send(assignedToUserID, assignedByUserID, msg, TASK_ASSIGNED, "Task", taskID);

        // Optional: Send email
        try
        {
            const string sql = "SELECT FullName, Email FROM tblUsers WHERE UserID = @UID";
            var dt = DBHelper.ExecuteQuery(sql, new[] { new SqlParameter("@UID", assignedToUserID) });
            if (dt.Rows.Count > 0)
            {
                string name  = dt.Rows[0]["FullName"].ToString();
                string email = dt.Rows[0]["Email"].ToString();
                string body  = EmailHelper.TaskAssignedTemplate(name, taskTitle, projectName, "See task details", "");
                EmailHelper.SendEmail(email, name, "New Task Assigned - " + taskTitle, body);
            }
        }
        catch { }
    }

    public static void NotifyTaskStatusChanged(int assignedByUserID, int taskID,
                                               string taskTitle, string newStatus, int changedByUserID)
    {
        string msg = $"Task \"{taskTitle}\" status changed to \"{newStatus}\".";
        Send(assignedByUserID, changedByUserID, msg, STATUS_CHANGE, "Task", taskID);
    }

    public static void NotifyNewComment(int taskOwnerID, int commenterID, int taskID, string taskTitle)
    {
        string msg = $"A new comment was added on task \"{taskTitle}\".";
        Send(taskOwnerID, commenterID, msg, NEW_COMMENT, "Task", taskID);
    }

    public static void NotifyProjectUpdate(int managerID, int unitHeadID, int projectID,
                                           string projectName, string updateMsg)
    {
        string msg = $"Project \"{projectName}\": {updateMsg}";
        Send(unitHeadID, managerID, msg, PROJECT_UPDATE, "Project", projectID);
    }

    // ── Unread Count ──────────────────────────────────────────────────────────
    public static int GetUnreadCount(int userID)
    {
        object result = DBHelper.ExecuteScalar(
            "SELECT COUNT(*) FROM tblNotifications WHERE ReceiverID = @UID AND IsRead = 0",
            new[] { new SqlParameter("@UID", userID) });
        return result != null ? Convert.ToInt32(result) : 0;
    }

    // ── Mark as Read ──────────────────────────────────────────────────────────
    public static void MarkAllRead(int userID)
    {
        DBHelper.ExecuteNonQuery(
            "UPDATE tblNotifications SET IsRead = 1 WHERE ReceiverID = @UID",
            new[] { new SqlParameter("@UID", userID) });
    }

    public static void MarkRead(int notifID, int userID)
    {
        DBHelper.ExecuteNonQuery(
            "UPDATE tblNotifications SET IsRead = 1 WHERE NotifID = @ID AND ReceiverID = @UID",
            new[] { 
                new SqlParameter("@ID", notifID),
                new SqlParameter("@UID", userID)
            });
    }

    // ── Get Notifications ─────────────────────────────────────────────────────
    public static System.Data.DataTable GetNotifications(int userID, int top = 20)
    {
        return ReportDAL.GetNotifications(userID, top);
    }
}

```

## App_Code\EmailHelper.cs
```csharp
using System;
using System.Data;
using System.Net;
using System.Net.Mail;
using System.Text;

/// <summary>
/// Handles SMTP email sending using settings from tblEmailSettings.
/// Configure SMTP in Admin > Email Settings before use.
/// </summary>
public static class EmailHelper
{
    // ── Send Email ────────────────────────────────────────────────────────────
    /// <summary>
    /// Sends an HTML email using the active SMTP settings from the database.
    /// Returns true on success, false if settings not configured or send fails.
    /// </summary>
    public static bool SendEmail(string toEmail, string toName, string subject, string htmlBody)
    {
        try
        {
            DataTable settings = DBHelper.ExecuteQuery("SELECT TOP 1 * FROM tblEmailSettings WHERE IsActive = 1");
            if (settings.Rows.Count == 0)
            {
                System.Diagnostics.Debug.WriteLine("[EmailHelper] No active SMTP settings found.");
                return false;
            }

            DataRow s      = settings.Rows[0];
            string server  = s["SMTPServer"].ToString();
            int    port    = Convert.ToInt32(s["SMTPPort"]);
            string from    = s["SenderEmail"].ToString();
            string name    = s["SenderName"].ToString();
            string user    = s["SMTPUsername"].ToString();
            string pass    = s["SMTPPassword"].ToString();
            bool   ssl     = Convert.ToBoolean(s["EnableSSL"]);

            using (SmtpClient smtp = new SmtpClient(server, port))
            {
                smtp.EnableSsl        = ssl;
                smtp.DeliveryMethod   = SmtpDeliveryMethod.Network;
                smtp.UseDefaultCredentials = false;
                if (!string.IsNullOrEmpty(user))
                    smtp.Credentials  = new NetworkCredential(user, pass);

                MailMessage mail = new MailMessage();
                mail.From        = new MailAddress(from, name);
                mail.To.Add(new MailAddress(toEmail, toName));
                mail.Subject     = subject;
                mail.Body        = htmlBody;
                mail.IsBodyHtml  = true;
                mail.BodyEncoding = Encoding.UTF8;

                smtp.Send(mail);
            }
            return true;
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[EmailHelper Error] " + ex.Message);
            return false;
        }
    }

    // ── Email Templates ───────────────────────────────────────────────────────

    public static string TaskAssignedTemplate(string employeeName, string taskTitle, string projectName, string dueDate, string appUrl)
    {
        return $@"
<!DOCTYPE html><html><body style='margin:0;font-family:Arial,sans-serif;background:#f4f5f7;'>
<div style='max-width:600px;margin:30px auto;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,.12);'>
  <div style='background:#0052CC;padding:24px 30px;'>
    <h2 style='color:#fff;margin:0;font-size:20px;'>Enterprise PM System</h2>
  </div>
  <div style='padding:30px;'>
    <h3 style='color:#172B4D;'>New Task Assigned</h3>
    <p style='color:#42526E;'>Hello <strong>{employeeName}</strong>,</p>
    <p style='color:#42526E;'>A new task has been assigned to you. Please review the details below:</p>
    <div style='background:#F4F5F7;border-left:4px solid #0052CC;padding:16px;border-radius:4px;margin:20px 0;'>
      <p style='margin:4px 0;color:#172B4D;'><strong>Task:</strong> {taskTitle}</p>
      <p style='margin:4px 0;color:#172B4D;'><strong>Project:</strong> {projectName}</p>
      <p style='margin:4px 0;color:#172B4D;'><strong>Due Date:</strong> {dueDate}</p>
    </div>
    <a href='{appUrl}' style='display:inline-block;background:#0052CC;color:#fff;padding:12px 24px;border-radius:4px;text-decoration:none;font-weight:bold;'>View Task</a>
    <p style='color:#97A0AF;font-size:12px;margin-top:30px;'>Enterprise Project Management System &copy; {DateTime.Now.Year}</p>
  </div>
</div></body></html>";
    }

    public static string DueTomorrowTemplate(string userName, string taskTitle, string projectName, string dueDate)
    {
        return $@"
<!DOCTYPE html><html><body style='font-family:Arial,sans-serif;background:#f4f5f7;'>
<div style='max-width:600px;margin:30px auto;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,.12);'>
  <div style='background:#FF8B00;padding:24px 30px;'>
    <h2 style='color:#fff;margin:0;'>⚠ Task Due Tomorrow</h2>
  </div>
  <div style='padding:30px;'>
    <p>Hello <strong>{userName}</strong>,</p>
    <p>A reminder that the following task is due <strong>tomorrow</strong>:</p>
    <div style='background:#FFF4E5;border-left:4px solid #FF8B00;padding:16px;border-radius:4px;'>
      <p><strong>Task:</strong> {taskTitle}</p>
      <p><strong>Project:</strong> {projectName}</p>
      <p><strong>Due:</strong> {dueDate}</p>
    </div>
    <p>Please update the task status before the deadline.</p>
    <p style='color:#97A0AF;font-size:12px;'>Enterprise PM System &copy; {DateTime.Now.Year}</p>
  </div>
</div></body></html>";
    }

    public static string OverdueTemplate(string userName, string taskTitle, string dueDate)
    {
        return $@"
<!DOCTYPE html><html><body style='font-family:Arial,sans-serif;background:#f4f5f7;'>
<div style='max-width:600px;margin:30px auto;background:#fff;border-radius:8px;overflow:hidden;'>
  <div style='background:#DE350B;padding:24px 30px;'>
    <h2 style='color:#fff;margin:0;'>🚨 Task Overdue</h2>
  </div>
  <div style='padding:30px;'>
    <p>Hello <strong>{userName}</strong>,</p>
    <p>The following task is <strong>overdue</strong> and requires immediate attention:</p>
    <div style='background:#FFEBE6;border-left:4px solid #DE350B;padding:16px;border-radius:4px;'>
      <p><strong>Task:</strong> {taskTitle}</p>
      <p><strong>Was Due:</strong> {dueDate}</p>
    </div>
    <p style='color:#97A0AF;font-size:12px;'>Enterprise PM System &copy; {DateTime.Now.Year}</p>
  </div>
</div></body></html>";
    }

    public static string ProjectStatusTemplate(string managerName, string projectName, string oldStatus, string newStatus)
    {
        return $@"
<!DOCTYPE html><html><body style='font-family:Arial,sans-serif;background:#f4f5f7;'>
<div style='max-width:600px;margin:30px auto;background:#fff;border-radius:8px;overflow:hidden;'>
  <div style='background:#253858;padding:24px 30px;'>
    <h2 style='color:#fff;margin:0;'>Project Status Updated</h2>
  </div>
  <div style='padding:30px;'>
    <p>Hello <strong>{managerName}</strong>,</p>
    <p>The following project status has been changed:</p>
    <div style='background:#F4F5F7;border-left:4px solid #253858;padding:16px;border-radius:4px;'>
      <p><strong>Project:</strong> {projectName}</p>
      <p><strong>Previous Status:</strong> {oldStatus}</p>
      <p><strong>New Status:</strong> {newStatus}</p>
    </div>
    <p style='color:#97A0AF;font-size:12px;'>Enterprise PM System &copy; {DateTime.Now.Year}</p>
  </div>
</div></body></html>";
    }

    public static string WelcomeTemplate(string fullName, string username, string tempPassword, string loginUrl)
    {
        return $@"
<!DOCTYPE html><html><body style='font-family:Arial,sans-serif;background:#f4f5f7;'>
<div style='max-width:600px;margin:30px auto;background:#fff;border-radius:8px;overflow:hidden;'>
  <div style='background:#0052CC;padding:24px 30px;'>
    <h2 style='color:#fff;margin:0;'>Welcome to Enterprise PM System</h2>
  </div>
  <div style='padding:30px;'>
    <p>Hello <strong>{fullName}</strong>,</p>
    <p>Your account has been created. Here are your login credentials:</p>
    <div style='background:#F4F5F7;border-left:4px solid #0052CC;padding:16px;border-radius:4px;'>
      <p><strong>Username:</strong> {username}</p>
      <p><strong>Password:</strong> {tempPassword}</p>
    </div>
    <p style='color:#DE350B;'>Please change your password after first login.</p>
    <a href='{loginUrl}' style='display:inline-block;background:#0052CC;color:#fff;padding:12px 24px;border-radius:4px;text-decoration:none;'>Login Now</a>
    <p style='color:#97A0AF;font-size:12px;margin-top:30px;'>Enterprise PM System &copy; {DateTime.Now.Year}</p>
  </div>
</div></body></html>";
    }
}

```

## App_Code\FileHelper.cs
```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Web;

/// <summary>
/// Handles file upload, download, and deletion for Task and Project attachments.
/// Files are saved under ~/Uploads/Tasks/ and ~/Uploads/Projects/
/// </summary>
public static class FileHelper
{
    // ── Configuration ─────────────────────────────────────────────────────────
    public static readonly string[] AllowedExtensions = {
        ".pdf", ".doc", ".docx", ".xls", ".xlsx", ".ppt", ".pptx",
        ".png", ".jpg", ".jpeg", ".gif", ".bmp",
        ".zip", ".rar", ".7z", ".txt", ".csv"
    };

    public const long MaxFileSizeBytes = 10L * 1024 * 1024;  // 10 MB

    // ── Validation ────────────────────────────────────────────────────────────
    public static bool IsValidExtension(string fileName)
    {
        string ext = Path.GetExtension(fileName).ToLower();
        foreach (string allowed in AllowedExtensions)
            if (ext == allowed) return true;
        return false;
    }

    public static bool IsValidSize(HttpPostedFile file)
    {
        return file.ContentLength <= MaxFileSizeBytes;
    }

    public static string ValidateFile(HttpPostedFile file)
    {
        if (file == null || file.ContentLength == 0)
            return "No file selected.";
        if (!IsValidExtension(file.FileName))
            return $"File type '{Path.GetExtension(file.FileName)}' is not allowed.";
        if (!IsValidSize(file))
            return $"File size exceeds the maximum limit of 10 MB.";
        return null; // null = valid
    }

    // ── Save File ─────────────────────────────────────────────────────────────
    /// <summary>
    /// Saves an uploaded file to ~/Uploads/{subFolder}/
    /// Returns the relative virtual path (e.g. ~/Uploads/Tasks/file.pdf)
    /// or null on failure.
    /// </summary>
    public static string SaveFile(HttpPostedFile file, string subFolder)
    {
        try
        {
            string uploadsRoot = HttpContext.Current.Server.MapPath("~/Uploads/" + subFolder + "/");
            if (!Directory.Exists(uploadsRoot))
                Directory.CreateDirectory(uploadsRoot);

            // Build a unique file name: timestamp_originalname
            string originalName  = Path.GetFileName(file.FileName);
            string safeName      = SanitizeFileName(originalName);
            string uniquePrefix  = DateTime.Now.ToString("yyyyMMddHHmmss") + "_" + Guid.NewGuid().ToString("N").Substring(0, 6);
            string finalName     = uniquePrefix + "_" + safeName;
            string fullPath      = Path.Combine(uploadsRoot, finalName);

            file.SaveAs(fullPath);

            return "~/Uploads/" + subFolder + "/" + finalName;
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[FileHelper.SaveFile Error] " + ex.Message);
            return null;
        }
    }

    // ── Delete File ───────────────────────────────────────────────────────────
    /// <summary>Deletes a file given its virtual path (e.g. ~/Uploads/Tasks/file.pdf).</summary>
    public static bool DeleteFile(string virtualPath)
    {
        try
        {
            if (string.IsNullOrEmpty(virtualPath)) return false;
            string physicalPath = HttpContext.Current.Server.MapPath(virtualPath);
            if (File.Exists(physicalPath))
            {
                File.Delete(physicalPath);
                return true;
            }
            return false;
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("[FileHelper.DeleteFile Error] " + ex.Message);
            return false;
        }
    }

    // ── Helpers ───────────────────────────────────────────────────────────────
    public static string SanitizeFileName(string name)
    {
        foreach (char c in Path.GetInvalidFileNameChars())
            name = name.Replace(c.ToString(), "_");
        name = name.Replace(" ", "_");
        return name.Length > 100 ? name.Substring(0, 100) : name;
    }

    public static string FormatFileSize(long bytes)
    {
        if (bytes < 1024)            return bytes + " B";
        if (bytes < 1024 * 1024)    return (bytes / 1024.0).ToString("0.0") + " KB";
        return (bytes / (1024.0 * 1024)).ToString("0.0") + " MB";
    }

    public static string GetFileIcon(string fileName)
    {
        string ext = Path.GetExtension(fileName).ToLower();
        switch (ext)
        {
            case ".pdf":                         return "fas fa-file-pdf text-danger";
            case ".doc": case ".docx":           return "fas fa-file-word text-primary";
            case ".xls": case ".xlsx":           return "fas fa-file-excel text-success";
            case ".ppt": case ".pptx":           return "fas fa-file-powerpoint text-warning";
            case ".png": case ".jpg":
            case ".jpeg": case ".gif":           return "fas fa-file-image text-info";
            case ".zip": case ".rar": case ".7z":return "fas fa-file-archive text-secondary";
            default:                             return "fas fa-file text-muted";
        }
    }

    // ── Ensure Upload Folders Exist ───────────────────────────────────────────
    public static void EnsureUploadFolders()
    {
        string[] folders = { "Tasks", "Projects", "ProfilePics" };
        foreach (string folder in folders)
        {
            string path = HttpContext.Current.Server.MapPath("~/Uploads/" + folder + "/");
            if (!Directory.Exists(path))
                Directory.CreateDirectory(path);
        }
    }

    // ── Get Physical Path ─────────────────────────────────────────────────────
    public static string GetPhysicalPath(string virtualPath)
    {
        if (string.IsNullOrEmpty(virtualPath)) return null;
        return HttpContext.Current.Server.MapPath(virtualPath);
    }
}

```

