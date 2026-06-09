-- ============================================================
-- FIX ALL: Enterprise PM - Complete Stored Procedure Fixes
-- Run this in SSMS against EnterpriseProjectMS database
-- Fixes all DataBinding crashes across Manager, Employee,
-- and Unit Head dashboards and Reports page
-- ============================================================

USE EnterpriseProjectMS;
GO

PRINT '=== Starting SP fixes... ==='
GO

-- ============================================================
-- FIX 1: SP_GetRecentProjects — Add ProjectCode (fixes Manager Dashboard)
-- ============================================================
IF OBJECT_ID('SP_GetRecentProjects', 'P') IS NOT NULL
    DROP PROCEDURE SP_GetRecentProjects;
GO
CREATE PROCEDURE SP_GetRecentProjects
    @Top    INT = 5,
    @DeptID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Top)
        p.ProjectID,
        p.ProjectName,
        p.ProjectCode,       -- was missing — caused Manager Dashboard crash
        p.Status,
        p.Priority,
        p.CompletionPercent,
        p.EndDate,
        d.DeptName,
        CASE WHEN p.EndDate < GETDATE() AND p.Status NOT IN ('Completed','Cancelled')
             THEN 1 ELSE 0 END AS IsOverdue
    FROM   tblProjects p
    INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
    WHERE  (@DeptID IS NULL OR p.DeptID = @DeptID)
    ORDER BY p.UpdatedAt DESC;
END
GO
PRINT '✓ SP_GetRecentProjects updated'
GO

-- ============================================================
-- FIX 2: SP_GetDepartmentSummary — Add TotalTasks, DoneTasks, TotalBudget
--         (fixes Reports page → Department Summary tab crash)
-- ============================================================
IF OBJECT_ID('SP_GetDepartmentSummary', 'P') IS NOT NULL
    DROP PROCEDURE SP_GetDepartmentSummary;
GO
CREATE PROCEDURE SP_GetDepartmentSummary
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.DeptID,
        d.DeptName,
        d.DeptCode,
        COUNT(DISTINCT p.ProjectID)                                       AS TotalProjects,
        SUM(CASE WHEN p.Status = 'Active'    THEN 1 ELSE 0 END)           AS ActiveProjects,
        SUM(CASE WHEN p.Status = 'Completed' THEN 1 ELSE 0 END)           AS CompletedProjects,
        SUM(CASE WHEN p.Status = 'OnHold'    THEN 1 ELSE 0 END)           AS OnHoldProjects,
        COUNT(DISTINCT u.UserID)                                          AS TeamSize,
        ISNULL(AVG(CAST(p.CompletionPercent AS FLOAT)), 0)               AS AvgCompletion,
        -- Added columns for Reports page Department Summary tab:
        COUNT(t.TaskID)                                                   AS TotalTasks,
        SUM(CASE WHEN t.Status = 'Done' THEN 1 ELSE 0 END)               AS DoneTasks,
        ISNULL(SUM(p.Budget), 0)                                         AS TotalBudget
    FROM   tblDepartments d
    LEFT JOIN tblProjects p ON p.DeptID = d.DeptID
    LEFT JOIN tblUsers    u ON u.DeptID = d.DeptID AND u.IsActive = 1 AND u.RoleID = 3
    LEFT JOIN tblTasks    t ON t.ProjectID = p.ProjectID
    WHERE  d.IsActive = 1
    GROUP BY d.DeptID, d.DeptName, d.DeptCode
    ORDER BY d.DeptName;
END
GO
PRINT '✓ SP_GetDepartmentSummary updated (TotalTasks, DoneTasks, TotalBudget added)'
GO

-- ============================================================
-- FIX 3: SP_GetProjectProgressReport — Ensure all columns present
--         (used in Reports page → Project Progress tab)
-- ============================================================
IF OBJECT_ID('SP_GetProjectProgressReport', 'P') IS NOT NULL
    DROP PROCEDURE SP_GetProjectProgressReport;
GO
CREATE PROCEDURE SP_GetProjectProgressReport
    @DeptID INT = NULL,
    @Status NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        p.ProjectID, p.ProjectName, p.ProjectCode, d.DeptName,
        p.Status, p.Priority, p.StartDate, p.EndDate,
        p.CompletionPercent, p.Budget,
        COUNT(t.TaskID)                                               AS TotalTasks,
        SUM(CASE WHEN t.Status = 'Done'       THEN 1 ELSE 0 END)     AS DoneTasks,
        SUM(CASE WHEN t.Status = 'InProgress' THEN 1 ELSE 0 END)     AS InProgressTasks,
        SUM(CASE WHEN t.Status = 'ToDo'       THEN 1 ELSE 0 END)     AS ToDoTasks,
        SUM(CASE WHEN t.DueDate < GETDATE() AND t.Status <> 'Done'
                 THEN 1 ELSE 0 END)                                  AS OverdueTasks,
        ISNULL(SUM(t.EstimatedHours), 0)                             AS TotalEstHours,
        ISNULL(SUM(t.ActualHours), 0)                                AS TotalActualHours,
        u.FullName                                                   AS ManagerName,
        CASE WHEN p.EndDate < GETDATE() AND p.Status NOT IN ('Completed','Cancelled')
             THEN 1 ELSE 0 END                                       AS IsOverdue,
        DATEDIFF(DAY, p.StartDate, p.EndDate)                        AS DurationDays
    FROM   tblProjects p
    INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
    LEFT  JOIN tblUsers       u ON u.UserID = d.ManagerID
    LEFT  JOIN tblTasks       t ON t.ProjectID = p.ProjectID
    WHERE  (@DeptID IS NULL OR p.DeptID = @DeptID)
      AND  (@Status IS NULL OR p.Status = @Status)
    GROUP BY p.ProjectID, p.ProjectName, p.ProjectCode, d.DeptName,
             p.Status, p.Priority, p.StartDate, p.EndDate,
             p.CompletionPercent, p.Budget, u.FullName
    ORDER BY d.DeptName, p.ProjectName;
END
GO
PRINT '✓ SP_GetProjectProgressReport updated'
GO

-- ============================================================
-- FIX 4: SP_GetEmployeePerformanceReport — Ensure all columns present
--         (used in Reports page → Employee Performance tab)
-- ============================================================
IF OBJECT_ID('SP_GetEmployeePerformanceReport', 'P') IS NOT NULL
    DROP PROCEDURE SP_GetEmployeePerformanceReport;
GO
CREATE PROCEDURE SP_GetEmployeePerformanceReport
    @DeptID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.UserID, u.FullName, u.Email, d.DeptName,
        COUNT(t.TaskID)                                               AS TotalAssigned,
        SUM(CASE WHEN t.Status = 'Done'       THEN 1 ELSE 0 END)     AS Completed,
        SUM(CASE WHEN t.Status = 'InProgress' THEN 1 ELSE 0 END)     AS InProgress,
        SUM(CASE WHEN t.Status = 'ToDo'       THEN 1 ELSE 0 END)     AS ToDo,
        SUM(CASE WHEN t.DueDate < GETDATE() AND t.Status <> 'Done'
                 THEN 1 ELSE 0 END)                                  AS Overdue,
        ISNULL(SUM(t.EstimatedHours), 0)                             AS TotalEstHours,
        ISNULL(SUM(t.ActualHours), 0)                                AS TotalActualHours,
        CASE WHEN COUNT(t.TaskID) > 0
             THEN CAST(SUM(CASE WHEN t.Status = 'Done' THEN 1 ELSE 0 END) * 100.0 / COUNT(t.TaskID) AS DECIMAL(5,1))
             ELSE 0 END                                              AS CompletionRate
    FROM   tblUsers u
    INNER JOIN tblDepartments d ON d.DeptID = u.DeptID
    LEFT  JOIN tblTasks       t ON t.AssignedTo = u.UserID
    WHERE  u.RoleID = 3 AND u.IsActive = 1
      AND  (@DeptID IS NULL OR u.DeptID = @DeptID)
    GROUP BY u.UserID, u.FullName, u.Email, d.DeptName
    ORDER BY d.DeptName, CompletionRate DESC;
END
GO
PRINT '✓ SP_GetEmployeePerformanceReport updated'
GO

-- ============================================================
-- FIX 5: SP_GetOverdueItems — Ensure all columns present
--         (used in Reports page → Overdue tab & Admin Dashboard)
-- ============================================================
IF OBJECT_ID('SP_GetOverdueItems', 'P') IS NOT NULL
    DROP PROCEDURE SP_GetOverdueItems;
GO
CREATE PROCEDURE SP_GetOverdueItems
    @DeptID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        'Project' AS ItemType,
        p.ProjectID AS EntityID,
        p.ProjectName AS EntityName,
        p.Status,
        p.Priority,
        p.EndDate AS DueDate,
        d.DeptName,
        u.FullName AS ResponsiblePerson,
        DATEDIFF(DAY, p.EndDate, GETDATE()) AS DaysOverdue
    FROM   tblProjects p
    INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
    LEFT  JOIN tblUsers       u ON u.UserID = d.ManagerID
    WHERE  p.EndDate < GETDATE()
      AND  p.Status NOT IN ('Completed','Cancelled')
      AND  (@DeptID IS NULL OR p.DeptID = @DeptID)

    UNION ALL

    SELECT
        'Task' AS ItemType,
        t.TaskID AS EntityID,
        t.TaskTitle AS EntityName,
        t.Status,
        t.Priority,
        t.DueDate,
        d.DeptName,
        ua.FullName AS ResponsiblePerson,
        DATEDIFF(DAY, t.DueDate, GETDATE()) AS DaysOverdue
    FROM   tblTasks       t
    INNER JOIN tblProjects    p  ON p.ProjectID = t.ProjectID
    INNER JOIN tblDepartments d  ON d.DeptID    = p.DeptID
    LEFT  JOIN tblUsers       ua ON ua.UserID   = t.AssignedTo
    WHERE  t.DueDate < GETDATE()
      AND  t.Status <> 'Done'
      AND  (@DeptID IS NULL OR p.DeptID = @DeptID)

    ORDER BY DaysOverdue DESC;
END
GO
PRINT '✓ SP_GetOverdueItems updated'
GO

PRINT ''
PRINT '==================================================='
PRINT 'All SP fixes applied successfully!'
PRINT 'Fixed: SP_GetRecentProjects'
PRINT 'Fixed: SP_GetDepartmentSummary (+ TotalTasks, DoneTasks, TotalBudget)'
PRINT 'Fixed: SP_GetProjectProgressReport'
PRINT 'Fixed: SP_GetEmployeePerformanceReport'  
PRINT 'Fixed: SP_GetOverdueItems'
PRINT '==================================================='
GO
