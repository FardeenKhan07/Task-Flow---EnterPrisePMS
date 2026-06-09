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
