using System;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;

public class PasswordReset
{
    public static void Main()
    {
        string plainText = "pass@123";
        string hash = "";
        using (SHA256CryptoServiceProvider sha256 = new SHA256CryptoServiceProvider())
        {
            byte[] inputBytes = Encoding.Default.GetBytes(plainText);
            byte[] hashBytes  = sha256.ComputeHash(inputBytes);
            hash = BitConverter.ToString(hashBytes).Replace("-", "").ToUpper();
        }
        Console.WriteLine("Computed Hash: " + hash);
        
        string connStr = @"Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=EnterpriseProjectMS;Integrated Security=True";
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("UPDATE tblUsers SET PasswordHash = @hash, IsFirstLogin = 0", conn))
            {
                cmd.Parameters.AddWithValue("@hash", hash);
                int rows = cmd.ExecuteNonQuery();
                Console.WriteLine("Rows updated: " + rows);
            }
        }
    }
}
