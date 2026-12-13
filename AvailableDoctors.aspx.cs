using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MediSlot
{
    public partial class AvailableDoctors : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["MediSlotConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadTodaysDoctors();
            }
        }

        private DateTime GetIndiaTime()
        {
            try
            {
                TimeZoneInfo istZone = TimeZoneInfo.FindSystemTimeZoneById("India Standard Time");
                return TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, istZone);
            }
            catch
            {
                return DateTime.Now;
            }
        }

        private void LoadTodaysDoctors()
        {
            int clinicId = Session["ClinicID"] != null ? Convert.ToInt32(Session["ClinicID"]) : 1;
            DateTime istNow = GetIndiaTime();
            TimeSpan currentTime = istNow.TimeOfDay;

            DataTable dtDisplay = new DataTable();
            dtDisplay.Columns.Add("DoctorID", typeof(int));
            dtDisplay.Columns.Add("DoctorName", typeof(string));
            dtDisplay.Columns.Add("Specialty", typeof(string));
            dtDisplay.Columns.Add("WindowText", typeof(string));
            dtDisplay.Columns.Add("RemainingFutureSlots", typeof(int));
            dtDisplay.Columns.Add("ClosedReason", typeof(string));

            try
            {
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    con.Open();

                    string query = @"
                        SELECT d.DoctorID, d.DoctorName, d.Specialty, s.StartTime, s.EndTime
                        FROM Doctors d
                        INNER JOIN DoctorSchedules s ON d.DoctorID = s.DoctorID
                        WHERE d.ClinicID = @CID AND d.IsActive = 1 AND s.AvailableDate = @TodayDate
                        ORDER BY s.StartTime ASC";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@CID", clinicId);
                    cmd.Parameters.AddWithValue("@TodayDate", istNow.Date);

                    DataTable dtRaw = new DataTable();
                    new SqlDataAdapter(cmd).Fill(dtRaw);

                    foreach (DataRow row in dtRaw.Rows)
                    {
                        int docId = Convert.ToInt32(row["DoctorID"]);
                        TimeSpan start = (TimeSpan)row["StartTime"];
                        TimeSpan end = (TimeSpan)row["EndTime"];

                        HashSet<TimeSpan> booked = new HashSet<TimeSpan>();
                        SqlCommand cmdBooked = new SqlCommand(
                            "SELECT SlotTime FROM Appointments WHERE DoctorID=@DocID AND AppointmentDate=@TodayDate AND Status='Confirmed'", con);
                        cmdBooked.Parameters.AddWithValue("@DocID", docId);
                        cmdBooked.Parameters.AddWithValue("@TodayDate", istNow.Date);

                        using (SqlDataReader rdr = cmdBooked.ExecuteReader())
                        {
                            while (rdr.Read())
                                booked.Add((TimeSpan)rdr["SlotTime"]);
                        }

                        int futureOpenSlots = 0;
                        for (TimeSpan cur = start; cur < end; cur = cur.Add(TimeSpan.FromMinutes(10)))
                        {
                            if (cur > currentTime && !booked.Contains(cur))
                            {
                                futureOpenSlots++;
                            }
                        }

                        string windowText = $"{istNow.Date.Add(start):hh:mm tt} - {istNow.Date.Add(end):hh:mm tt}";
                        string closedReason = (end <= currentTime)
                            ? $"Shift Ended at {istNow.Date.Add(end):hh:mm tt}"
                            : "All Upcoming Slots Full";

                        dtDisplay.Rows.Add(
                            docId,
                            row["DoctorName"].ToString(),
                            row["Specialty"].ToString(),
                            windowText,
                            futureOpenSlots,
                            closedReason
                        );
                    }
                }
            }
            catch (Exception)
            {
                pnlNoDoctors.Visible = true;
                return;
            }

            if (dtDisplay.Rows.Count > 0)
            {
                rptDoctors.DataSource = dtDisplay;
                rptDoctors.DataBind();
                pnlNoDoctors.Visible = false;
            }
            else
            {
                pnlNoDoctors.Visible = true;
            }
        }
    }
}