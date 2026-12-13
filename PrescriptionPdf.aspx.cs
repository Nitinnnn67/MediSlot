using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;

namespace MediSlot
{
    public partial class PrescriptionPdf : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["MediSlotConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int appId))
            {
                LoadPrescription(appId);
            }
        }

        private void LoadPrescription(int appId)
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                string query = @"
                    SELECT a.AppointmentID, a.PatientName, a.PatientAge, a.PatientPhone, a.AppointmentDate, a.SlotTime, a.Prescription,
                           d.DoctorName, d.Specialty, c.ClinicName, c.City
                    FROM Appointments a
                    INNER JOIN Doctors d ON a.DoctorID = d.DoctorID
                    INNER JOIN Clinics c ON a.ClinicID = c.ClinicID
                    WHERE a.AppointmentID = @ID";

                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@ID", appId);
                con.Open();

                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    if (rdr.Read())
                    {
                        lblRxId.Text = rdr["AppointmentID"].ToString();
                        lblClinicName.Text = rdr["ClinicName"].ToString();
                        lblClinicCity.Text = rdr["City"].ToString();
                        lblDoctorName.Text = rdr["DoctorName"].ToString();
                        lblSignDoctor.Text = rdr["DoctorName"].ToString();
                        lblSpecialty.Text = rdr["Specialty"].ToString();

                        lblPatientName.Text = rdr["PatientName"].ToString();
                        lblPatientAge.Text = rdr["PatientAge"].ToString();
                        lblPatientPhone.Text = rdr["PatientPhone"].ToString();
                        lblApptDate.Text = Convert.ToDateTime(rdr["AppointmentDate"]).ToString("dd MMM yyyy") + " (" + ((TimeSpan)rdr["SlotTime"]).ToString(@"hh\:mm") + ")";

                        string rawRx = rdr["Prescription"] != DBNull.Value ? rdr["Prescription"].ToString() : "";
                        ParseAndBindPrescription(rawRx);
                    }
                }
            }
        }

        private void ParseAndBindPrescription(string rawRx)
        {
            if (string.IsNullOrWhiteSpace(rawRx))
            {
                pnlExtraNotes.Visible = true;
                litExtraNotes.Text = "No prescription recorded yet.";
                return;
            }

            DataTable dtMeds = new DataTable();
            dtMeds.Columns.Add("MedicineName");
            dtMeds.Columns.Add("Dosage");
            dtMeds.Columns.Add("Timing");
            dtMeds.Columns.Add("Duration");

            List<string> extraNotes = new List<string>();
            string[] lines = rawRx.Split(new[] { "\r\n", "\r", "\n" }, StringSplitOptions.RemoveEmptyEntries);

            foreach (string rawLine in lines)
            {
                string line = rawLine.Trim();

                // 1. Extract Diagnosis if present
                if (line.StartsWith("Diagnosis:", StringComparison.OrdinalIgnoreCase))
                {
                    pnlDiagnosis.Visible = true;
                    lblDiagnosis.Text = HttpUtility.HtmlEncode(line.Substring(10).Trim());
                    continue;
                }

                // 2. Parse structured medicine rows separated by '|'
                if (line.Contains("|"))
                {
                    string cleanLine = line.TrimStart('•', '-', '*').Trim();
                    string[] parts = cleanLine.Split('|');

                    string medName = parts.Length > 0 ? parts[0].Trim() : "";
                    string dosage = parts.Length > 1 ? parts[1].Replace("Dosage:", "").Trim() : "-";
                    string timing = parts.Length > 2 ? parts[2].Trim() : "-";
                    string duration = parts.Length > 3 ? parts[3].Replace("For ", "").Trim() : "-";

                    dtMeds.Rows.Add(
                        HttpUtility.HtmlEncode(medName),
                        HttpUtility.HtmlEncode(dosage),
                        HttpUtility.HtmlEncode(timing),
                        HttpUtility.HtmlEncode(duration)
                    );
                }
                else
                {
                    // 3. Any additional doctor advice or free-text instructions
                    extraNotes.Add(HttpUtility.HtmlEncode(line));
                }
            }

            if (dtMeds.Rows.Count > 0)
            {
                pnlMedTable.Visible = true;
                rptMedicines.DataSource = dtMeds;
                rptMedicines.DataBind();
            }

            if (extraNotes.Count > 0)
            {
                pnlExtraNotes.Visible = true;
                litExtraNotes.Text = string.Join("<br />", extraNotes);
            }
        }
    }
}