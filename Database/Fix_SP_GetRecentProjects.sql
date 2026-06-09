-- ============================================================
-- FIX: SP_GetRecentProjects — Add ProjectCode to SELECT list
-- Run this in SSMS against EnterpriseProjectMS database
-- This fixes the Manager Dashboard DataBinding crash:
--   "DataRowView does not contain property 'ProjectCode'"
-- ============================================================

USE EnterpriseProjectMS;
GO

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
        p.ProjectCode,        -- ← was missing in old version, causing crash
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

PRINT 'SP_GetRecentProjects updated successfully — ProjectCode column added.'
GO
