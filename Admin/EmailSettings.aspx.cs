using System;
using System.Data;
using System.Web.UI;

public partial class Admin_EmailSettings : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1);
        var master = Master as MasterPage;
        if (master != null) master.SetBreadcrumb("Administration", "Email Settings");

        if (!IsPostBack)
            LoadSettings();
    }

    private void LoadSettings()
    {
        DataTable dt = DBHelper.ExecuteQuery("SELECT TOP 1 * FROM tblEmailSettings");
        if (dt.Rows.Count > 0)
        {
            DataRow r = dt.Rows[0];
            txtSMTPServer.Text   = r["SMTPServer"].ToString();
            txtPort.Text         = r["SMTPPort"].ToString();
            txtSenderEmail.Text  = r["SenderEmail"].ToString();
            txtSenderName.Text   = r["SenderName"].ToString();
            txtSMTPUser.Text     = r["SMTPUsername"].ToString();
            // Password not loaded for security
            chkSSL.Checked    = Convert.ToBoolean(r["EnableSSL"]);
            chkActive.Checked = Convert.ToBoolean(r["IsActive"]);

            if (chkActive.Checked)
            {
                smtpStatusBadge.InnerText = "Active";
                smtpStatusBadge.Attributes["class"] = "badge-status status-active";
            }
            else
            {
                smtpStatusBadge.InnerText = "Inactive";
                smtpStatusBadge.Attributes["class"] = "badge-status status-cancelled";
            }
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string server   = txtSMTPServer.Text.Trim();
        int    port     = int.TryParse(txtPort.Text, out int p) ? p : 587;
        string fromEmail = txtSenderEmail.Text.Trim();
        string fromName  = txtSenderName.Text.Trim();
        string user      = txtSMTPUser.Text.Trim();
        string pass      = txtSMTPPass.Text; // may be empty if not changed
        bool   ssl       = chkSSL.Checked;
        bool   active    = chkActive.Checked;

        // Check if exists
        int count = Convert.ToInt32(DBHelper.ExecuteScalar("SELECT COUNT(*) FROM tblEmailSettings"));
        string sql;
        if (count == 0)
        {
            sql = @"INSERT INTO tblEmailSettings (SMTPServer,SMTPPort,SenderEmail,SenderName,SMTPUsername,SMTPPassword,EnableSSL,IsActive)
                    VALUES (@Srv,@Port,@FromEmail,@FromName,@User,@Pass,@SSL,@Active)";
        }
        else
        {
            sql = @"UPDATE tblEmailSettings SET SMTPServer=@Srv,SMTPPort=@Port,SenderEmail=@FromEmail,
                    SenderName=@FromName,SMTPUsername=@User," +
                    (string.IsNullOrEmpty(pass) ? "" : "SMTPPassword=@Pass,") +
                    "EnableSSL=@SSL,IsActive=@Active WHERE SettingID=(SELECT TOP 1 SettingID FROM tblEmailSettings)";
        }

        var parmList = new System.Collections.Generic.List<System.Data.SqlClient.SqlParameter>
        {
            new System.Data.SqlClient.SqlParameter("@Srv",       server),
            new System.Data.SqlClient.SqlParameter("@Port",      port),
            new System.Data.SqlClient.SqlParameter("@FromEmail", fromEmail),
            new System.Data.SqlClient.SqlParameter("@FromName",  fromName),
            new System.Data.SqlClient.SqlParameter("@User",      user),
            new System.Data.SqlClient.SqlParameter("@SSL",       ssl),
            new System.Data.SqlClient.SqlParameter("@Active",    active)
        };
        if (!string.IsNullOrEmpty(pass) || count == 0)
            parmList.Add(new System.Data.SqlClient.SqlParameter("@Pass", pass));

        DBHelper.ExecuteNonQuery(sql, parmList.ToArray());
        ActivityLogger.Log(ActivityLogger.UPDATE, ActivityLogger.ENTITY_SYSTEM, null, "Email settings updated.");

        pnlSuccess.Visible = true;
        litSuccess.Text    = "Email settings saved successfully.";
        LoadSettings();
    }

    protected void btnTest_Click(object sender, EventArgs e)
    {
        string testEmail = SessionHelper.Email;
        bool sent = EmailHelper.SendEmail(testEmail, SessionHelper.FullName,
            "Test Email — Enterprise PM System",
            $"<p>This is a test email from Enterprise PM System.<br/>Sent at: {DateTime.Now}</p>");

        if (sent)
        {
            pnlSuccess.Visible = true;
            litSuccess.Text    = $"Test email sent to {testEmail}. Please check your inbox.";
        }
        else
        {
            pnlError.Visible = true;
            litError.Text    = "Failed to send test email. Check SMTP settings and ensure notifications are enabled.";
        }
    }
}
