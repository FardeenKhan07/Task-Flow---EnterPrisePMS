using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Central database helper providing ADO.NET wrapper methods.
/// All pages and DAL classes use this for SQL Server access.
/// </summary>
public class DBHelper
{
    // ── Connection String ────────────────────────────────────────────────────
    public static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString; }
    }

    public static SqlConnection GetConnection()
    {
        return new SqlConnection(ConnStr);
    }

    // ── SELECT → DataTable ───────────────────────────────────────────────────
    /// <summary>Executes a SELECT query and returns a DataTable.</summary>
    public static DataTable ExecuteQuery(string query, SqlParameter[] parameters = null)
    {
        DataTable dt = new DataTable();
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }
        }
        return dt;
    }

    // ── SELECT → DataSet ─────────────────────────────────────────────────────
    public static DataSet ExecuteQueryDS(string query, SqlParameter[] parameters = null)
    {
        DataSet ds = new DataSet();
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    da.Fill(ds);
            }
        }
        return ds;
    }

    // ── INSERT / UPDATE / DELETE ─────────────────────────────────────────────
    /// <summary>Executes a non-query command. Returns rows affected.</summary>
    public static int ExecuteNonQuery(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }
    }

    // ── SCALAR ───────────────────────────────────────────────────────────────
    /// <summary>Returns a single value (e.g. COUNT, MAX, first column of first row).</summary>
    public static object ExecuteScalar(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.CommandTimeout = 30;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }
    }

    // ── INSERT → returns new ID ──────────────────────────────────────────────
    /// <summary>Executes an INSERT statement and returns the new IDENTITY value.</summary>
    public static int ExecuteInsertGetID(string query, SqlParameter[] parameters = null)
    {
        if (!query.TrimEnd().ToUpper().Contains("SCOPE_IDENTITY"))
            query = query.TrimEnd(' ', ';') + "; SELECT CAST(SCOPE_IDENTITY() AS INT);";
        object result = ExecuteScalar(query, parameters);
        return (result != null && result != DBNull.Value) ? Convert.ToInt32(result) : 0;
    }

    // ── Stored Procedure ─────────────────────────────────────────────────────
    public static DataTable ExecuteStoredProc(string procName, SqlParameter[] parameters = null)
    {
        DataTable dt = new DataTable();
        using (SqlConnection conn = GetConnection())
        {
            using (SqlCommand cmd = new SqlCommand(procName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandTimeout = 60;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }
        }
        return dt;
    }

    // ── Helper: Safe string parameter ────────────────────────────────────────
    public static SqlParameter Param(string name, object value)
    {
        return new SqlParameter(name, value ?? (object)DBNull.Value);
    }

    public static SqlParameter ParamInt(string name, int? value)
    {
        return new SqlParameter(name, (object)value ?? DBNull.Value);
    }

    // ── Test Connection ──────────────────────────────────────────────────────
    public static bool TestConnection()
    {
        try
        {
            using (SqlConnection conn = GetConnection())
            {
                conn.Open();
                return conn.State == ConnectionState.Open;
            }
        }
        catch { return false; }
    }
}
