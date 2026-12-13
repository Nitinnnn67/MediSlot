using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Net;
using System.Net.Mail;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI.WebControls;

namespace MediSlot
{
    public partial class BookingBot : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["MediSlotConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                InitBot();
            }
        }

        private void InitBot()
        {
            Session["ChatStep"] = "Start";
            Session["ChatHtml"] = $"<div class='chat-message bot-message'><strong>MediSlot Bot:</strong> Welcome! Current time is <strong>{DateTime.Now:hh:mm tt}</strong>. Click <strong>Start Appointment Booking</strong> below to view doctors available right now.</div>";
            litChatHistory.Text = Session["ChatHtml"].ToString();

            pnlStartBtn.Visible = true;
            pnlDoctorButtons.Visible = false;
            pnlSlotButtons.Visible = false;
            pnlTextInput.Visible = false;
        }

        protected void btnRestart_Click(object sender, EventArgs e) => InitBot();

        protected void btnStartChat_Click(object sender, EventArgs e)
        {
            AppendUser("Start Appointment Booking");
            pnlStartBtn.Visible = false;

            int clinicId = Session["ClinicID"] != null ? Convert.ToInt32(Session["ClinicID"]) : 1;
            DataTable dtDocs = GetRealTimeAvailableDoctors(clinicId);

            if (dtDocs.Rows.Count == 0)
            {
                AppendBot($"No doctors are currently available after <strong>{DateTime.Now:hh:mm tt}</strong> today at this clinic. Please switch clinics at the top or check back later.");
                litChatHistory.Text = Session["ChatHtml"].ToString();
                return;
            }

            rptDoctorChoices.DataSource = dtDocs;
            rptDoctorChoices.DataBind();
            pnlDoctorButtons.Visible = true;
            Session["ChatStep"] = "PickDoctor";

            AppendBot($"Doctors available right now (as of <strong>{DateTime.Now:hh:mm tt}</strong>). Please choose a doctor:");
            litChatHistory.Text = Session["ChatHtml"].ToString();
        }

        protected void rptDoctorChoices_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "PickDoctor")
            {
                string[] parts = e.CommandArgument.ToString().Split('|');
                int docId = Convert.ToInt32(parts[0]);
                string docName = parts[1];

                Session["Bot_DocID"] = docId;
                Session["Bot_DocName"] = docName;

                AppendUser("Dr. " + docName);

                List<string> freeSlots = GetRealTime10MinSlots(docId);
                if (freeSlots.Count == 0)
                {
                    AppendBot($"Sorry, <strong>Dr. {HttpUtility.HtmlEncode(docName)}</strong> has no upcoming 10-minute slots left after <strong>{DateTime.Now:hh:mm tt}</strong> today. Please choose another doctor above:");
                    litChatHistory.Text = Session["ChatHtml"].ToString();
                    return;
                }

                pnlDoctorButtons.Visible = false;
                rptSlotChoices.DataSource = freeSlots;
                rptSlotChoices.DataBind();
                pnlSlotButtons.Visible = true;
                Session["ChatStep"] = "PickSlot";

                AppendBot($"Select an upcoming <strong>10-minute slot</strong> for Dr. {HttpUtility.HtmlEncode(docName)}:");
                litChatHistory.Text = Session["ChatHtml"].ToString();
            }
        }

        protected void rptSlotChoices_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "PickSlot")
            {
                string chosenSlot = e.CommandArgument.ToString();
                DateTime parsedTime = DateTime.ParseExact(chosenSlot, "hh:mm tt", CultureInfo.InvariantCulture);

                if (parsedTime.TimeOfDay <= DateTime.Now.TimeOfDay)
                {
                    AppendBot($"The <strong>{chosenSlot}</strong> slot has just passed (Current time: {DateTime.Now:hh:mm tt}). Please pick a later slot:");
                    int docId = Convert.ToInt32(Session["Bot_DocID"]);
                    rptSlotChoices.DataSource = GetRealTime10MinSlots(docId);
                    rptSlotChoices.DataBind();
                    litChatHistory.Text = Session["ChatHtml"].ToString();
                    return;
                }

                Session["Bot_Slot"] = chosenSlot;

                AppendUser("Time Slot: " + chosenSlot);
                pnlSlotButtons.Visible = false;
                pnlTextInput.Visible = true;
                txtUserInput.Attributes["placeholder"] = "Enter patient's full name";
                Session["ChatStep"] = "AskFullName";

                AppendBot("Please enter the patient's <strong>Full Name</strong>:");
                litChatHistory.Text = Session["ChatHtml"].ToString();
            }
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            string input = txtUserInput.Text.Trim();
            if (string.IsNullOrEmpty(input)) return;

            AppendUser(input);
            txtUserInput.Text = "";

            string step = Session["ChatStep"]?.ToString() ?? "";

            if (step == "AskFullName")
            {
                if (!Regex.IsMatch(input, @"^[a-zA-Z\s.]{2,60}$"))
                {
                    AppendBot("Please enter a valid <strong>Full Name</strong> (letters and spaces only, 2–60 characters):");
                }
                else
                {
                    Session["Bot_FullName"] = input;
                    Session["ChatStep"] = "AskAge";
                    txtUserInput.Attributes["placeholder"] = "Enter age in years";
                    AppendBot($"Thank you, <strong>{HttpUtility.HtmlEncode(input)}</strong>. Please enter patient's <strong>Age</strong> (1–120):");
                }
            }
            else if (step == "AskAge")
            {
                if (!int.TryParse(input, out int age) || age < 1 || age > 120)
                {
                    AppendBot("Invalid age. Please enter a number between <strong>1</strong> and <strong>120</strong>:");
                }
                else
                {
                    Session["Bot_Age"] = age;
                    Session["ChatStep"] = "AskPhone";
                    txtUserInput.Attributes["placeholder"] = "Enter 10-digit mobile number";
                    AppendBot("Please enter a valid <strong>10-digit Mobile Number</strong>:");
                }
            }
            else if (step == "AskPhone")
            {
                if (!Regex.IsMatch(input, @"^[6-9]\d{9}$"))
                {
                    AppendBot("Invalid mobile number. Please enter a valid <strong>10-digit Indian mobile number</strong>:");
                }
                else
                {
                    Session["Bot_Phone"] = input;
                    Session["ChatStep"] = "AskEmail";
                    txtUserInput.Attributes["placeholder"] = "Enter email address";
                    AppendBot("Please enter your <strong>Email Address</strong> for appointment confirmation:");
                }
            }
            else if (step == "AskEmail")
            {
                if (!Regex.IsMatch(input, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
                {
                    AppendBot("Invalid email format. Please enter a valid <strong>Email Address</strong>:");
                }
                else
                {
                    CompleteBooking(input);
                }
            }

            litChatHistory.Text = Session["ChatHtml"].ToString();
        }

        private void CompleteBooking(string email)
        {
            int clinicId = Session["ClinicID"] != null ? Convert.ToInt32(Session["ClinicID"]) : 1;
            int docId = Convert.ToInt32(Session["Bot_DocID"]);
            string docName = Session["Bot_DocName"].ToString();
            string slotStr12Hr = Session["Bot_Slot"].ToString();
            string fullName = Session["Bot_FullName"].ToString();
            int age = Convert.ToInt32(Session["Bot_Age"]);
            string phone = Session["Bot_Phone"].ToString();

            DateTime parsedTime = DateTime.ParseExact(slotStr12Hr, "hh:mm tt", CultureInfo.InvariantCulture);
            TimeSpan slotTime = parsedTime.TimeOfDay;

            if (slotTime <= DateTime.Now.TimeOfDay)
            {
                AppendBot($"Sorry, the <strong>{slotStr12Hr}</strong> slot has expired (Current time: <strong>{DateTime.Now:hh:mm tt}</strong>). Click <strong>Start Over</strong> to select an upcoming slot.");
                pnlTextInput.Visible = false;
                return;
            }

            int appointmentId = 0;
            string clinicDisplay = "MediSlot Healthcare Clinic";
            string docSpecialty = "Specialist Consultation";

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                SqlCommand checkCmd = new SqlCommand(
                    "SELECT COUNT(*) FROM Appointments WHERE DoctorID=@DocID AND AppointmentDate=CAST(GETDATE() AS DATE) AND SlotTime=@Slot AND Status='Confirmed'", con);
                checkCmd.Parameters.AddWithValue("@DocID", docId);
                checkCmd.Parameters.AddWithValue("@Slot", slotTime);

                if ((int)checkCmd.ExecuteScalar() > 0)
                {
                    AppendBot("That 10-minute slot was just reserved by another patient. Click <strong>Start Over</strong> to select a different slot.");
                    pnlTextInput.Visible = false;
                    return;
                }

                // Fetch Clinic Name & Doctor Specialty for the Email Template
                SqlCommand infoCmd = new SqlCommand(@"
                    SELECT c.ClinicName + ' (' + c.City + ')' AS ClinicFull, d.Specialty
                    FROM Clinics c
                    INNER JOIN Doctors d ON d.ClinicID = c.ClinicID
                    WHERE c.ClinicID = @CID AND d.DoctorID = @DocID", con);
                infoCmd.Parameters.AddWithValue("@CID", clinicId);
                infoCmd.Parameters.AddWithValue("@DocID", docId);
                using (SqlDataReader rdr = infoCmd.ExecuteReader())
                {
                    if (rdr.Read())
                    {
                        clinicDisplay = rdr["ClinicFull"].ToString();
                        docSpecialty = rdr["Specialty"].ToString();
                    }
                }

                SqlCommand insertCmd = new SqlCommand(@"
                    INSERT INTO Appointments (ClinicID, DoctorID, PatientName, PatientAge, PatientPhone, PatientEmail, AppointmentDate, SlotTime)
                    OUTPUT INSERTED.AppointmentID
                    VALUES (@CID, @DocID, @PName, @Age, @Phone, @Email, CAST(GETDATE() AS DATE), @Slot)", con);

                insertCmd.Parameters.AddWithValue("@CID", clinicId);
                insertCmd.Parameters.AddWithValue("@DocID", docId);
                insertCmd.Parameters.AddWithValue("@PName", fullName);
                insertCmd.Parameters.AddWithValue("@Age", age);
                insertCmd.Parameters.AddWithValue("@Phone", phone);
                insertCmd.Parameters.AddWithValue("@Email", email);
                insertCmd.Parameters.AddWithValue("@Slot", slotTime);
                appointmentId = Convert.ToInt32(insertCmd.ExecuteScalar());
            }

            string smtpMsg = SendHtmlConfirmationEmail(email, appointmentId, clinicDisplay, fullName, age, phone, docName, docSpecialty, slotStr12Hr);

            pnlTextInput.Visible = false;
            Session["ChatStep"] = "Done";

            string summaryCard = $@"
                <div class='chat-message success-message'>
                    <strong><svg class='icon' aria-hidden='true'><use href='#icon-check'></use></svg> MediSlot Appointment Confirmed! (Booking ID: #MS-{appointmentId:D4})</strong><br/><br/>
                    <strong>Clinic:</strong> {HttpUtility.HtmlEncode(clinicDisplay)}<br/>
                    <strong>Patient:</strong> {HttpUtility.HtmlEncode(fullName)} (Age: {age})<br/>
                    <strong>Contact:</strong> {HttpUtility.HtmlEncode(phone)} | {HttpUtility.HtmlEncode(email)}<br/>
                    <strong>Doctor:</strong> Dr. {HttpUtility.HtmlEncode(docName)} ({HttpUtility.HtmlEncode(docSpecialty)})<br/>
                    <strong>Date &amp; Slot:</strong> {DateTime.Today:dd MMM yyyy} at <strong>{slotStr12Hr}</strong> (10-Min Slot)<br/><br/>
                    {smtpMsg}
                </div>";

            Session["ChatHtml"] += summaryCard;
        }

        private string SendHtmlConfirmationEmail(
            string toEmail,
            int appointmentId,
            string clinicName,
            string patientName,
            int age,
            string phone,
            string docName,
            string specialty,
            string slotStr)
        {
            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                string safeClinic = HttpUtility.HtmlEncode(clinicName);
                string safePatient = HttpUtility.HtmlEncode(patientName);
                string safePhone = HttpUtility.HtmlEncode(phone);
                string safeEmail = HttpUtility.HtmlEncode(toEmail);
                string safeDoc = HttpUtility.HtmlEncode(docName);
                string safeSpec = HttpUtility.HtmlEncode(specialty);
                string safeSlot = HttpUtility.HtmlEncode(slotStr);
                string apptDateStr = DateTime.Today.ToString("dddd, dd MMM yyyy");
                string bookingRef = $"#MS-{appointmentId:D4}";

                string htmlBody = $@"
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8' />
    <meta name='viewport' content='width=device-width, initial-scale=1.0' />
</head>
<body style='margin:0; padding:0; background-color:#f1f5f9; font-family:""Segoe UI"", Arial, sans-serif; color:#0f172a;'>
    <table role='presentation' width='100%' cellspacing='0' cellpadding='0' border='0' style='background-color:#f1f5f9; padding:28px 12px;'>
        <tr>
            <td align='center'>
                <table role='presentation' width='100%' cellspacing='0' cellpadding='0' border='0' style='max-width:600px; background-color:#ffffff; border-radius:14px; overflow:hidden; border:1px solid #e2e8f0; box-shadow:0 4px 16px rgba(15,23,42,0.06);'>
                    
                    <!-- Top Brand Header -->
                    <tr>
                        <td style='background:linear-gradient(135deg, #0f172a 0%, #0077e6 100%); padding:26px 28px; text-align:left;'>
                            <div style='font-size:22px; font-weight:800; color:#ffffff; letter-spacing:-0.3px;'>
                                MediSlot <span style='font-weight:400; color:#bae6fd;'>Healthcare</span>
                            </div>
                            <div style='font-size:13px; color:#e0f2fe; margin-top:4px;'>
                                {safeClinic} &bull; Smart 10-Minute Slot System
                            </div>
                        </td>
                    </tr>

                    <!-- Confirmation Status Banner -->
                    <tr>
                        <td style='padding:26px 28px 10px 28px;'>
                            <div style='display:inline-block; background-color:#dcfce7; color:#166534; font-size:12px; font-weight:700; padding:6px 12px; border-radius:20px; text-transform:uppercase; letter-spacing:0.5px;'>
                                Appointment Confirmed
                            </div>
                            <h2 style='margin:14px 0 8px 0; font-size:21px; color:#0f172a;'>
                                Hello {safePatient},
                            </h2>
                            <p style='margin:0; font-size:14.5px; line-height:1.6; color:#475569;'>
                                Your 10-minute medical consultation has been reserved. Please keep your Booking ID handy when arriving at the clinic.
                            </p>
                        </td>
                    </tr>

                    <!-- Highlighted Time & Reference Box -->
                    <tr>
                        <td style='padding:16px 28px;'>
                            <table role='presentation' width='100%' cellspacing='0' cellpadding='0' border='0' style='background-color:#eff6ff; border:1px solid #bfdbfe; border-radius:10px;'>
                                <tr>
                                    <td style='padding:16px 20px; width:55%;'>
                                        <div style='font-size:11.5px; font-weight:700; color:#1d4ed8; text-transform:uppercase;'>Scheduled Date &amp; Slot</div>
                                        <div style='font-size:16px; font-weight:800; color:#0f172a; margin-top:4px;'>{apptDateStr}</div>
                                        <div style='font-size:18px; font-weight:800; color:#0077e6; margin-top:2px;'>{safeSlot} (10 Mins)</div>
                                    </td>
                                    <td style='padding:16px 20px; width:45%; border-left:1px solid #bfdbfe; text-align:right; vertical-align:middle;'>
                                        <div style='font-size:11.5px; font-weight:700; color:#64748b; text-transform:uppercase;'>Booking Reference</div>
                                        <div style='font-size:20px; font-weight:800; color:#0f172a; margin-top:4px;'>{bookingRef}</div>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>

                    <!-- Detailed Consultation Summary Table -->
                    <tr>
                        <td style='padding:6px 28px 22px 28px;'>
                            <table role='presentation' width='100%' cellspacing='0' cellpadding='0' border='0' style='border-collapse:collapse; font-size:14px;'>
                                <tr>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#64748b; width:38%;'>Consulting Doctor</td>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#0f172a; font-weight:700;'>Dr. {safeDoc}</td>
                                </tr>
                                <tr>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#64748b;'>Department / Specialty</td>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#0284c7; font-weight:600;'>{safeSpec}</td>
                                </tr>
                                <tr>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#64748b;'>Clinic Location</td>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#0f172a; font-weight:600;'>{safeClinic}</td>
                                </tr>
                                <tr>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#64748b;'>Patient Name &amp; Age</td>
                                    <td style='padding:10px 0; border-bottom:1px solid #f1f5f9; color:#0f172a; font-weight:600;'>{safePatient} ({age} Years)</td>
                                </tr>
                                <tr>
                                    <td style='padding:10px 0; color:#64748b;'>Registered Contact</td>
                                    <td style='padding:10px 0; color:#0f172a; font-weight:600;'>{safePhone} &bull; {safeEmail}</td>
                                </tr>
                            </table>
                        </td>
                    </tr>

                    <!-- Patient Instructions Notice -->
                    <tr>
                        <td style='padding:0 28px 24px 28px;'>
                            <div style='background-color:#f8fafc; border-left:4px solid #16a34a; padding:12px 16px; border-radius:6px; font-size:13px; color:#334155; line-height:1.5;'>
                                <strong>Clinic Arrival Note:</strong> Please arrive <strong>5 minutes prior</strong> to your 10-minute slot ({safeSlot}) and carry any previous medical reports if applicable.
                            </div>
                        </td>
                    </tr>

                    <!-- Footer -->
                    <tr>
                        <td style='background-color:#0f172a; padding:18px 28px; text-align:center; font-size:12px; color:#94a3b8;'>
                            &copy; 2026 <strong style='color:#ffffff;'>MediSlot Healthcare Portal</strong> &bull; Automated Appointment Confirmation<br/>
                            Please do not reply directly to this system-generated email.
                        </td>
                    </tr>

                </table>
            </td>
        </tr>
    </table>
</body>
</html>";

                using (MailMessage mail = new MailMessage())
                {
                    mail.From = new MailAddress("officelvivek2004@gmail.com", "MediSlot Healthcare");
                    mail.To.Add(toEmail);
                    mail.Subject = $"MediSlot Appointment Confirmed ({bookingRef}) — {slotStr}";
                    mail.IsBodyHtml = true;
                    mail.Body = htmlBody;

                    using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
                    {
                        smtp.EnableSsl = true;
                        smtp.UseDefaultCredentials = false;
                        smtp.Credentials = new NetworkCredential("officelvivek2004@gmail.com", "eiki qneq sgwq mpmy");
                        smtp.Send(mail);
                    }
                }

                return "<svg class='icon' aria-hidden='true'><use href='#icon-mail'></use></svg> Formatted confirmation email sent to <strong>" + HttpUtility.HtmlEncode(toEmail) + "</strong>.";
            }
            catch (Exception ex)
            {
                return "<svg class='icon' aria-hidden='true'><use href='#icon-database'></use></svg> Booking saved in database (SMTP notice: " + HttpUtility.HtmlEncode(ex.Message) + ").";
            }
        }

        private DataTable GetRealTimeAvailableDoctors(int clinicId)
        {
            TimeSpan currentTime = DateTime.Now.TimeOfDay;
            DataTable dtValidDocs = new DataTable();
            dtValidDocs.Columns.Add("DoctorID", typeof(int));
            dtValidDocs.Columns.Add("DoctorName", typeof(string));
            dtValidDocs.Columns.Add("Specialty", typeof(string));
            dtValidDocs.Columns.Add("WindowText", typeof(string));

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();
                string query = @"
                    SELECT d.DoctorID, d.DoctorName, d.Specialty, s.StartTime, s.EndTime
                    FROM Doctors d
                    INNER JOIN DoctorSchedules s ON d.DoctorID = s.DoctorID
                    WHERE d.ClinicID = @CID AND d.IsActive = 1 
                      AND s.AvailableDate = CAST(GETDATE() AS DATE)
                      AND s.EndTime > @CurrentTime
                    ORDER BY s.StartTime ASC";

                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@CID", clinicId);
                cmd.Parameters.AddWithValue("@CurrentTime", currentTime);

                DataTable dtRaw = new DataTable();
                new SqlDataAdapter(cmd).Fill(dtRaw);

                HashSet<int> addedDocIds = new HashSet<int>();

                foreach (DataRow row in dtRaw.Rows)
                {
                    int docId = Convert.ToInt32(row["DoctorID"]);
                    if (addedDocIds.Contains(docId)) continue;

                    if (GetRealTime10MinSlots(docId).Count > 0)
                    {
                        TimeSpan start = (TimeSpan)row["StartTime"];
                        TimeSpan end = (TimeSpan)row["EndTime"];
                        string windowText = $"{DateTime.Today.Add(start):hh:mm tt} - {DateTime.Today.Add(end):hh:mm tt}";

                        dtValidDocs.Rows.Add(docId, row["DoctorName"].ToString(), row["Specialty"].ToString(), windowText);
                        addedDocIds.Add(docId);
                    }
                }
            }
            return dtValidDocs;
        }

        private List<string> GetRealTime10MinSlots(int doctorId)
        {
            TimeSpan currentTime = DateTime.Now.TimeOfDay;
            List<(TimeSpan Start, TimeSpan End)> windows = new List<(TimeSpan, TimeSpan)>();
            HashSet<TimeSpan> booked = new HashSet<TimeSpan>();

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();
                SqlCommand cmdSched = new SqlCommand("SELECT StartTime, EndTime FROM DoctorSchedules WHERE DoctorID=@DocID AND AvailableDate=CAST(GETDATE() AS DATE) AND EndTime > @CurrentTime ORDER BY StartTime ASC", con);
                cmdSched.Parameters.AddWithValue("@DocID", doctorId);
                cmdSched.Parameters.AddWithValue("@CurrentTime", currentTime);

                using (SqlDataReader rdr = cmdSched.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        windows.Add(((TimeSpan)rdr["StartTime"], (TimeSpan)rdr["EndTime"]));
                    }
                }

                SqlCommand cmdBooked = new SqlCommand("SELECT SlotTime FROM Appointments WHERE DoctorID=@DocID AND AppointmentDate=CAST(GETDATE() AS DATE) AND Status='Confirmed'", con);
                cmdBooked.Parameters.AddWithValue("@DocID", doctorId);
                using (SqlDataReader rdr = cmdBooked.ExecuteReader())
                {
                    while (rdr.Read())
                        booked.Add((TimeSpan)rdr["SlotTime"]);
                }
            }

            List<string> free = new List<string>();
            foreach (var w in windows)
            {
                for (TimeSpan cur = w.Start; cur < w.End; cur = cur.Add(TimeSpan.FromMinutes(10)))
                {
                    if (cur > currentTime && !booked.Contains(cur))
                    {
                        string slot12Hr = DateTime.Today.Add(cur).ToString("hh:mm tt", CultureInfo.InvariantCulture);
                        if (!free.Contains(slot12Hr))
                            free.Add(slot12Hr);
                    }
                }
            }
            return free;
        }

        private void AppendBot(string html)
        {
            Session["ChatHtml"] += $"<div class='chat-message bot-message'><strong>MediSlot Bot:</strong> {html}</div>";
        }

        private void AppendUser(string text)
        {
            Session["ChatHtml"] += $"<div class='chat-message user-message'><strong>You:</strong> {HttpUtility.HtmlEncode(text)}</div>";
        }
    }
}