-- ============================================================
-- Enterprise Project Management System
-- Stored Procedures Script
-- Run AFTER CreateDatabase.sql
-- Execute in SSMS against EnterpriseProjectMS database
-- ============================================================

USE EnterpriseProjectMS;
GO

-- ============================================================
-- SP: Get All Projects (with filters)
-- ============================================================
IF OBJECT_ID('SP_GetAllProjects', 'P') IS NOT NULL DROP PROCEDURE SP_GetAllProjects;
GO
CREATE PROCEDURE SP_GetAllProjects
    @Status   NVARCHAR(20)  = NULL,
    @DeptID   INT           = NULL,
    @Priority NVARCHAR(20)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        p.ProjectID, p.ProjectName, p.ProjectCode, p.Priority, p.Status,
        p.StartDate, p.EndDate, p.CompletionPercent, p.Budget,
        p.CreatedAt, p.UpdatedAt,
        d.DeptName, d.DeptCode,
        u.FullName AS CreatedByName,
        (SELECT COUNT(*) FROM tblTasks t WHERE t.ProjectID = p.ProjectID) AS TotalTasks,
        (SELECT COUNT(*) FROM tblTasks t WHERE t.ProjectID = p.ProjectID AND t.Status = 'Done') AS DoneTasks,
        CASE WHEN p.EndDate < GETDATE() AND p.Status NOT IN ('Completed','Cancelled')
             THEN 1 ELSE 0 END AS IsOverdue
    FROM   tblProjects p
    INNER JOIN tblDepartments d ON d.DeptID  = p.DeptID
    INNER JOIN tblUsers       u ON u.UserID  = p.CreatedBy
    WHERE  (@Status   IS NULL OR p.Status   = @Status)
      AND  (@DeptID   IS NULL OR p.DeptID   = @DeptID)
      AND  (@Priority IS NULL OR p.Priority = @Priority)
    ORDER BY p.UpdatedAt DESC;
END
GO

-- ============================================================
-- SP: Get Project By ID (full detail)
-- ============================================================
IF OBJECT_ID('SP_GetProjectByID', 'P') IS NOT NULL DROP PROCEDURE SP_GetProjectByID;
GO
CREATE PROCEDURE SP_GetProjectByID
    @ProjectID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        p.*,
        d.DeptName, d.DeptCode,
        u.FullName AS CreatedByName,
        (SELECT COUNT(*) FROM tblTasks t WHERE t.ProjectID = p.ProjectID) AS TotalTasks,
        (SELECT COUNT(*) FROM tblTasks t WHERE t.ProjectID = p.ProjectID AND t.Status = 'Done') AS DoneTasks,
        (SELECT COUNT(*) FROM tblTasks t WHERE t.ProjectID = p.ProjectID AND t.Status = 'InProgress') AS InProgressTasks,
        CASE WHEN p.EndDate < GETDATE() AND p.Status NOT IN ('Completed','Cancelled')
             THEN 1 ELSE 0 END AS IsOverdue
    FROM   tblProjects p
    INNER JOIN tblDepartments d ON d.DeptID = p.DeptID
    INNER JOIN tblUsers       u ON u.UserID = p.CreatedBy
    WHERE  p.ProjectID = @ProjectID;
END
GO

-- ============================================================
-- SP: Create Project
-- ============================================================
IF OBJECT_ID('SP_CreateProject', 'P') IS NOT NULL DROP PROCEDURE SP_CreateProject;
GO
CREATE PROCEDURE SP_CreateProject
    @ProjectName  NVARCHAR(200),
    @ProjectCode  NVARCHAR(50),
    @DeptID       INT,
    @Description  NVARCHAR(MAX),
    @StartDate    DATE,
    @EndDate      DATE,
    @Priority     NVARCHAR(20),
    @Status       NVARCHAR(20),
    @Budget       DECIMAL(18,2),
    @CreatedBy    INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO tblProjects
        (ProjectName, ProjectCode, DeptID, Description, StartDate, EndDate,
         Priority, Status, Budget, CompletionPercent, CreatedBy, CreatedAt, UpdatedAt)
    VALUES
        (@ProjectName, @ProjectCode, @DeptID, @Description, @StartDate, @EndDate,
         @Priority, @Status, @Budget, 0, @CreatedBy, GETDATE(), GETDATE());
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS NewProjectID;
END
GO

-- ============================================================
-- SP: Update Project
-- ============================================================
IF OBJECT_ID('SP_UpdateProject', 'P') IS NOT NULL DROP PROCEDURE SP_UpdateProject;
GO
CREATE PROCEDURE SP_UpdateProject
    @ProjectID        INT,
    @ProjectName      NVARCHAR(200),
    @ProjectCode      NVARCHAR(50),
    @DeptID           INT,
    @Description      NVARCHAR(MAX),
    @StartDate        DATE,
    @EndDate          DATE,
    @Priority         NVARCHAR(20),
    @Status           NVARCHAR(20),
    @Budget           DECIMAL(18,2),
    @CompletionPercent INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblProjects
    SET
        ProjectName       = @ProjectName,
        ProjectCode       = @ProjectCode,
        DeptID            = @DeptID,
        Description       = @Description,
        StartDate         = @StartDate,
        EndDate           = @EndDate,
        Priority          = @Priority,
        Status            = @Status,
        Budget            = @Budget,
        CompletionPercent = @CompletionPercent,
        UpdatedAt         = GETDATE()
    WHERE ProjectID = @ProjectID;
END
GO

-- ============================================================
-- SP: Get Project Status Counts (for dashboard charts)
-- ============================================================
IF OBJECT_ID('SP_GetProjectStatusCounts', 'P') IS NOT NULL DROP PROCEDURE SP_GetProjectStatusCounts;
GO
CREATE PROCEDURE SP_GetProjectStatusCounts
    @DeptID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Status, COUNT(*) AS Cnt
    FROM   tblProjects
    WHERE  (@DeptID IS NULL OR DeptID = @DeptID)
    GROUP BY Status;
END
GO

-- ============================================================
-- SP: Get Recent Projects
-- ============================================================
IF OBJECT_ID('SP_GetRecentProjects', 'P') IS NOT NULL DROP PROCEDURE SP_GetRecentProjects;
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
        p.ProjectCode,       -- required by Manager Dashboard repeater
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

-- ============================================================
-- SP: Get All Tasks (with filters)
-- ============================================================
IF OBJECT_ID('SP_GetAllTasks', 'P') IS NOT NULL DROP PROCEDURE SP_GetAllTasks;
GO
CREATE PROCEDURE SP_GetAllTasks
    @UserID   INT = NULL,
    @DeptID   INT = NULL,
    @Status   NVARCHAR(20) = NULL,
    @Priority NVARCHAR(20) = NULL,
    @OverdueOnly BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.TaskID, t.TaskTitle, t.Description, t.Priority, t.Status,
        t.StartDate, t.DueDate, t.CompletionPercent,
        t.EstimatedHours, t.ActualHours,
        t.AssignedTo, t.AssignedBy,
        ua.FullName AS AssigneeName,
        ub.FullName AS AssignedByName,
        p.ProjectName, p.ProjectCode,
        d.DeptName,
        (SELECT COUNT(*) FROM tblTaskComments c WHERE c.TaskID = t.TaskID) AS CommentCount,
        (SELECT COUNT(*) FROM tblTaskAttachments a WHERE a.TaskID = t.TaskID) AS AttachCount,
        CASE WHEN t.DueDate < GETDATE() AND t.Status <> 'Done' THEN 1 ELSE 0 END AS IsOverdue
    FROM   tblTasks t
    INNER JOIN tblProjects    p  ON p.ProjectID = t.ProjectID
    INNER JOIN tblDepartments d  ON d.DeptID    = p.DeptID
    LEFT  JOIN tblUsers       ua ON ua.UserID   = t.AssignedTo
    LEFT  JOIN tblUsers       ub ON ub.UserID   = t.AssignedBy
    WHERE
        (@UserID   IS NULL OR t.AssignedTo = @UserID)
        AND (@DeptID   IS NULL OR p.DeptID     = @DeptID)
        AND (@Status   IS NULL OR t.Status     = @Status)
        AND (@Priority IS NULL OR t.Priority   = @Priority)
        AND (@OverdueOnly = 0 OR (t.DueDate < GETDATE() AND t.Status <> 'Done'))
    ORDER BY
        CASE t.Priority WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END,
        t.DueDate ASC;
END
GO

-- ============================================================
-- SP: Get Tasks By Project (for project details page)
-- ============================================================
IF OBJECT_ID('SP_GetTasksByProject', 'P') IS NOT NULL DROP PROCEDURE SP_GetTasksByProject;
GO
CREATE PROCEDURE SP_GetTasksByProject
    @ProjectID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.TaskID, t.TaskTitle, t.Description, t.Priority, t.Status,
        t.StartDate, t.DueDate, t.CompletionPercent,
        t.EstimatedHours, t.ActualHours, t.CreatedAt, t.UpdatedAt,
        t.AssignedTo, t.AssignedBy,
        ua.FullName AS AssigneeName,
        ub.FullName AS AssignedByName,
        (SELECT COUNT(*) FROM tblTaskComments c WHERE c.TaskID = t.TaskID) AS CommentCount,
        (SELECT COUNT(*) FROM tblTaskAttachments a WHERE a.TaskID = t.TaskID) AS AttachCount,
        CASE WHEN t.DueDate < GETDATE() AND t.Status <> 'Done' THEN 1 ELSE 0 END AS IsOverdue
    FROM   tblTasks t
    LEFT  JOIN tblUsers ua ON ua.UserID = t.AssignedTo
    LEFT  JOIN tblUsers ub ON ub.UserID = t.AssignedBy
    WHERE  t.ProjectID = @ProjectID
    ORDER BY
        CASE t.Status WHEN 'ToDo' THEN 1 WHEN 'InProgress' THEN 2 WHEN 'UnderReview' THEN 3 WHEN 'Done' THEN 4 ELSE 5 END,
        CASE t.Priority WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END;
END
GO

-- ============================================================
-- SP: Get Task By ID (full detail)
-- ============================================================
IF OBJECT_ID('SP_GetTaskByID', 'P') IS NOT NULL DROP PROCEDURE SP_GetTaskByID;
GO
CREATE PROCEDURE SP_GetTaskByID
    @TaskID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.*,
        p.ProjectName, p.ProjectCode, p.DeptID,
        d.DeptName,
        ua.FullName AS AssigneeName, ua.Email AS AssigneeEmail,
        ub.FullName AS AssignedByName,
        CASE WHEN t.DueDate < GETDATE() AND t.Status <> 'Done' THEN 1 ELSE 0 END AS IsOverdue
    FROM   tblTasks t
    INNER JOIN tblProjects    p  ON p.ProjectID = t.ProjectID
    INNER JOIN tblDepartments d  ON d.DeptID    = p.DeptID
    LEFT  JOIN tblUsers       ua ON ua.UserID   = t.AssignedTo
    LEFT  JOIN tblUsers       ub ON ub.UserID   = t.AssignedBy
    WHERE  t.TaskID = @TaskID;
END
GO

-- ============================================================
-- SP: Create Task
-- ============================================================
IF OBJECT_ID('SP_CreateTask', 'P') IS NOT NULL DROP PROCEDURE SP_CreateTask;
GO
CREATE PROCEDURE SP_CreateTask
    @ProjectID     INT,
    @TaskTitle     NVARCHAR(200),
    @Description   NVARCHAR(MAX),
    @AssignedTo    INT,
    @AssignedBy    INT,
    @Priority      NVARCHAR(20),
    @Status        NVARCHAR(20),
    @StartDate     DATE,
    @DueDate       DATE,
    @EstimatedHours DECIMAL(8,2)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO tblTasks
        (ProjectID, TaskTitle, Description, AssignedTo, AssignedBy,
         Priority, Status, StartDate, DueDate, CompletionPercent,
         EstimatedHours, CreatedAt, UpdatedAt)
    VALUES
        (@ProjectID, @TaskTitle, @Description, @AssignedTo, @AssignedBy,
         @Priority, @Status, @StartDate, @DueDate, 0,
         @EstimatedHours, GETDATE(), GETDATE());
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS NewTaskID;
END
GO

-- ============================================================
-- SP: Update Task
-- ============================================================
IF OBJECT_ID('SP_UpdateTask', 'P') IS NOT NULL DROP PROCEDURE SP_UpdateTask;
GO
CREATE PROCEDURE SP_UpdateTask
    @TaskID           INT,
    @TaskTitle        NVARCHAR(200),
    @Description      NVARCHAR(MAX),
    @AssignedTo       INT,
    @Priority         NVARCHAR(20),
    @Status           NVARCHAR(20),
    @StartDate        DATE,
    @DueDate          DATE,
    @CompletionPercent INT,
    @EstimatedHours   DECIMAL(8,2),
    @ActualHours      DECIMAL(8,2)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblTasks
    SET
        TaskTitle         = @TaskTitle,
        Description       = @Description,
        AssignedTo        = @AssignedTo,
        Priority          = @Priority,
        Status            = @Status,
        StartDate         = @StartDate,
        DueDate           = @DueDate,
        CompletionPercent = @CompletionPercent,
        EstimatedHours    = @EstimatedHours,
        ActualHours       = @ActualHours,
        UpdatedAt         = GETDATE()
    WHERE TaskID = @TaskID;
END
GO

-- ============================================================
-- SP: Update Task Status (Kanban drag-drop)
-- ============================================================
IF OBJECT_ID('SP_UpdateTaskStatus', 'P') IS NOT NULL DROP PROCEDURE SP_UpdateTaskStatus;
GO
CREATE PROCEDURE SP_UpdateTaskStatus
    @TaskID            INT,
    @NewStatus         NVARCHAR(20),
    @CompletionPercent INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblTasks
    SET Status = @NewStatus, CompletionPercent = @CompletionPercent, UpdatedAt = GETDATE()
    WHERE TaskID = @TaskID;
END
GO

-- ============================================================
-- SP: Get Admin Dashboard Stats (single-call summary)
-- ============================================================
IF OBJECT_ID('SP_GetAdminDashboardStats', 'P') IS NOT NULL DROP PROCEDURE SP_GetAdminDashboardStats;
GO
CREATE PROCEDURE SP_GetAdminDashboardStats
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM tblProjects) AS TotalProjects,
        (SELECT COUNT(*) FROM tblProjects WHERE Status = 'Active') AS ActiveProjects,
        (SELECT COUNT(*) FROM tblProjects WHERE Status = 'Completed') AS CompletedProjects,
        (SELECT COUNT(*) FROM tblProjects WHERE Status = 'OnHold') AS OnHoldProjects,
        (SELECT COUNT(*) FROM tblProjects WHERE EndDate < GETDATE() AND Status NOT IN ('Completed','Cancelled')) AS OverdueProjects,
        (SELECT COUNT(*) FROM tblTasks) AS TotalTasks,
        (SELECT COUNT(*) FROM tblTasks WHERE DueDate < GETDATE() AND Status <> 'Done') AS OverdueTasks,
        (SELECT COUNT(*) FROM tblDepartments WHERE IsActive = 1) AS TotalDepts,
        (SELECT COUNT(*) FROM tblUsers WHERE IsActive = 1) AS TotalUsers;
END
GO

-- ============================================================
-- SP: Get Manager Dashboard Stats
-- ============================================================
IF OBJECT_ID('SP_GetManagerDashboardStats', 'P') IS NOT NULL DROP PROCEDURE SP_GetManagerDashboardStats;
GO
CREATE PROCEDURE SP_GetManagerDashboardStats
    @DeptID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM tblProjects WHERE DeptID = @DeptID) AS TotalProjects,
        (SELECT COUNT(*) FROM tblProjects WHERE DeptID = @DeptID AND Status = 'Active') AS ActiveProjects,
        (SELECT COUNT(t.TaskID) FROM tblTasks t
         INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
         WHERE p.DeptID = @DeptID AND t.Status <> 'Done') AS OpenTasks,
        (SELECT COUNT(t.TaskID) FROM tblTasks t
         INNER JOIN tblProjects p ON p.ProjectID = t.ProjectID
         WHERE p.DeptID = @DeptID AND t.DueDate < GETDATE() AND t.Status <> 'Done') AS OverdueTasks;
END
GO

-- ============================================================
-- SP: Get Department Summary (for Unit Head dashboard table)
-- ============================================================
IF OBJECT_ID('SP_GetDepartmentSummary', 'P') IS NOT NULL DROP PROCEDURE SP_GetDepartmentSummary;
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
        -- Required by Reports page Department Summary tab:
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

-- ============================================================
-- SP: Get Overdue Items (combined projects + tasks)
-- ============================================================
IF OBJECT_ID('SP_GetOverdueItems', 'P') IS NOT NULL DROP PROCEDURE SP_GetOverdueItems;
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

-- ============================================================
-- SP: Get Activity Log (paginated)
-- ============================================================
IF OBJECT_ID('SP_GetActivityLog', 'P') IS NOT NULL DROP PROCEDURE SP_GetActivityLog;
GO
CREATE PROCEDURE SP_GetActivityLog
    @UserID     INT           = NULL,
    @EntityType NVARCHAR(50)  = NULL,
    @FromDate   DATETIME      = NULL,
    @ToDate     DATETIME      = NULL,
    @TopN       INT           = 0      -- 0 = no limit
AS
BEGIN
    SET NOCOUNT ON;
    IF @TopN > 0
    BEGIN
        SELECT TOP (@TopN)
            l.LogID, l.ActionType, l.EntityType, l.EntityID,
            l.Description, l.IPAddress, l.LoggedAt,
            u.FullName, u.Username, d.DeptName
        FROM   tblActivityLog l
        LEFT  JOIN tblUsers       u ON u.UserID = l.UserID
        LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
        WHERE
            (@UserID     IS NULL OR l.UserID     = @UserID)
            AND (@EntityType IS NULL OR l.EntityType = @EntityType)
            AND (@FromDate   IS NULL OR l.LoggedAt  >= @FromDate)
            AND (@ToDate     IS NULL OR l.LoggedAt  <= @ToDate)
        ORDER BY l.LoggedAt DESC;
    END
    ELSE
    BEGIN
        SELECT
            l.LogID, l.ActionType, l.EntityType, l.EntityID,
            l.Description, l.IPAddress, l.LoggedAt,
            u.FullName, u.Username, d.DeptName
        FROM   tblActivityLog l
        LEFT  JOIN tblUsers       u ON u.UserID = l.UserID
        LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
        WHERE
            (@UserID     IS NULL OR l.UserID     = @UserID)
            AND (@EntityType IS NULL OR l.EntityType = @EntityType)
            AND (@FromDate   IS NULL OR l.LoggedAt  >= @FromDate)
            AND (@ToDate     IS NULL OR l.LoggedAt  <= @ToDate)
        ORDER BY l.LoggedAt DESC;
    END
END
GO

-- ============================================================
-- SP: Get All Departments (full detail with stats)
-- ============================================================
IF OBJECT_ID('SP_GetAllDepartments', 'P') IS NOT NULL DROP PROCEDURE SP_GetAllDepartments;
GO
CREATE PROCEDURE SP_GetAllDepartments
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.DeptID, d.DeptName, d.DeptCode, d.Description, d.IsActive, d.CreatedAt,
        d.ManagerID,
        u.FullName AS ManagerName,
        u.Email    AS ManagerEmail,
        (SELECT COUNT(*) FROM tblProjects p WHERE p.DeptID = d.DeptID) AS TotalProjects,
        (SELECT COUNT(*) FROM tblUsers    m WHERE m.DeptID = d.DeptID AND m.IsActive = 1) AS TotalMembers
    FROM   tblDepartments d
    LEFT  JOIN tblUsers u ON u.UserID = d.ManagerID
    ORDER BY d.DeptName;
END
GO

-- ============================================================
-- SP: Get Active Departments (for dropdowns)
-- ============================================================
IF OBJECT_ID('SP_GetActiveDepartments', 'P') IS NOT NULL DROP PROCEDURE SP_GetActiveDepartments;
GO
CREATE PROCEDURE SP_GetActiveDepartments
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DeptID, d.DeptName, d.DeptCode, d.ManagerID, u.FullName AS ManagerName
    FROM   tblDepartments d
    LEFT  JOIN tblUsers u ON u.UserID = d.ManagerID
    WHERE  d.IsActive = 1
    ORDER BY d.DeptName;
END
GO

-- ============================================================
-- SP: Get Users for Dropdown (employees in dept or all)
-- ============================================================
IF OBJECT_ID('SP_GetUsersForDropdown', 'P') IS NOT NULL DROP PROCEDURE SP_GetUsersForDropdown;
GO
CREATE PROCEDURE SP_GetUsersForDropdown
    @DeptID INT = NULL,
    @RoleID INT = NULL   -- NULL = all roles, 3 = employee only
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserID, u.FullName, u.Email, u.Username, r.RoleName, d.DeptName
    FROM   tblUsers u
    INNER JOIN tblRoles       r ON r.RoleID = u.RoleID
    LEFT  JOIN tblDepartments d ON d.DeptID = u.DeptID
    WHERE  u.IsActive = 1
      AND  (@DeptID IS NULL OR u.DeptID = @DeptID)
      AND  (@RoleID IS NULL OR u.RoleID = @RoleID)
    ORDER BY u.FullName;
END
GO

-- ============================================================
-- SP: Get Notifications for User
-- ============================================================
IF OBJECT_ID('SP_GetNotifications', 'P') IS NOT NULL DROP PROCEDURE SP_GetNotifications;
GO
CREATE PROCEDURE SP_GetNotifications
    @ReceiverID INT,
    @TopN       INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN)
        n.NotifID, n.Message, n.IsRead, n.NotifType,
        n.EntityType, n.EntityID, n.CreatedAt,
        s.FullName AS SenderName
    FROM   tblNotifications n
    LEFT  JOIN tblUsers s ON s.UserID = n.SenderID
    WHERE  n.ReceiverID = @ReceiverID
    ORDER BY n.CreatedAt DESC;
END
GO

-- ============================================================
-- SP: Get Unread Notification Count
-- ============================================================
IF OBJECT_ID('SP_GetUnreadNotifCount', 'P') IS NOT NULL DROP PROCEDURE SP_GetUnreadNotifCount;
GO
CREATE PROCEDURE SP_GetUnreadNotifCount
    @ReceiverID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS UnreadCount
    FROM   tblNotifications
    WHERE  ReceiverID = @ReceiverID AND IsRead = 0;
END
GO

-- ============================================================
-- SP: Get Project Progress Report
-- ============================================================
IF OBJECT_ID('SP_GetProjectProgressReport', 'P') IS NOT NULL DROP PROCEDURE SP_GetProjectProgressReport;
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
        SUM(ISNULL(t.EstimatedHours, 0))                             AS TotalEstHours,
        SUM(ISNULL(t.ActualHours,    0))                             AS TotalActualHours,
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

-- ============================================================
-- SP: Get Employee Performance Report
-- ============================================================
IF OBJECT_ID('SP_GetEmployeePerformanceReport', 'P') IS NOT NULL DROP PROCEDURE SP_GetEmployeePerformanceReport;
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
        SUM(ISNULL(t.EstimatedHours, 0))                             AS TotalEstHours,
        SUM(ISNULL(t.ActualHours,    0))                             AS TotalActualHours,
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

-- ============================================================
-- SP: Get Team Workload
-- ============================================================
IF OBJECT_ID('SP_GetTeamWorkload', 'P') IS NOT NULL DROP PROCEDURE SP_GetTeamWorkload;
GO
CREATE PROCEDURE SP_GetTeamWorkload
    @DeptID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.FullName,
        SUM(CASE WHEN t.Status = 'ToDo'        THEN 1 ELSE 0 END) AS ToDo,
        SUM(CASE WHEN t.Status = 'InProgress'  THEN 1 ELSE 0 END) AS InProgress,
        SUM(CASE WHEN t.Status = 'UnderReview' THEN 1 ELSE 0 END) AS UnderReview,
        COUNT(t.TaskID) AS Total
    FROM   tblUsers u
    LEFT  JOIN tblTasks    t ON t.AssignedTo = u.UserID AND t.Status <> 'Done'
    LEFT  JOIN tblProjects p ON p.ProjectID  = t.ProjectID
    WHERE  u.DeptID = @DeptID AND u.RoleID = 3 AND u.IsActive = 1
    GROUP BY u.UserID, u.FullName
    ORDER BY Total DESC;
END
GO

-- ============================================================
-- SP: Get Tasks for Gantt Chart
-- ============================================================
IF OBJECT_ID('SP_GetTasksForGantt', 'P') IS NOT NULL DROP PROCEDURE SP_GetTasksForGantt;
GO
CREATE PROCEDURE SP_GetTasksForGantt
    @ProjectID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.TaskID, t.TaskTitle, t.StartDate, t.DueDate,
        t.Status, t.CompletionPercent,
        u.FullName AS AssigneeName,
        td.DependsOnTaskID
    FROM   tblTasks t
    LEFT  JOIN tblUsers              u  ON u.UserID    = t.AssignedTo
    LEFT  JOIN tblTaskDependencies   td ON td.TaskID   = t.TaskID
    WHERE  t.ProjectID = @ProjectID
    ORDER BY t.StartDate, t.TaskID;
END
GO

PRINT '================================================='
PRINT 'All Stored Procedures created successfully!'
PRINT 'Total: 22 stored procedures'
PRINT 'Run the DAL update files to wire them up.'
PRINT '================================================='
GO
