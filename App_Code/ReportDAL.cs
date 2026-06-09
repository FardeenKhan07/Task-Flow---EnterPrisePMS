using System;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Data Access Layer for all report/analytics queries — via stored procedures.
/// </summary>
public class ReportDAL
{
    // ── Project Progress Report ───────────────────────────────────────────────
    public static DataTable GetProjectProgressReport(int? deptID = null, string status = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetProjectProgressReport", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID  ?? DBNull.Value),
            DBHelper.Param("@Status", (object)status  ?? DBNull.Value)
        });
    }

    // ── Employee Performance Report ───────────────────────────────────────────
    public static DataTable GetEmployeePerformanceReport(int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetEmployeePerformanceReport", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    // ── Department-wise Summary ───────────────────────────────────────────────
    public static DataTable GetDepartmentSummaryReport()
    {
        // Delegates to the same SP used by DepartmentDAL
        return DBHelper.ExecuteStoredProc("SP_GetDepartmentSummary");
    }

    // ── Overdue Report ────────────────────────────────────────────────────────
    public static DataTable GetOverdueReport(int? deptID = null)
    {
        return DBHelper.ExecuteStoredProc("SP_GetOverdueItems", new[]
        {
            DBHelper.Param("@DeptID", (object)deptID ?? DBNull.Value)
        });
    }

    // ── Activity Log Report ───────────────────────────────────────────────────
    public static DataTable GetActivityLogReport(int? userID = null, string entityType = null,
                                                  DateTime? fromDate = null, DateTime? toDate = null,
                                                  int top = 0)
    {
        return DBHelper.ExecuteStoredProc("SP_GetActivityLog", new[]
        {
            DBHelper.Param("@UserID",     (object)userID     ?? DBNull.Value),
            DBHelper.Param("@EntityType", (object)entityType ?? DBNull.Value),
            DBHelper.Param("@FromDate",   fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
            DBHelper.Param("@ToDate",     toDate.HasValue   ? (object)toDate.Value.Date.AddDays(1) : DBNull.Value),
            new SqlParameter("@TopN", top)
        });
    }

    // ── Notifications Report ──────────────────────────────────────────────────
    public static DataTable GetNotifications(int userID, int top = 20)
    {
        return DBHelper.ExecuteStoredProc("SP_GetNotifications", new[]
        {
            new SqlParameter("@ReceiverID", userID),
            new SqlParameter("@TopN",       top)
        });
    }
}
