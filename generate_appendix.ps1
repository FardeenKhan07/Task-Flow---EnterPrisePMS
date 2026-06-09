$baseDir = "c:\Users\hp\.gemini\antigravity\scratch\EnterpriseProjectMS"
$outPath = "$baseDir\Appendix_SourceCode.md"

$files = @(
    "Web.config",
    "Global.asax",
    "Login.aspx",
    "Login.aspx.cs",
    "App_Code\DBHelper.cs",
    "App_Code\SessionHelper.cs",
    "App_Code\UserDAL.cs",
    "App_Code\ProjectDAL.cs",
    "App_Code\TaskDAL.cs",
    "App_Code\DepartmentDAL.cs",
    "App_Code\ReportDAL.cs",
    "App_Code\ActivityLogger.cs",
    "App_Code\NotificationHelper.cs",
    "App_Code\EmailHelper.cs",
    "App_Code\FileHelper.cs"
)

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine("# Appendix: Project Source Code")
[void]$sb.AppendLine("This document contains the core source code files for the Enterprise Project Management System.")
[void]$sb.AppendLine()

foreach ($f in $files) {
    $filePath = Join-Path $baseDir $f
    if (Test-Path $filePath) {
        [void]$sb.AppendLine("## $f")
        $ext = [System.IO.Path]::GetExtension($f).ToLower()
        $lang = "csharp"
        if ($ext -eq ".aspx" -or $ext -eq ".asax") { $lang = "html" }
        if ($ext -eq ".config") { $lang = "xml" }
        
        [void]$sb.AppendLine('```' + $lang)
        $content = [System.IO.File]::ReadAllText($filePath)
        [void]$sb.AppendLine($content)
        [void]$sb.AppendLine('```')
        [void]$sb.AppendLine()
    }
}

[System.IO.File]::WriteAllText($outPath, $sb.ToString(), [System.Text.Encoding]::UTF8)
Write-Output "Appendix created at $outPath"
