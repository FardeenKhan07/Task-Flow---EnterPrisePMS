-- ============================================================
-- EnterpriseProjectMS - View All Tables with Data
-- Run this in SSMS to see data in every table
-- ============================================================

USE EnterpriseProjectMS;
GO

-- ============================================================
-- 1. ROLES
-- ============================================================
PRINT '=== tblRoles ===';
SELECT
    RoleID,
    RoleName
FROM tblRoles
ORDER BY RoleID;

-- ============================================================
-- 2. DEPARTMENTS (with Manager Name joined)
-- ============================================================
PRINT '=== tblDepartments ===';
SELECT
    d.DeptID,
    d.DeptName,
    d.DeptCode,
    d.Description,
    d.IsActive,
    u.FullName   AS ManagerName,
    d.CreatedAt
FROM tblDepartments d
LEFT JOIN tblUsers u ON u.UserID = d.ManagerID
ORDER BY d.DeptID;

-- ============================================================
-- 3. USERS (password hash hidden for security)
-- ============================================================
PRINT '=== tblUsers ===';
SELECT
    u.UserID,
    u.FullName,
    u.Email,
    u.Username,
    r.RoleName,
    d.DeptName,
    u.Phone,
    u.IsActive,
    u.IsFirstLogin,
    u.CreatedAt,
    u.LastLoginAt
FROM tblUsers u
JOIN  tblRoles       r ON r.RoleID = u.RoleID
LEFT JOIN tblDepartments d ON d.DeptID = u.DeptID
ORDER BY u.RoleID, u.UserID;

-- ============================================================
-- 4. PROJECTS (with Dept and Creator name)
-- ============================================================
PRINT '=== tblProjects ===';
SELECT
    p.ProjectID,
    p.ProjectCode,
    p.ProjectName,
    d.DeptName,
    p.Priority,
    p.Status,
    p.StartDate,
    p.EndDate,
    p.Budget,
    p.CompletionPercent,
    u.FullName   AS CreatedBy,
    p.CreatedAt
FROM tblProjects p
JOIN tblDepartments d ON d.DeptID  = p.DeptID
JOIN tblUsers       u ON u.UserID  = p.CreatedBy
ORDER BY p.ProjectID;

-- ============================================================
-- 5. TASKS (with Project name, Assigned-to, Assigned-by)
-- ============================================================
PRINT '=== tblTasks ===';
SELECT
    t.TaskID,
    p.ProjectCode,
    t.TaskTitle,
    t.Priority,
    t.Status,
    t.StartDate,
    t.DueDate,
    t.CompletionPercent,
    t.EstimatedHours,
    t.ActualHours,
    ua.FullName  AS AssignedTo,
    ub.FullName  AS AssignedBy
FROM tblTasks t
JOIN tblProjects p ON p.ProjectID = t.ProjectID
LEFT JOIN tblUsers ua ON ua.UserID = t.AssignedTo
JOIN      tblUsers ub ON ub.UserID = t.AssignedBy
ORDER BY t.ProjectID, t.TaskID;

-- ============================================================
-- 6. TASK COMMENTS
-- ============================================================
PRINT '=== tblTaskComments ===';
SELECT
    c.CommentID,
    c.TaskID,
    t.TaskTitle,
    u.FullName   AS CommentedBy,
    c.CommentText,
    c.IsEdited,
    c.CreatedAt
FROM tblTaskComments c
JOIN tblTasks t ON t.TaskID   = c.TaskID
JOIN tblUsers u ON u.UserID   = c.UserID
ORDER BY c.CommentID;

-- ============================================================
-- 7. TASK ATTACHMENTS
-- ============================================================
PRINT '=== tblTaskAttachments ===';
SELECT
    a.AttachmentID,
    a.TaskID,
    t.TaskTitle,
    u.FullName   AS UploadedBy,
    a.FileName,
    a.FileType,
    a.FileSize,
    a.UploadedAt
FROM tblTaskAttachments a
JOIN tblTasks t ON t.TaskID = a.TaskID
JOIN tblUsers u ON u.UserID = a.UploadedBy
ORDER BY a.AttachmentID;

-- ============================================================
-- 8. PROJECT ATTACHMENTS
-- ============================================================
PRINT '=== tblProjectAttachments ===';
SELECT
    a.AttachmentID,
    a.ProjectID,
    p.ProjectName,
    u.FullName   AS UploadedBy,
    a.FileName,
    a.FileType,
    a.FileSize,
    a.UploadedAt
FROM tblProjectAttachments a
JOIN tblProjects p ON p.ProjectID = a.ProjectID
JOIN tblUsers    u ON u.UserID    = a.UploadedBy
ORDER BY a.AttachmentID;

-- ============================================================
-- 9. TASK DEPENDENCIES
-- ============================================================
PRINT '=== tblTaskDependencies ===';
SELECT
    td.DependencyID,
    t1.TaskTitle  AS Task,
    t2.TaskTitle  AS DependsOn
FROM tblTaskDependencies td
JOIN tblTasks t1 ON t1.TaskID = td.TaskID
JOIN tblTasks t2 ON t2.TaskID = td.DependsOnTaskID
ORDER BY td.DependencyID;

-- ============================================================
-- 10. NOTIFICATIONS
-- ============================================================
PRINT '=== tblNotifications ===';
SELECT
    n.NotifID,
    r.FullName   AS Receiver,
    s.FullName   AS Sender,
    n.NotifType,
    n.Message,
    n.IsRead,
    n.EntityType,
    n.EntityID,
    n.CreatedAt
FROM tblNotifications n
JOIN  tblUsers r ON r.UserID = n.ReceiverID
LEFT JOIN tblUsers s ON s.UserID = n.SenderID
ORDER BY n.CreatedAt DESC;

-- ============================================================
-- 11. ACTIVITY LOG
-- ============================================================
PRINT '=== tblActivityLog ===';
SELECT
    l.LogID,
    u.FullName   AS UserName,
    l.ActionType,
    l.EntityType,
    l.EntityID,
    l.Description,
    l.IPAddress,
    l.LoggedAt
FROM tblActivityLog l
LEFT JOIN tblUsers u ON u.UserID = l.UserID
ORDER BY l.LoggedAt DESC;

-- ============================================================
-- 12. EMAIL SETTINGS
-- ============================================================
PRINT '=== tblEmailSettings ===';
SELECT
    SettingID,
    SMTPServer,
    SMTPPort,
    SenderEmail,
    SenderName,
    SMTPUsername,
    EnableSSL,
    IsActive
FROM tblEmailSettings;

-- ============================================================
-- SUMMARY: Row counts for every table
-- ============================================================
PRINT '=== TABLE ROW COUNTS ===';
SELECT 'tblRoles'              AS TableName, COUNT(*) AS TotalRows FROM tblRoles
UNION ALL
SELECT 'tblDepartments',                     COUNT(*)             FROM tblDepartments
UNION ALL
SELECT 'tblUsers',                           COUNT(*)             FROM tblUsers
UNION ALL
SELECT 'tblProjects',                        COUNT(*)             FROM tblProjects
UNION ALL
SELECT 'tblTasks',                           COUNT(*)             FROM tblTasks
UNION ALL
SELECT 'tblTaskComments',                    COUNT(*)             FROM tblTaskComments
UNION ALL
SELECT 'tblTaskAttachments',                 COUNT(*)             FROM tblTaskAttachments
UNION ALL
SELECT 'tblProjectAttachments',              COUNT(*)             FROM tblProjectAttachments
UNION ALL
SELECT 'tblTaskDependencies',                COUNT(*)             FROM tblTaskDependencies
UNION ALL
SELECT 'tblNotifications',                   COUNT(*)             FROM tblNotifications
UNION ALL
SELECT 'tblActivityLog',                     COUNT(*)             FROM tblActivityLog
UNION ALL
SELECT 'tblEmailSettings',                   COUNT(*)             FROM tblEmailSettings
ORDER BY TableName;
