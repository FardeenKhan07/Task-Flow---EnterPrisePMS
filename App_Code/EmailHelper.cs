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
