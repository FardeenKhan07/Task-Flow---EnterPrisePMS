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
