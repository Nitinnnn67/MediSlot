using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI.WebControls;

namespace MediSlot
{
    public partial class AdminPanel : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["MediSlotConn"].ConnectionString;
        int ClinicID => Session["ClinicID"] != null ? Convert.ToInt32(Session["ClinicID"]) : 1;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["IsAdminAuthenticated"] == null || !(bool)Session["IsAdminAuthenticated"])
            {
                Response.Redirect("~/AdminLogin.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                calSchedDate.SelectedDate = DateTime.Today;
                SwitchTab("Doctors");
                BindAllAdminData();
            }
        }

        public string Format12Hour(object timeObj)
        {
            if (timeObj == null || timeObj == DBNull.Value) return "";
            TimeSpan ts = (TimeSpan)timeObj;
            return DateTime.Today.Add(ts).ToString("hh:mm tt");
        }

        public int CalculateSlotCount(object startObj, object endObj)
        {
            if (startObj == null || endObj == null || startObj == DBNull.Value || endObj == DBNull.Value) return 0;
            TimeSpan start = (TimeSpan)startObj;
            TimeSpan end = (TimeSpan)endObj;
            if (end <= start) return 0;
            return (int)((end - start).TotalMinutes / 10);
        }

        private TimeSpan Parse12HourPicker(DropDownList ddlHour, DropDownList ddlMin, DropDownList ddlAmPm)
        {
            int hour = int.Parse(ddlHour.SelectedValue);
            int minute = int.Parse(ddlMin.SelectedValue);
            string ampm = ddlAmPm.SelectedValue;

            if (ampm == "PM" && hour != 12) hour += 12;
            if (ampm == "AM" && hour == 12) hour = 0;

            return new TimeSpan(hour, minute, 0);
        }

        private void SwitchTab(string tabName)
        {
            pnlTabDoctors.Visible = (tabName == "Doctors");
            pnlTabSchedules.Visible = (tabName == "Schedules");
            pnlTabPatients.Visible = (tabName == "Patients");

            btnTabDoctors.CssClass = (tabName == "Doctors") ? "tab-btn active" : "tab-btn";
            btnTabSchedules.CssClass = (tabName == "Schedules") ? "tab-btn active" : "tab-btn";
            btnTabPatients.CssClass = (tabName == "Patients") ? "tab-btn active" : "tab-btn";
        }

        protected void btnTabDoctors_Click(object sender, EventArgs e) => SwitchTab("Doctors");
        protected void btnTabSchedules_Click(object sender, EventArgs e) => SwitchTab("Schedules");
        protected void btnTabPatients_Click(object sender, EventArgs e) => SwitchTab("Patients");

        private void BindAllAdminData(int? filterDocId = null)
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                SqlDataAdapter sdaDoc = new SqlDataAdapter("SELECT DoctorID, DoctorName, Specialty, IsActive FROM Doctors WHERE ClinicID=@CID ORDER BY DoctorID DESC", con);
                sdaDoc.SelectCommand.Parameters.AddWithValue("@CID", ClinicID);
                DataTable dtDoc = new DataTable();
                sdaDoc.Fill(dtDoc);

                gvDoctors.DataSource = dtDoc;
                gvDoctors.DataBind();

                ddlDoctors.DataSource = dtDoc;
                ddlDoctors.DataTextField = "DoctorName";
                ddlDoctors.DataValueField = "DoctorID";
                ddlDoctors.DataBind();

                ddlFilterDoctor.DataSource = dtDoc;
                ddlFilterDoctor.DataTextField = "DoctorName";
                ddlFilterDoctor.DataValueField = "DoctorID";
                ddlFilterDoctor.DataBind();
                ddlFilterDoctor.Items.Insert(0, new ListItem("-- All Doctors --", "0"));

                if (filterDocId.HasValue && ddlFilterDoctor.Items.FindByValue(filterDocId.Value.ToString()) != null)
                    ddlFilterDoctor.SelectedValue = filterDocId.Value.ToString();

                lblTotalDoctors.Text = dtDoc.Rows.Count.ToString();
                int activeCount = 0;
                foreach (DataRow r in dtDoc.Rows)
                {
                    if (Convert.ToBoolean(r["IsActive"])) activeCount++;
                }
                lblAvailDoctors.Text = activeCount.ToString();

                SqlDataAdapter sdaSched = new SqlDataAdapter(
                    "SELECT s.ScheduleID, d.DoctorName, s.AvailableDate, s.StartTime, s.EndTime FROM DoctorSchedules s INNER JOIN Doctors d ON s.DoctorID=d.DoctorID WHERE d.ClinicID=@CID ORDER BY s.AvailableDate DESC, s.StartTime ASC", con);
                sdaSched.SelectCommand.Parameters.AddWithValue("@CID", ClinicID);
                DataTable dtSched = new DataTable();
                sdaSched.Fill(dtSched);
                gvSchedules.DataSource = dtSched;
                gvSchedules.DataBind();

                string appQuery = @"
                    SELECT a.AppointmentID, d.DoctorName, a.PatientName, a.PatientAge, a.PatientPhone, a.AppointmentDate, a.SlotTime, a.Prescription
                    FROM Appointments a
                    INNER JOIN Doctors d ON a.DoctorID = d.DoctorID
                    WHERE a.ClinicID = @CID";

                if (filterDocId.HasValue && filterDocId.Value > 0)
                    appQuery += " AND a.DoctorID = @DocID";

                appQuery += " ORDER BY a.AppointmentDate DESC, a.SlotTime ASC";

                SqlDataAdapter sdaApp = new SqlDataAdapter(appQuery, con);
                sdaApp.SelectCommand.Parameters.AddWithValue("@CID", ClinicID);
                if (filterDocId.HasValue && filterDocId.Value > 0)
                    sdaApp.SelectCommand.Parameters.AddWithValue("@DocID", filterDocId.Value);

                DataTable dtApp = new DataTable();
                sdaApp.Fill(dtApp);
                gvAppointments.DataSource = dtApp;
                gvAppointments.DataBind();

                SqlCommand cmdTotalApp = new SqlCommand("SELECT COUNT(*) FROM Appointments WHERE ClinicID=@CID", con);
                cmdTotalApp.Parameters.AddWithValue("@CID", ClinicID);
                lblTotalAppointments.Text = cmdTotalApp.ExecuteScalar().ToString();

                SqlCommand cmdPendingRx = new SqlCommand("SELECT COUNT(*) FROM Appointments WHERE ClinicID=@CID AND (Prescription IS NULL OR LTRIM(RTRIM(Prescription)) = '')", con);
                cmdPendingRx.Parameters.AddWithValue("@CID", ClinicID);
                lblPendingRx.Text = cmdPendingRx.ExecuteScalar().ToString();
            }
        }

        protected void btnAddDoctor_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string docName = txtDocName.Text.Trim();
            string spec = txtSpecialty.Text.Trim();
            if (string.IsNullOrEmpty(docName) || string.IsNullOrEmpty(spec)) return;

            using (SqlConnection con = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("INSERT INTO Doctors (ClinicID, DoctorName, Specialty, IsActive) VALUES (@CID, @Name, @Spec, 1)", con);
                cmd.Parameters.AddWithValue("@CID", ClinicID);
                cmd.Parameters.AddWithValue("@Name", docName);
                cmd.Parameters.AddWithValue("@Spec", spec);
                con.Open();
                cmd.ExecuteNonQuery();
            }
            txtDocName.Text = "";
            txtSpecialty.Text = "";
            lblDocMsg.Text = "Doctor added and set to Available!";
            BindAllAdminData();
        }

        protected void gvDoctors_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewDoctorPatients")
            {
                string[] parts = e.CommandArgument.ToString().Split('|');
                int docId = Convert.ToInt32(parts[0]);
                string docName = parts[1];

                lblSelectedDoctorHeader.Text = "Dr. " + docName;
                pnlPrescription.Visible = false;
                SwitchTab("Patients");
                BindAllAdminData(docId);
            }
            else if (e.CommandName == "ToggleActive")
            {
                int docId = Convert.ToInt32(e.CommandArgument);
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    SqlCommand cmd = new SqlCommand("UPDATE Doctors SET IsActive = CASE WHEN IsActive = 1 THEN 0 ELSE 1 END WHERE DoctorID=@ID", con);
                    cmd.Parameters.AddWithValue("@ID", docId);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
                BindAllAdminData();
            }
        }

        protected void gvDoctors_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int docId = Convert.ToInt32(gvDoctors.DataKeys[e.RowIndex].Value);
            using (SqlConnection con = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM Doctors WHERE DoctorID=@ID", con);
                cmd.Parameters.AddWithValue("@ID", docId);
                con.Open();
                cmd.ExecuteNonQuery();
            }
            BindAllAdminData();
        }

        protected void btnAddSchedule_Click(object sender, EventArgs e)
        {
            if (ddlDoctors.Items.Count == 0)
            {
                lblSchedMsg.ForeColor = Color.Red;
                lblSchedMsg.Text = "Please add a doctor first.";
                return;
            }

            DateTime selectedDate = calSchedDate.SelectedDate.Date;
            DateTime now = DateTime.Now;

            if (selectedDate < now.Date)
            {
                lblSchedMsg.ForeColor = Color.Red;
                lblSchedMsg.Text = "Cannot create a schedule for a past date!";
                return;
            }

            TimeSpan startTs = Parse12HourPicker(ddlStartHour, ddlStartMin, ddlStartAmPm);
            TimeSpan endTs = Parse12HourPicker(ddlEndHour, ddlEndMin, ddlEndAmPm);

            if (endTs <= startTs)
            {
                lblSchedMsg.ForeColor = Color.Red;
                lblSchedMsg.Text = "End Time must be later than Start Time!";
                return;
            }

            if (selectedDate == now.Date && endTs <= now.TimeOfDay)
            {
                lblSchedMsg.ForeColor = Color.Red;
                lblSchedMsg.Text = $"That shift has already ended! Current time is {now:hh:mm tt}.";
                return;
            }

            int docId = Convert.ToInt32(ddlDoctors.SelectedValue);

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                SqlCommand overlapCmd = new SqlCommand(@"
                    SELECT COUNT(*) FROM DoctorSchedules
                    WHERE DoctorID = @DocID AND AvailableDate = @Date
                      AND (@Start < EndTime AND @End > StartTime)", con);
                overlapCmd.Parameters.AddWithValue("@DocID", docId);
                overlapCmd.Parameters.AddWithValue("@Date", selectedDate);
                overlapCmd.Parameters.AddWithValue("@Start", startTs);
                overlapCmd.Parameters.AddWithValue("@End", endTs);

                if ((int)overlapCmd.ExecuteScalar() > 0)
                {
                    lblSchedMsg.ForeColor = Color.Red;
                    lblSchedMsg.Text = "This doctor already has an overlapping schedule on that date!";
                    return;
                }

                SqlCommand cmd = new SqlCommand("INSERT INTO DoctorSchedules (DoctorID, AvailableDate, StartTime, EndTime) VALUES (@DocID, @Date, @Start, @End)", con);
                cmd.Parameters.AddWithValue("@DocID", docId);
                cmd.Parameters.AddWithValue("@Date", selectedDate);
                cmd.Parameters.AddWithValue("@Start", startTs);
                cmd.Parameters.AddWithValue("@End", endTs);
                cmd.ExecuteNonQuery();
            }

            lblSchedMsg.ForeColor = Color.Green;
            lblSchedMsg.Text = $"Schedule saved: {DateTime.Today.Add(startTs):hh:mm tt} to {DateTime.Today.Add(endTs):hh:mm tt}!";
            BindAllAdminData();
        }

        protected void gvSchedules_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int schedId = Convert.ToInt32(gvSchedules.DataKeys[e.RowIndex].Value);
            using (SqlConnection con = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM DoctorSchedules WHERE ScheduleID=@ID", con);
                cmd.Parameters.AddWithValue("@ID", schedId);
                con.Open();
                cmd.ExecuteNonQuery();
            }
            BindAllAdminData();
        }

        protected void ddlFilterDoctor_SelectedIndexChanged(object sender, EventArgs e)
        {
            int docId = Convert.ToInt32(ddlFilterDoctor.SelectedValue);
            lblSelectedDoctorHeader.Text = docId == 0 ? "All Doctors" : "Dr. " + ddlFilterDoctor.SelectedItem.Text;
            pnlPrescription.Visible = false;
            BindAllAdminData(docId);
        }

        protected void btnResetFilter_Click(object sender, EventArgs e)
        {
            lblSelectedDoctorHeader.Text = "All Doctors";
            pnlPrescription.Visible = false;
            BindAllAdminData(0);
        }

        protected void btnAddMedicineLine_Click(object sender, EventArgs e)
        {
            lblRxMsg.Text = "";
            string med = txtMedName.Text.Trim();
            if (string.IsNullOrEmpty(med))
            {
                lblRxMsg.Text = "* Enter a medicine name before clicking + Add Med.";
                return;
            }

            string line = $"{med}  |  Dosage: {ddlDosage.SelectedValue}  |  {ddlTiming.SelectedValue}  |  For {ddlDuration.SelectedValue}";
            if (!string.IsNullOrWhiteSpace(txtPrescription.Text))
                txtPrescription.Text += Environment.NewLine + "• " + line;
            else
                txtPrescription.Text = "• " + line;

            txtMedName.Text = "";
        }

        protected void gvAppointments_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "OpenRx")
            {
                lblRxMsg.Text = "";
                int appId = Convert.ToInt32(e.CommandArgument);
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    string q = @"
                        SELECT a.AppointmentID, a.PatientName, a.PatientAge, a.AppointmentDate, a.SlotTime, a.Prescription, d.DoctorName
                        FROM Appointments a
                        INNER JOIN Doctors d ON a.DoctorID = d.DoctorID
                        WHERE a.AppointmentID = @ID";
                    SqlCommand cmd = new SqlCommand(q, con);
                    cmd.Parameters.AddWithValue("@ID", appId);
                    con.Open();
                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            hfRxAppointmentID.Value = appId.ToString();
                            lblRxDoctor.Text = "Dr. " + rdr["DoctorName"].ToString();
                            lblRxPatient.Text = rdr["PatientName"].ToString() + " (Age " + rdr["PatientAge"].ToString() + ")";
                            TimeSpan slotTs = (TimeSpan)rdr["SlotTime"];
                            lblRxDate.Text = Convert.ToDateTime(rdr["AppointmentDate"]).ToString("dd MMM yyyy") + " at " + DateTime.Today.Add(slotTs).ToString("hh:mm tt");

                            string fullRx = rdr["Prescription"] != DBNull.Value ? rdr["Prescription"].ToString() : "";
                            if (fullRx.StartsWith("Diagnosis: "))
                            {
                                int idx = fullRx.IndexOf("\n\n");
                                if (idx > 0)
                                {
                                    txtDiagnosis.Text = fullRx.Substring(11, idx - 11);
                                    txtPrescription.Text = fullRx.Substring(idx + 2);
                                }
                                else
                                {
                                    txtDiagnosis.Text = "";
                                    txtPrescription.Text = fullRx;
                                }
                            }
                            else
                            {
                                txtDiagnosis.Text = "";
                                txtPrescription.Text = fullRx;
                            }

                            pnlPrescription.Visible = true;
                        }
                    }
                }
            }
        }

        protected void btnSaveRx_Click(object sender, EventArgs e)
        {
            string diag = txtDiagnosis.Text.Trim();
            string body = txtPrescription.Text.Trim();

            if (string.IsNullOrEmpty(diag) && string.IsNullOrEmpty(body))
            {
                lblRxMsg.Text = "* Please enter a Clinical Diagnosis or at least one medicine/instruction before saving.";
                return;
            }

            int appId = Convert.ToInt32(hfRxAppointmentID.Value);
            string finalRx = string.IsNullOrEmpty(diag) ? body : $"Diagnosis: {diag}\n\n{body}";

            using (SqlConnection con = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("UPDATE Appointments SET Prescription=@Rx WHERE AppointmentID=@ID", con);
                cmd.Parameters.AddWithValue("@Rx", finalRx);
                cmd.Parameters.AddWithValue("@ID", appId);
                con.Open();
                cmd.ExecuteNonQuery();
            }

            pnlPrescription.Visible = false;
            int currentDocFilter = Convert.ToInt32(ddlFilterDoctor.SelectedValue);
            BindAllAdminData(currentDocFilter);
        }

        protected void btnCancelRx_Click(object sender, EventArgs e) => pnlPrescription.Visible = false;

        protected void gvAppointments_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int appId = Convert.ToInt32(gvAppointments.DataKeys[e.RowIndex].Value);
            using (SqlConnection con = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM Appointments WHERE AppointmentID=@ID", con);
                cmd.Parameters.AddWithValue("@ID", appId);
                con.Open();
                cmd.ExecuteNonQuery();
            }
            int currentDocFilter = Convert.ToInt32(ddlFilterDoctor.SelectedValue);
            BindAllAdminData(currentDocFilter);
        }
    }
}