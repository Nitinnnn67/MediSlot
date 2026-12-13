using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;

namespace MediSlot
{
    public partial class AdminLogin : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["IsAdminAuthenticated"] != null && (bool)Session["IsAdminAuthenticated"])
            {
                Response.Redirect("~/AdminPanel.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string user = txtUsername.Text.Trim();
            string pass = txtPassword.Text;

            if (string.IsNullOrEmpty(user) || string.IsNullOrEmpty(pass))
            {
                ShowError("Please enter both your username and password.");
                return;
            }

            var connSetting = ConfigurationManager.ConnectionStrings["MediSlotConn"];
            if (connSetting == null || string.IsNullOrWhiteSpace(connSetting.ConnectionString))
            {
                ShowError("Database connection string 'MediSlotConn' is missing in Web.config.");
                return;
            }

            try
            {
                using (SqlConnection con = new SqlConnection(connSetting.ConnectionString))
                {
                    con.Open();
                    EnsureAdminTableSeeded(con);

                    SqlCommand cmd = new SqlCommand("SELECT AdminID, ClinicID FROM ClinicAdmins WHERE Username=@U AND PasswordHash=@P", con);
                    cmd.Parameters.AddWithValue("@U", user);
                    cmd.Parameters.AddWithValue("@P", pass);

                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            Session["IsAdminAuthenticated"] = true;
                            Session["AdminUsername"] = user;
                            Session["ClinicID"] = Convert.ToInt32(rdr["ClinicID"]);
                            Response.Redirect("~/AdminPanel.aspx", false);
                            Context.ApplicationInstance.CompleteRequest();
                            return;
                        }
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                ShowError("SQL Connection Error (" + sqlEx.Number + "): " + HttpUtility.HtmlEncode(sqlEx.Message) +
                          " — Verify Data Source in Web.config matches your SQL Server instance.");
                return;
            }
            catch (Exception ex)
            {
                ShowError("System Error: " + HttpUtility.HtmlEncode(ex.Message));
                return;
            }

            ShowError("Invalid username or password. Please verify your credentials and try again.");
        }

        // Ensures Clinics & ClinicAdmins tables exist and have a default admin account
        private void EnsureAdminTableSeeded(SqlConnection con)
        {
            string ensureSql = @"
                IF OBJECT_ID('dbo.Clinics', 'U') IS NULL
                BEGIN
                    CREATE TABLE Clinics (
                        ClinicID INT IDENTITY(1,1) PRIMARY KEY,
                        ClinicName NVARCHAR(120) NOT NULL,
                        City NVARCHAR(80) NOT NULL
                    );
                END

                IF NOT EXISTS (SELECT 1 FROM Clinics)
                BEGIN
                    INSERT INTO Clinics (ClinicName, City) VALUES ('MediSlot Central Clinic', 'Mumbai');
                END

                IF OBJECT_ID('dbo.ClinicAdmins', 'U') IS NULL
                BEGIN
                    CREATE TABLE ClinicAdmins (
                        AdminID INT IDENTITY(1,1) PRIMARY KEY,
                        ClinicID INT NOT NULL FOREIGN KEY REFERENCES Clinics(ClinicID),
                        Username NVARCHAR(50) NOT NULL UNIQUE,
                        PasswordHash NVARCHAR(100) NOT NULL
                    );
                END

                IF NOT EXISTS (SELECT 1 FROM ClinicAdmins)
                BEGIN
                    DECLARE @CID INT = (SELECT TOP 1 ClinicID FROM Clinics ORDER BY ClinicID ASC);
                    INSERT INTO ClinicAdmins (ClinicID, Username, PasswordHash) VALUES (@CID, 'admin', 'admin123');
                END";

            using (SqlCommand cmd = new SqlCommand(ensureSql, con))
            {
                cmd.ExecuteNonQuery();
            }
        }

        private void ShowError(string msg)
        {
            pnlLoginError.Visible = true;
            lblError.Text = msg;
        }
    }
}