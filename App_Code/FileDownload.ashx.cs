using System;
using System.IO;
using System.Web;

/// <summary>
/// Secure file download handler.
/// GET: ?aid=N&type={task|project}
/// </summary>
public class FileDownload : IHttpHandler, System.Web.SessionState.IRequiresSessionState
{
    public void ProcessRequest(HttpContext ctx)
    {
        if (SessionHelper.UserID == 0) { ctx.Response.Redirect("~/Login.aspx"); return; }

        if (!int.TryParse(ctx.Request.QueryString["aid"], out int attachID))
        { ctx.Response.StatusCode = 400; return; }

        string type = ctx.Request.QueryString["type"] ?? "task";

        string filePath  = null;
        string fileName  = null;

        if (type == "task")
        {
            var row = TaskDAL.GetAttachmentByID(attachID);
            if (row != null) { filePath = row["FilePath"].ToString(); fileName = row["FileName"].ToString(); }
        }
        else
        {
            const string sql = "SELECT FilePath, FileName FROM tblProjectAttachments WHERE AttachmentID = @AID";
            var dt = DBHelper.ExecuteQuery(sql, new[] { new System.Data.SqlClient.SqlParameter("@AID", attachID) });
            if (dt.Rows.Count > 0) { filePath = dt.Rows[0]["FilePath"].ToString(); fileName = dt.Rows[0]["FileName"].ToString(); }
        }

        if (filePath == null) { ctx.Response.StatusCode = 404; return; }

        string physicalPath = FileHelper.GetPhysicalPath(filePath);
        if (!File.Exists(physicalPath)) { ctx.Response.StatusCode = 404; return; }

        string ext = Path.GetExtension(fileName).ToLower();
        string mime = GetMime(ext);

        ctx.Response.Clear();
        ctx.Response.ContentType = mime;
        ctx.Response.AddHeader("Content-Disposition", $"attachment; filename=\"{fileName}\"");
        ctx.Response.AddHeader("Content-Length", new FileInfo(physicalPath).Length.ToString());
        ctx.Response.TransmitFile(physicalPath);
        ctx.Response.End();
    }

    private string GetMime(string ext)
    {
        switch (ext)
        {
            case ".pdf":  return "application/pdf";
            case ".doc":  return "application/msword";
            case ".docx": return "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
            case ".xls":  return "application/vnd.ms-excel";
            case ".xlsx": return "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
            case ".ppt":  return "application/vnd.ms-powerpoint";
            case ".pptx": return "application/vnd.openxmlformats-officedocument.presentationml.presentation";
            case ".png":  return "image/png";
            case ".jpg": case ".jpeg": return "image/jpeg";
            case ".gif":  return "image/gif";
            case ".zip":  return "application/zip";
            case ".rar":  return "application/x-rar-compressed";
            case ".txt":  return "text/plain";
            case ".csv":  return "text/csv";
            default:      return "application/octet-stream";
        }
    }

    public bool IsReusable => false;
}
