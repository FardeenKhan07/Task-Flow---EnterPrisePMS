-- ============================================================
-- Enterprise Project Management System
-- Database Creation Script
-- SQL Server 2012+ Compatible
-- Run this in SSMS against your SQL Server instance
-- ============================================================

USE master;
GO

-- Drop and recreate database
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'EnterpriseProjectMS')
BEGIN
    ALTER DATABASE EnterpriseProjectMS SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE EnterpriseProjectMS;
END
GO

CREATE DATABASE EnterpriseProjectMS
COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

USE EnterpriseProjectMS;
GO

-- ============================================================
-- TABLE: tblRoles
-- ============================================================
CREATE TABLE tblRoles (
    RoleID   INT           PRIMARY KEY IDENTITY(1,1),
    RoleName NVARCHAR(50)  NOT NULL
);
GO

-- ============================================================
-- TABLE: tblDepartments (no FK to tblUsers yet)
-- ============================================================
CREATE TABLE tblDepartments (
    DeptID      INT            PRIMARY KEY IDENTITY(1,1),
    DeptName    NVARCHAR(100)  NOT NULL,
    DeptCode    NVARCHAR(20)   NOT NULL UNIQUE,
    Description NVARCHAR(500)  NULL,
    IsActive    BIT            NOT NULL DEFAULT 1,
    CreatedAt   DATETIME       NOT NULL DEFAULT GETDATE(),
    ManagerID   INT            NULL   -- FK added after Users table
);
GO

-- ============================================================
-- TABLE: tblUsers
-- ============================================================
CREATE TABLE tblUsers (
    UserID         INT            PRIMARY KEY IDENTITY(1,1),
    FullName       NVARCHAR(100)  NOT NULL,
    Email          NVARCHAR(150)  NOT NULL UNIQUE,
    Username       NVARCHAR(50)   NOT NULL UNIQUE,
    PasswordHash   NVARCHAR(256)  NOT NULL,
    RoleID         INT            NOT NULL REFERENCES tblRoles(RoleID),
    DeptID         INT            NULL     REFERENCES tblDepartments(DeptID),
    Phone          NVARCHAR(20)   NULL,
    ProfilePicture NVARCHAR(500)  NULL,
    IsActive       BIT            NOT NULL DEFAULT 1,
    IsFirstLogin   BIT            NOT NULL DEFAULT 1,
    CreatedAt      DATETIME       NOT NULL DEFAULT GETDATE(),
    LastLoginAt    DATETIME       NULL
);
GO

-- Now add FK for ManagerID
ALTER TABLE tblDepartments
    ADD CONSTRAINT FK_Dept_Manager FOREIGN KEY (ManagerID) REFERENCES tblUsers(UserID);
GO

-- ============================================================
-- TABLE: tblProjects
-- ============================================================
CREATE TABLE tblProjects (
    ProjectID          INT             PRIMARY KEY IDENTITY(1,1),
    ProjectName        NVARCHAR(200)   NOT NULL,
    ProjectCode        NVARCHAR(50)    NOT NULL UNIQUE,
    DeptID             INT             NOT NULL REFERENCES tblDepartments(DeptID),
    Description        NVARCHAR(MAX)   NULL,
    StartDate          DATE            NOT NULL,
    EndDate            DATE            NOT NULL,
    Priority           NVARCHAR(20)    NOT NULL DEFAULT 'Medium',
    -- Priority: Low | Medium | High | Critical
    Status             NVARCHAR(20)    NOT NULL DEFAULT 'Planning',
    -- Status: Planning | Active | OnHold | Completed | Cancelled
    Budget             DECIMAL(18,2)   NULL,
    CompletionPercent  INT             NOT NULL DEFAULT 0,
    CreatedBy          INT             NOT NULL REFERENCES tblUsers(UserID),
    CreatedAt          DATETIME        NOT NULL DEFAULT GETDATE(),
    UpdatedAt          DATETIME        NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- TABLE: tblTasks
-- ============================================================
CREATE TABLE tblTasks (
    TaskID            INT            PRIMARY KEY IDENTITY(1,1),
    ProjectID         INT            NOT NULL REFERENCES tblProjects(ProjectID),
    TaskTitle         NVARCHAR(200)  NOT NULL,
    Description       NVARCHAR(MAX)  NULL,
    AssignedTo        INT            NULL REFERENCES tblUsers(UserID),
    AssignedBy        INT            NOT NULL REFERENCES tblUsers(UserID),
    Priority          NVARCHAR(20)   NOT NULL DEFAULT 'Medium',
    Status            NVARCHAR(20)   NOT NULL DEFAULT 'ToDo',
    -- Status: ToDo | InProgress | UnderReview | Done
    StartDate         DATE           NULL,
    DueDate           DATE           NULL,
    CompletionPercent INT            NOT NULL DEFAULT 0,
    EstimatedHours    DECIMAL(8,2)   NULL,
    ActualHours       DECIMAL(8,2)   NULL,
    CreatedAt         DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt         DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- TABLE: tblTaskComments
-- ============================================================
CREATE TABLE tblTaskComments (
    CommentID   INT            PRIMARY KEY IDENTITY(1,1),
    TaskID      INT            NOT NULL REFERENCES tblTasks(TaskID) ON DELETE CASCADE,
    UserID      INT            NOT NULL REFERENCES tblUsers(UserID),
    CommentText NVARCHAR(MAX)  NOT NULL,
    CreatedAt   DATETIME       NOT NULL DEFAULT GETDATE(),
    IsEdited    BIT            NOT NULL DEFAULT 0
);
GO

-- ============================================================
-- TABLE: tblTaskAttachments
-- ============================================================
CREATE TABLE tblTaskAttachments (
    AttachmentID INT            PRIMARY KEY IDENTITY(1,1),
    TaskID       INT            NOT NULL REFERENCES tblTasks(TaskID) ON DELETE CASCADE,
    UploadedBy   INT            NOT NULL REFERENCES tblUsers(UserID),
    FileName     NVARCHAR(300)  NOT NULL,
    FilePath     NVARCHAR(500)  NOT NULL,
    FileSize     BIGINT         NULL,
    FileType     NVARCHAR(100)  NULL,
    UploadedAt   DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- TABLE: tblProjectAttachments
-- ============================================================
CREATE TABLE tblProjectAttachments (
    AttachmentID INT            PRIMARY KEY IDENTITY(1,1),
    ProjectID    INT            NOT NULL REFERENCES tblProjects(ProjectID) ON DELETE CASCADE,
    UploadedBy   INT            NOT NULL REFERENCES tblUsers(UserID),
    FileName     NVARCHAR(300)  NOT NULL,
    FilePath     NVARCHAR(500)  NOT NULL,
    FileSize     BIGINT         NULL,
    FileType     NVARCHAR(100)  NULL,
    UploadedAt   DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- TABLE: tblTaskDependencies
-- ============================================================
CREATE TABLE tblTaskDependencies (
    DependencyID    INT PRIMARY KEY IDENTITY(1,1),
    TaskID          INT NOT NULL REFERENCES tblTasks(TaskID),
    DependsOnTaskID INT NOT NULL REFERENCES tblTasks(TaskID)
);
GO

-- ============================================================
-- TABLE: tblNotifications
-- ============================================================
CREATE TABLE tblNotifications (
    NotifID    INT            PRIMARY KEY IDENTITY(1,1),
    ReceiverID INT            NOT NULL REFERENCES tblUsers(UserID),
    SenderID   INT            NULL REFERENCES tblUsers(UserID),
    Message    NVARCHAR(500)  NOT NULL,
    IsRead     BIT            NOT NULL DEFAULT 0,
    NotifType  NVARCHAR(50)   NULL,
    -- Types: TaskAssigned | StatusChange | Comment | DueSoon | Overdue | ProjectUpdate
    EntityType NVARCHAR(50)   NULL,
    EntityID   INT            NULL,
    CreatedAt  DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- TABLE: tblActivityLog
-- ============================================================
CREATE TABLE tblActivityLog (
    LogID      INT            PRIMARY KEY IDENTITY(1,1),
    UserID     INT            NULL REFERENCES tblUsers(UserID),
    ActionType NVARCHAR(50)   NOT NULL,
    EntityType NVARCHAR(50)   NULL,
    EntityID   INT            NULL,
    Description NVARCHAR(MAX) NULL,
    IPAddress  NVARCHAR(50)   NULL,
    LoggedAt   DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- TABLE: tblEmailSettings
-- ============================================================
CREATE TABLE tblEmailSettings (
    SettingID    INT            PRIMARY KEY IDENTITY(1,1),
    SMTPServer   NVARCHAR(200)  NOT NULL,
    SMTPPort     INT            NOT NULL DEFAULT 587,
    SenderEmail  NVARCHAR(150)  NOT NULL,
    SenderName   NVARCHAR(100)  NULL,
    SMTPUsername NVARCHAR(150)  NULL,
    SMTPPassword NVARCHAR(300)  NULL,
    EnableSSL    BIT            NOT NULL DEFAULT 1,
    IsActive     BIT            NOT NULL DEFAULT 0
);
GO

-- ============================================================
-- INDEXES for performance
-- ============================================================
CREATE INDEX IX_Tasks_ProjectID   ON tblTasks(ProjectID);
CREATE INDEX IX_Tasks_AssignedTo  ON tblTasks(AssignedTo);
CREATE INDEX IX_Tasks_Status      ON tblTasks(Status);
CREATE INDEX IX_Projects_DeptID   ON tblProjects(DeptID);
CREATE INDEX IX_Projects_Status   ON tblProjects(Status);
CREATE INDEX IX_Notif_ReceiverID  ON tblNotifications(ReceiverID, IsRead);
CREATE INDEX IX_Log_UserID        ON tblActivityLog(UserID);
CREATE INDEX IX_Log_EntityType    ON tblActivityLog(EntityType, EntityID);
GO

-- ============================================================
-- SEED DATA
-- ============================================================

-- Default password = 'Admin@123'
-- Hash computed as SHA256 of ASCII bytes (matches C# SHA256CryptoServiceProvider + Encoding.Default)
DECLARE @DefaultPwd NVARCHAR(256) = CONVERT(NVARCHAR(256), HASHBYTES('SHA2_256', CONVERT(VARBINARY(MAX), 'Admin@123')), 2);

-- Roles
INSERT INTO tblRoles (RoleName) VALUES ('Unit Head'), ('Manager'), ('Employee');

-- Departments (no manager yet)
INSERT INTO tblDepartments (DeptName, DeptCode, Description) VALUES
    ('Civil Engineering',       'CIVIL', 'Civil construction, infrastructure, and structural projects'),
    ('Mechanical Engineering',  'MECH',  'Mechanical systems, equipment, and HVAC management'),
    ('Electrical Engineering',  'ELEC',  'Electrical systems, power distribution, and substation projects'),
    ('Safety & Environment',    'SAFE',  'Health, safety, environment, and compliance management'),
    ('Information Technology',  'IT',    'Software development, IT infrastructure, and digital transformation');

-- Unit Head (DeptID = NULL, RoleID = 1)
INSERT INTO tblUsers (FullName, Email, Username, PasswordHash, RoleID, DeptID, IsActive, IsFirstLogin)
VALUES ('James Anderson', 'unithead@company.com', 'unithead', @DefaultPwd, 1, NULL, 1, 0);

-- Managers (RoleID = 2, one per dept)
INSERT INTO tblUsers (FullName, Email, Username, PasswordHash, RoleID, DeptID, IsActive, IsFirstLogin) VALUES
    ('Robert Civil',   'civil.mgr@company.com', 'mgr_civil', @DefaultPwd, 2, 1, 1, 0),
    ('Mark Mech',      'mech.mgr@company.com',  'mgr_mech',  @DefaultPwd, 2, 2, 1, 0),
    ('Steve Elec',     'elec.mgr@company.com',  'mgr_elec',  @DefaultPwd, 2, 3, 1, 0),
    ('Sarah Safety',   'safe.mgr@company.com',  'mgr_safe',  @DefaultPwd, 2, 4, 1, 0),
    ('David IT',       'it.mgr@company.com',    'mgr_it',    @DefaultPwd, 2, 5, 1, 0);

-- Link managers to departments
UPDATE tblDepartments SET ManagerID = 2 WHERE DeptID = 1;  -- Civil
UPDATE tblDepartments SET ManagerID = 3 WHERE DeptID = 2;  -- Mech
UPDATE tblDepartments SET ManagerID = 4 WHERE DeptID = 3;  -- Elec
UPDATE tblDepartments SET ManagerID = 5 WHERE DeptID = 4;  -- Safety
UPDATE tblDepartments SET ManagerID = 6 WHERE DeptID = 5;  -- IT

-- Employees (RoleID = 3, 2 per dept) — UserIDs 7..16
INSERT INTO tblUsers (FullName, Email, Username, PasswordHash, RoleID, DeptID, IsActive, IsFirstLogin) VALUES
    ('Alice Brown',    'alice@company.com',   'alice_civil',   @DefaultPwd, 3, 1, 1, 0),
    ('Bob Wilson',     'bob@company.com',     'bob_civil',     @DefaultPwd, 3, 1, 1, 0),
    ('Charlie Davis',  'charlie@company.com', 'charlie_mech',  @DefaultPwd, 3, 2, 1, 0),
    ('Diana Evans',    'diana@company.com',   'diana_mech',    @DefaultPwd, 3, 2, 1, 0),
    ('Edward Foster',  'edward@company.com',  'edward_elec',   @DefaultPwd, 3, 3, 1, 0),
    ('Fiona Green',    'fiona@company.com',   'fiona_elec',    @DefaultPwd, 3, 3, 1, 0),
    ('George Harris',  'george@company.com',  'george_safe',   @DefaultPwd, 3, 4, 1, 0),
    ('Hannah Jones',   'hannah@company.com',  'hannah_safe',   @DefaultPwd, 3, 4, 1, 0),
    ('Ivan King',      'ivan@company.com',    'ivan_it',       @DefaultPwd, 3, 5, 1, 0),
    ('Julia Lee',      'julia@company.com',   'julia_it',      @DefaultPwd, 3, 5, 1, 0);

-- Sample Projects
INSERT INTO tblProjects (ProjectName, ProjectCode, DeptID, Description, StartDate, EndDate, Priority, Status, Budget, CompletionPercent, CreatedBy) VALUES
    ('Highway Bridge Construction',      'CIVIL-001', 1, 'Construction of 4-lane highway bridge over river valley', '2026-01-01', '2026-12-31', 'High',     'Active',    5000000, 35,  2),
    ('Industrial Complex Foundation',    'CIVIL-002', 1, 'Foundation laying for new industrial complex Phase 1',   '2026-02-01', '2026-08-31', 'Medium',   'Active',    1200000, 60,  2),
    ('HVAC System Installation',         'MECH-001',  2, 'Installation of HVAC systems in admin block floors 1-6', '2026-01-15', '2026-06-15', 'High',     'Active',     800000, 45,  3),
    ('Pump Station Annual Maintenance',  'MECH-002',  2, 'Annual maintenance of all water pump stations',          '2026-03-01', '2026-05-31', 'Low',      'Planning',   150000, 0,   3),
    ('132kV Substation Upgrade',         'ELEC-001',  3, 'Upgrading 132kV substation with new equipment',         '2026-01-01', '2026-09-30', 'Critical', 'Active',    3500000, 25,  4),
    ('Rooftop Solar Panel Phase 1',      'ELEC-002',  3, 'Rooftop solar panel installation Phase 1',              '2026-04-01', '2026-07-31', 'Medium',   'Planning',   600000, 0,   4),
    ('Annual Safety Compliance Audit',   'SAFE-001',  4, 'Comprehensive annual safety audit across all depts',    '2026-01-01', '2026-03-31', 'High',     'Completed',  200000, 100, 5),
    ('Fire Safety System Upgrade',       'SAFE-002',  4, 'Upgrading fire detection and suppression systems',      '2026-04-01', '2026-08-31', 'Critical', 'Active',     450000, 10,  5),
    ('Enterprise ERP Implementation',    'IT-001',    5, 'Enterprise-wide ERP system rollout across all depts',   '2026-01-01', '2026-12-31', 'Critical', 'Active',    2000000, 40,  6),
    ('Network Infrastructure Upgrade',   'IT-002',    5, 'Upgrading core network switches, firewalls, and wiring','2026-02-01', '2026-05-31', 'High',     'Active',     500000, 75,  6);

-- Sample Tasks
INSERT INTO tblTasks (ProjectID, TaskTitle, Description, AssignedTo, AssignedBy, Priority, Status, StartDate, DueDate, CompletionPercent, EstimatedHours, ActualHours) VALUES
    (1,  'Site Survey & Soil Testing',         'Conduct site survey and soil bearing capacity tests',   7,  2, 'High',     'Done',       '2026-01-05', '2026-01-31', 100, 80,  82),
    (1,  'Structural Design - Bridge Pillars', 'Design structural support pillars for bridge',          8,  2, 'High',     'InProgress', '2026-02-01', '2026-03-31', 65,  120, 78),
    (1,  'Material Procurement',               'Procure steel, cement and construction materials',      7,  2, 'Medium',   'InProgress', '2026-02-15', '2026-04-30', 50,  40,  20),
    (2,  'Geotechnical Investigation',         'Investigate soil composition at build site',            8,  2, 'High',     'Done',       '2026-02-01', '2026-02-20', 100, 40,  38),
    (3,  'HVAC Duct Layout Design',            'Design complete HVAC duct layout for floors 1-6',      9,  3, 'High',     'Done',       '2026-01-20', '2026-02-15', 100, 60,  58),
    (3,  'Equipment Installation - Floor 1',   'Install AHU, ducting and vents on ground floor',       10, 3, 'High',     'InProgress', '2026-02-20', '2026-04-15', 70,  100, 70),
    (3,  'Commissioning & Testing',            'Commission and test all installed HVAC units',          9,  3, 'Medium',   'ToDo',       '2026-04-20', '2026-06-10', 0,   60,  0),
    (5,  'Equipment Condition Inspection',     'Inspect existing substation equipment for replacement', 11, 4, 'High',     'Done',       '2026-01-05', '2026-01-25', 100, 40,  42),
    (5,  'Procurement of Transformers',        'Order new 132kV power transformers from vendor',        12, 4, 'Critical', 'InProgress', '2026-02-01', '2026-05-30', 30,  80,  24),
    (8,  'Fire Hazard Risk Assessment',        'Assess fire hazard risk across all plant areas',        13, 5, 'Critical', 'InProgress', '2026-04-05', '2026-05-15', 40,  50,  20),
    (9,  'Requirements Gathering',             'Gather ERP requirements from all departments',          15, 6, 'High',     'Done',       '2026-01-05', '2026-01-31', 100, 120, 130),
    (9,  'Database Schema Design',             'Design complete ERP database schema',                   16, 6, 'High',     'InProgress', '2026-02-01', '2026-03-31', 80,  160, 128),
    (9,  'Module Development - Finance',       'Develop Finance module for ERP system',                 15, 6, 'High',     'ToDo',       '2026-04-01', '2026-07-31', 0,   200, 0),
    (10, 'Network Infrastructure Audit',       'Audit existing network switches, routers, and cabling', 15, 6, 'Medium',   'Done',       '2026-02-05', '2026-02-20', 100, 40,  38),
    (10, 'Core Switch Replacement',            'Replace core Cisco switches in server room',            16, 6, 'High',     'InProgress', '2026-03-01', '2026-04-30', 60,  60,  36);

-- Sample Comments
INSERT INTO tblTaskComments (TaskID, UserID, CommentText) VALUES
    (1, 2, 'Soil tests completed. Bearing capacity is suitable for the bridge design. Reports attached.'),
    (1, 7, 'All survey data has been uploaded. Proceeding with report compilation.'),
    (2, 8, 'Pillar design 70% complete. Pending final structural load calculations.'),
    (2, 2, 'Please ensure pillar spacing follows the approved highway design standards.'),
    (11, 6, 'Requirements document approved by all department heads. Moving to design phase.'),
    (12, 16, 'Database design review scheduled for this Friday with the team.');

-- Email Settings (inactive placeholder - configure in Admin > Email Settings)
INSERT INTO tblEmailSettings (SMTPServer, SMTPPort, SenderEmail, SenderName, EnableSSL, IsActive)
VALUES ('smtp.gmail.com', 587, 'noreply@company.com', 'Enterprise PM System', 1, 0);

-- Activity log for seeding
INSERT INTO tblActivityLog (UserID, ActionType, EntityType, EntityID, Description, IPAddress)
VALUES (1, 'Create', 'System', NULL, 'Database seeded with initial data', '127.0.0.1');

GO

PRINT '=================================================';
PRINT 'EnterpriseProjectMS Database created successfully!';
PRINT '';
PRINT 'Default Login Credentials (Password: Admin@123)';
PRINT '-------------------------------------------------';
PRINT 'Unit Head : username = unithead';
PRINT 'Civil Mgr : username = mgr_civil';
PRINT 'Mech Mgr  : username = mgr_mech';
PRINT 'Elec Mgr  : username = mgr_elec';
PRINT 'Safety Mgr: username = mgr_safe';
PRINT 'IT Manager: username = mgr_it';
PRINT 'Employee  : username = alice_civil (and many more)';
PRINT '=================================================';
GO
