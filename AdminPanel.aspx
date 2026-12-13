<%@ Page Title="MediSlot — Clinic Admin Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AdminPanel.aspx.cs" Inherits="MediSlot.AdminPanel" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .dash-wrap { max-width: 1240px; margin: 22px auto; padding: 0 18px; width: 100%; }
        .dash-header { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 20px; }
        .dash-title { margin: 0; font-size: 24px; color: #0f172a; font-weight: 800; }
        .dash-sub { color: #64748b; font-size: 13.5px; margin-top: 3px; }
        .live-clock-pill { background: #eff6ff; border: 1px solid #bfdbfe; color: #1d4ed8; padding: 7px 14px; border-radius: 20px; font-weight: 700; font-size: 13px; white-space: nowrap; }

        /* Responsive KPI Summary Cards (4 cols Desktop -> 2 cols Tablet -> 1 col Small Mobile) */
        .kpi-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 24px; }
        .kpi-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 18px 20px; box-shadow: 0 2px 6px rgba(15, 23, 42, 0.04); border-left: 4px solid #0077e6; }
        .kpi-card.green { border-left-color: #16a34a; }
        .kpi-card.amber { border-left-color: #f59e0b; }
        .kpi-card.purple { border-left-color: #7c3aed; }
        .kpi-label { font-size: 12px; font-weight: 700; color: #64748b; text-transform: uppercase; letter-spacing: 0.5px; }
        .kpi-val { font-size: 28px; font-weight: 800; color: #0f172a; margin-top: 6px; }

        /* Separated Responsive Section Tabs */
        .tab-bar { display: flex; gap: 10px; border-bottom: 2px solid #e2e8f0; padding-bottom: 12px; margin-bottom: 24px; flex-wrap: wrap; }
        .tab-btn { background: #ffffff; border: 1px solid #cbd5e1; color: #334155; padding: 11px 18px; border-radius: 8px; font-weight: 600; font-size: 14px; cursor: pointer; transition: all 0.15s; text-align: center; }
        .tab-btn:hover { background: #f8fafc; border-color: #94a3b8; }
        .tab-btn.active { background: #0077e6; color: #ffffff; border-color: #0077e6; box-shadow: 0 3px 8px rgba(0, 119, 230, 0.25); }

        /* Responsive Two-Column Split Layout */
        .split-layout { display: grid; grid-template-columns: 380px minmax(0, 1fr); gap: 22px; align-items: start; }

        .card { background: #ffffff; padding: 22px; border-radius: 12px; box-shadow: 0 2px 10px rgba(15, 23, 42, 0.04); border: 1px solid #e2e8f0; width: 100%; overflow: hidden; }
        .card h3 { margin: 0 0 16px 0; font-size: 17px; color: #0f172a; border-bottom: 1px solid #f1f5f9; padding-bottom: 10px; line-height: 1.4; }

        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: #334155; }
        .form-control { width: 100%; padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 7px; font-size: 14px; background: #fff; color: #0f172a; }
        .form-control:focus { outline: none; border-color: #0077e6; box-shadow: 0 0 0 3px rgba(0, 119, 230, 0.12); }

        /* Responsive ASP.NET Calendar Wrapper */
        .cal-wrap { width: 100%; overflow-x: auto; border: 1px solid #e2e8f0; border-radius: 8px; padding: 6px; background: #f8fafc; }
        .cal-wrap table { width: 100% !important; border-collapse: collapse; }
        .cal-wrap td, .cal-wrap th { padding: 5px 3px !important; text-align: center; }

        /* 12-Hour AM/PM Time Picker Row */
        .time-picker-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
        .time-box { background: #f8fafc; border: 1px solid #e2e8f0; padding: 12px; border-radius: 8px; margin-bottom: 12px; }

        .btn { border: none; padding: 9px 14px; border-radius: 7px; font-weight: 600; font-size: 13px; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; gap: 5px; text-decoration: none; transition: 0.15s; white-space: nowrap; }
        .btn-primary { background: #0077e6; color: #ffffff; }
        .btn-primary:hover { background: #005bb5; }
        .btn-success { background: #16a34a; color: #ffffff; }
        .btn-success:hover { background: #15803d; }
        .btn-pdf { background: #7c3aed; color: #ffffff; padding: 7px 11px; font-size: 12.5px; }
        .btn-pdf:hover { background: #6d28d9; }
        .btn-danger { background: #fee2e2; color: #dc2626; padding: 7px 10px; font-size: 12.5px; }
        .btn-danger:hover { background: #fecaca; }
        .btn-toggle { background: #e0f2fe; color: #0369a1; padding: 7px 10px; font-size: 12.5px; }
        .btn-gray { background: #64748b; color: #ffffff; }

        .action-group { display: flex; gap: 6px; flex-wrap: wrap; align-items: center; }

        .badge-avail { background: #dcfce7; color: #166534; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 700; white-space: nowrap; display: inline-block; }
        .badge-unavail { background: #fee2e2; color: #991b1b; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 700; white-space: nowrap; display: inline-block; }
        .badge-time { background: #eff6ff; color: #1d4ed8; padding: 4px 9px; border-radius: 6px; font-weight: 600; font-size: 12.5px; white-space: nowrap; display: inline-block; }

        .doc-link { color: #0077e6; font-weight: 700; text-decoration: none; font-size: 14.5px; }
        .doc-link:hover { text-decoration: underline; }

        /* Structured Medical Prescription Pad */
        .rx-panel { background: #f8fafc; border: 2px solid #0284c7; border-radius: 12px; padding: 20px; margin-bottom: 24px; box-shadow: 0 4px 16px rgba(2, 132, 199, 0.08); }
        .rx-header-bar { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; background: #e0f2fe; padding: 12px 16px; border-radius: 8px; margin-bottom: 16px; color: #0c4a6e; font-size: 13.5px; }
        .med-builder-grid { display: grid; grid-template-columns: 2fr 1.2fr 1fr 1.2fr auto; gap: 10px; align-items: end; background: #ffffff; padding: 14px; border: 1px solid #cbd5e1; border-radius: 8px; margin-bottom: 14px; }

        .patient-filter-bar { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 16px; }
        .filter-controls { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }

        .err { display: block; color: #dc2626; font-size: 12px; font-weight: 600; margin-top: 4px; }
        .status-banner { display: block; margin-top: 10px; font-size: 13.5px; font-weight: 600; }

        /* Touch-Friendly Horizontal Scroll Wrapper for Tables */
        .table-wrap { width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; border: 1px solid #e2e8f0; border-radius: 8px; }
        .grid-table { width: 100%; border-collapse: collapse; font-size: 13.5px; min-width: 680px; }
        .grid-table th { background: #0f172a; color: #ffffff; text-align: left; padding: 11px 12px; white-space: nowrap; }
        .grid-table td { padding: 11px 12px; border-bottom: 1px solid #e2e8f0; vertical-align: middle; }
        .grid-table tr:last-child td { border-bottom: none; }
        .grid-table tr:hover { background: #f8fafc; }

        /* ========================================================= */
        /* RESPONSIVE BREAKPOINTS: TABLET (<= 1024px) & MOBILE (<= 640px) */
        /* ========================================================= */
        @media (max-width: 1024px) {
            .kpi-grid { grid-template-columns: repeat(2, 1fr); }
            .split-layout { grid-template-columns: 1fr; }
            .med-builder-grid { grid-template-columns: repeat(2, 1fr); }
            .med-builder-grid > div:first-child { grid-column: 1 / -1; }
            .med-builder-grid > div:last-child { grid-column: 1 / -1; }
            .med-builder-grid .btn { width: 100%; }
        }

        @media (max-width: 640px) {
            .dash-wrap { margin: 14px auto; padding: 0 12px; }
            .dash-title { font-size: 20px; }
            .kpi-grid { grid-template-columns: repeat(2, 1fr); gap: 10px; }
            .kpi-card { padding: 14px; }
            .kpi-val { font-size: 22px; }

            .tab-bar { flex-direction: column; gap: 8px; }
            .tab-btn { width: 100%; padding: 12px; font-size: 13.5px; }

            .card { padding: 16px 14px; }
            .rx-panel { padding: 15px 12px; }
            .med-builder-grid { grid-template-columns: 1fr; }

            .filter-controls { width: 100%; }
            .filter-controls .form-control { width: 100% !important; flex: 1; }
            .filter-controls .btn { width: 100%; }
        }

        @media (max-width: 380px) {
            .kpi-grid { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="dash-wrap">
        <div class="dash-header">
            <div>
                <h2 class="dash-title"><svg class="icon" aria-hidden="true"><use href="#icon-settings"></use></svg> MediSlot Admin &amp; Doctor Dashboard</h2>
                <div class="dash-sub">Manage doctors, availability, 12-hour AM/PM schedules, digital prescriptions &amp; PDF reports</div>
            </div>
            <div class="live-clock-pill"><svg class="icon" aria-hidden="true"><use href="#icon-clock"></use></svg> <%: DateTime.Today.ToString("dd MMM yyyy") %> &bull; <%: DateTime.Now.ToString("hh:mm tt") %></div>
        </div>

        <!-- Top KPI Summary Cards -->
        <div class="kpi-grid">
            <div class="kpi-card">
                <div class="kpi-label">Total Doctors</div>
                <div class="kpi-val"><asp:Label ID="lblTotalDoctors" runat="server" Text="0" /></div>
            </div>
            <div class="kpi-card green">
                <div class="kpi-label">Available Doctors</div>
                <div class="kpi-val"><asp:Label ID="lblAvailDoctors" runat="server" Text="0" /></div>
            </div>
            <div class="kpi-card purple">
                <div class="kpi-label">Total Appointments</div>
                <div class="kpi-val"><asp:Label ID="lblTotalAppointments" runat="server" Text="0" /></div>
            </div>
            <div class="kpi-card amber">
                <div class="kpi-label">Pending Prescriptions</div>
                <div class="kpi-val"><asp:Label ID="lblPendingRx" runat="server" Text="0" /></div>
            </div>
        </div>

        <!-- Separated Navigation Tabs -->
        <div class="tab-bar">
            <asp:Button ID="btnTabDoctors" runat="server" Text="1. Doctors &amp; Availability" CssClass="tab-btn active" CausesValidation="false" OnClick="btnTabDoctors_Click" />
            <asp:Button ID="btnTabSchedules" runat="server" Text="2. Doctor Schedules (12-Hr AM/PM)" CssClass="tab-btn" CausesValidation="false" OnClick="btnTabSchedules_Click" />
            <asp:Button ID="btnTabPatients" runat="server" Text="3. Patients, Prescriptions &amp; PDF" CssClass="tab-btn" CausesValidation="false" OnClick="btnTabPatients_Click" />
        </div>

        <!-- ========================================================= -->
        <!-- SECTION 1: DOCTORS MANAGEMENT                             -->
        <!-- ========================================================= -->
        <asp:Panel ID="pnlTabDoctors" runat="server" Visible="true">
            <div class="split-layout">
                <div class="card">
                    <h3>+ Add New Doctor</h3>
                    <div class="form-group">
                        <label>Doctor Full Name</label>
                        <asp:TextBox ID="txtDocName" runat="server" CssClass="form-control" placeholder="e.g., Neha Kulkarni" MaxLength="80" />
                        <asp:RequiredFieldValidator ID="rfvDoc" runat="server" ControlToValidate="txtDocName"
                            ErrorMessage="* Doctor name is required." CssClass="err" Display="Dynamic" ValidationGroup="DocGroup" />
                        <asp:RegularExpressionValidator ID="revDoc" runat="server" ControlToValidate="txtDocName"
                            ValidationExpression="^[a-zA-Z\s.]{2,80}$"
                            ErrorMessage="* Enter letters and spaces only (2–80 characters)." CssClass="err" Display="Dynamic" ValidationGroup="DocGroup" />
                    </div>
                    <div class="form-group">
                        <label>Medical Specialty</label>
                        <asp:TextBox ID="txtSpecialty" runat="server" CssClass="form-control" placeholder="e.g., Dermatologist" MaxLength="80" />
                        <asp:RequiredFieldValidator ID="rfvSpec" runat="server" ControlToValidate="txtSpecialty"
                            ErrorMessage="* Specialty is required." CssClass="err" Display="Dynamic" ValidationGroup="DocGroup" />
                        <asp:RegularExpressionValidator ID="revSpec" runat="server" ControlToValidate="txtSpecialty"
                            ValidationExpression="^[a-zA-Z\s&/-]{2,80}$"
                            ErrorMessage="* Enter a valid medical specialty." CssClass="err" Display="Dynamic" ValidationGroup="DocGroup" />
                    </div>
                    <asp:Button ID="btnAddDoctor" runat="server" Text="Add Doctor to Clinic" CssClass="btn btn-primary" style="width:100%;" OnClick="btnAddDoctor_Click" ValidationGroup="DocGroup" />
                    <asp:Label ID="lblDocMsg" runat="server" CssClass="status-banner" ForeColor="#16a34a" />
                </div>

                <div class="card">
                    <h3>Clinic Doctors <span style="font-size:12.5px; font-weight:normal; color:#64748b;">(Tap a doctor's name to view their patients &amp; write prescriptions)</span></h3>
                    <div class="table-wrap">
                        <asp:GridView ID="gvDoctors" runat="server" AutoGenerateColumns="False" DataKeyNames="DoctorID" CssClass="grid-table" GridLines="None"
                            OnRowCommand="gvDoctors_RowCommand" OnRowDeleting="gvDoctors_RowDeleting" EmptyDataText="No doctors added for this clinic yet.">
                            <Columns>
                                <asp:TemplateField HeaderText="Doctor Name (Click to Open)">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkSelectDoctor" runat="server" CssClass="doc-link" CausesValidation="false"
                                            CommandName="ViewDoctorPatients"
                                            CommandArgument='<%# Eval("DoctorID") + "|" + Eval("DoctorName") %>'>
                                            Dr. <%# Eval("DoctorName") %> &rarr;
                                        </asp:LinkButton>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:BoundField DataField="Specialty" HeaderText="Specialty" />

                                <asp:TemplateField HeaderText="Visibility Status">
                                    <ItemTemplate>
                                        <span class='<%# Convert.ToBoolean(Eval("IsActive")) ? "badge-avail" : "badge-unavail" %>'>
                                            <%# Convert.ToBoolean(Eval("IsActive")) ? "Available" : "Unavailable" %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Actions">
                                    <ItemTemplate>
                                        <div class="action-group">
                                            <asp:Button ID="btnToggle" runat="server" Text="Toggle Status" CssClass="btn btn-toggle" CausesValidation="false"
                                                CommandName="ToggleActive" CommandArgument='<%# Eval("DoctorID") %>' />
                                            <asp:Button ID="btnDeleteDoc" runat="server" Text="Remove" CssClass="btn btn-danger" CausesValidation="false"
                                                CommandName="Delete" OnClientClick="return confirm('Remove this doctor and all their schedules/appointments?');" />
                                        </div>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </asp:Panel>

        <!-- ========================================================= -->
        <!-- SECTION 2: 12-HOUR AM/PM DOCTOR SCHEDULES                 -->
        <!-- ========================================================= -->
        <asp:Panel ID="pnlTabSchedules" runat="server" Visible="false">
            <div class="split-layout">
                <div class="card">
                    <h3>+ Create 12-Hour Schedule</h3>
                    <div class="form-group">
                        <label>Select Doctor</label>
                        <asp:DropDownList ID="ddlDoctors" runat="server" CssClass="form-control" />
                    </div>
                    <div class="form-group">
                        <label>Select Date</label>
                        <div class="cal-wrap">
                            <asp:Calendar ID="calSchedDate" runat="server" Font-Size="8.5pt" Width="100%" />
                        </div>
                    </div>

                    <div class="time-box">
                        <label style="display:block; font-weight:700; font-size:13px; color:#0f172a; margin-bottom:6px;">Start Time (12-Hour AM / PM)</label>
                        <div class="time-picker-row">
                            <asp:DropDownList ID="ddlStartHour" runat="server" CssClass="form-control">
                                <asp:ListItem Text="01" Value="1" /><asp:ListItem Text="02" Value="2" /><asp:ListItem Text="03" Value="3" />
                                <asp:ListItem Text="04" Value="4" /><asp:ListItem Text="05" Value="5" /><asp:ListItem Text="06" Value="6" />
                                <asp:ListItem Text="07" Value="7" /><asp:ListItem Text="08" Value="8" /><asp:ListItem Text="09" Value="9" />
                                <asp:ListItem Text="10" Value="10" Selected="True" /><asp:ListItem Text="11" Value="11" /><asp:ListItem Text="12" Value="12" />
                            </asp:DropDownList>

                            <asp:DropDownList ID="ddlStartMin" runat="server" CssClass="form-control">
                                <asp:ListItem Text="00" Value="0" Selected="True" /><asp:ListItem Text="10" Value="10" />
                                <asp:ListItem Text="20" Value="20" /><asp:ListItem Text="30" Value="30" />
                                <asp:ListItem Text="40" Value="40" /><asp:ListItem Text="50" Value="50" />
                            </asp:DropDownList>

                            <asp:DropDownList ID="ddlStartAmPm" runat="server" CssClass="form-control">
                                <asp:ListItem Text="AM" Value="AM" Selected="True" />
                                <asp:ListItem Text="PM" Value="PM" />
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="time-box">
                        <label style="display:block; font-weight:700; font-size:13px; color:#0f172a; margin-bottom:6px;">End Time (12-Hour AM / PM)</label>
                        <div class="time-picker-row">
                            <asp:DropDownList ID="ddlEndHour" runat="server" CssClass="form-control">
                                <asp:ListItem Text="01" Value="1" /><asp:ListItem Text="02" Value="2" /><asp:ListItem Text="03" Value="3" />
                                <asp:ListItem Text="04" Value="4" /><asp:ListItem Text="05" Value="5" /><asp:ListItem Text="06" Value="6" />
                                <asp:ListItem Text="07" Value="7" /><asp:ListItem Text="08" Value="8" /><asp:ListItem Text="09" Value="9" />
                                <asp:ListItem Text="10" Value="10" /><asp:ListItem Text="11" Value="11" /><asp:ListItem Text="12" Value="12" Selected="True" />
                            </asp:DropDownList>

                            <asp:DropDownList ID="ddlEndMin" runat="server" CssClass="form-control">
                                <asp:ListItem Text="00" Value="0" Selected="True" /><asp:ListItem Text="10" Value="10" />
                                <asp:ListItem Text="20" Value="20" /><asp:ListItem Text="30" Value="30" />
                                <asp:ListItem Text="40" Value="40" /><asp:ListItem Text="50" Value="50" />
                            </asp:DropDownList>

                            <asp:DropDownList ID="ddlEndAmPm" runat="server" CssClass="form-control">
                                <asp:ListItem Text="AM" Value="AM" />
                                <asp:ListItem Text="PM" Value="PM" Selected="True" />
                            </asp:DropDownList>
                        </div>
                    </div>

                    <asp:Button ID="btnAddSchedule" runat="server" Text="Save 12-Hour Schedule" CssClass="btn btn-primary" style="width:100%;" CausesValidation="false" OnClick="btnAddSchedule_Click" />
                    <asp:Label ID="lblSchedMsg" runat="server" CssClass="status-banner" />
                </div>

                <div class="card">
                    <h3>Doctor Schedules (12-Hour AM/PM Format)</h3>
                    <div class="table-wrap">
                        <asp:GridView ID="gvSchedules" runat="server" AutoGenerateColumns="False" DataKeyNames="ScheduleID" CssClass="grid-table" GridLines="None"
                            OnRowDeleting="gvSchedules_RowDeleting" EmptyDataText="No schedules created yet.">
                            <HeaderStyle BackColor="#0284c7" ForeColor="White" />
                            <Columns>
                                <asp:BoundField DataField="DoctorName" HeaderText="Doctor" />
                                <asp:BoundField DataField="AvailableDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                                <asp:TemplateField HeaderText="Start Time">
                                    <ItemTemplate>
                                        <span class="badge-time"><%# Format12Hour(Eval("StartTime")) %></span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="End Time">
                                    <ItemTemplate>
                                        <span class="badge-time"><%# Format12Hour(Eval("EndTime")) %></span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="10-Min Slots">
                                    <ItemTemplate>
                                        <%# CalculateSlotCount(Eval("StartTime"), Eval("EndTime")) %> Slots
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="Action">
                                    <ItemTemplate>
                                        <asp:Button ID="btnDelSched" runat="server" Text="Delete" CssClass="btn btn-danger" CausesValidation="false"
                                            CommandName="Delete" OnClientClick="return confirm('Delete this schedule?');" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </asp:Panel>

        <!-- ========================================================= -->
        <!-- SECTION 3: PATIENTS, STRUCTURED PRESCRIPTION & PDF EXPORT -->
        <!-- ========================================================= -->
        <asp:Panel ID="pnlTabPatients" runat="server" Visible="false">

            <asp:Panel ID="pnlPrescription" runat="server" Visible="false" CssClass="rx-panel">
                <h3 style="margin-top:0; color:#0c4a6e;"><svg class="icon" aria-hidden="true"><use href="#icon-file-medical"></use></svg> Digital Medical Prescription Pad (Rx)</h3>
                <asp:HiddenField ID="hfRxAppointmentID" runat="server" />

                <div class="rx-header-bar">
                    <span><strong>Doctor:</strong> <asp:Label ID="lblRxDoctor" runat="server" /></span>
                    <span><strong>Patient:</strong> <asp:Label ID="lblRxPatient" runat="server" /></span>
                    <span><strong>Date &amp; Slot:</strong> <asp:Label ID="lblRxDate" runat="server" /></span>
                </div>

                <div class="form-group">
                    <label>Clinical Diagnosis / Symptoms:</label>
                    <asp:TextBox ID="txtDiagnosis" runat="server" CssClass="form-control" placeholder="e.g., Acute Viral Fever & Throat Irritation" MaxLength="200" />
                </div>

                <label style="display:block; font-weight:600; font-size:13px; margin-bottom:6px; color:#334155;">Quick Add Medicine to Prescription:</label>
                <div class="med-builder-grid">
                    <div>
                        <label style="font-size:11.5px; color:#64748b;">Medicine Name &amp; Strength</label>
                        <asp:TextBox ID="txtMedName" runat="server" CssClass="form-control" placeholder="e.g., Tab. Paracetamol 650mg" />
                    </div>
                    <div>
                        <label style="font-size:11.5px; color:#64748b;">Dosage (M-A-N)</label>
                        <asp:DropDownList ID="ddlDosage" runat="server" CssClass="form-control">
                            <asp:ListItem Text="1 - 0 - 1 (Morning & Night)" Value="1-0-1" />
                            <asp:ListItem Text="1 - 1 - 1 (Three times daily)" Value="1-1-1" />
                            <asp:ListItem Text="1 - 0 - 0 (Morning only)" Value="1-0-0" />
                            <asp:ListItem Text="0 - 0 - 1 (Night only)" Value="0-0-1" />
                            <asp:ListItem Text="SOS (When needed)" Value="SOS" />
                        </asp:DropDownList>
                    </div>
                    <div>
                        <label style="font-size:11.5px; color:#64748b;">Duration</label>
                        <asp:DropDownList ID="ddlDuration" runat="server" CssClass="form-control">
                            <asp:ListItem Text="3 Days" Value="3 Days" />
                            <asp:ListItem Text="5 Days" Value="5 Days" />
                            <asp:ListItem Text="7 Days" Value="7 Days" />
                            <asp:ListItem Text="10 Days" Value="10 Days" />
                            <asp:ListItem Text="15 Days" Value="15 Days" />
                        </asp:DropDownList>
                    </div>
                    <div>
                        <label style="font-size:11.5px; color:#64748b;">Meal Instruction</label>
                        <asp:DropDownList ID="ddlTiming" runat="server" CssClass="form-control">
                            <asp:ListItem Text="After Food" Value="After Food" />
                            <asp:ListItem Text="Before Food" Value="Before Food" />
                            <asp:ListItem Text="With Warm Water" Value="With Warm Water" />
                        </asp:DropDownList>
                    </div>
                    <div>
                        <asp:Button ID="btnAddMedicineLine" runat="server" Text="+ Add Med" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnAddMedicineLine_Click" />
                    </div>
                </div>

                <div class="form-group">
                    <label>Complete Prescription List &amp; Doctor Advice (Editable):</label>
                    <asp:TextBox ID="txtPrescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="5"
                        placeholder="Added medicines will appear here, or type directly..." />
                </div>

                <div class="action-group">
                    <span class="icon-button-wrap"><svg class="icon" aria-hidden="true"><use href="#icon-save"></use></svg><asp:Button ID="btnSaveRx" runat="server" Text="Save Prescription" CssClass="btn btn-success" CausesValidation="false" OnClick="btnSaveRx_Click" /></span>
                    <asp:Button ID="btnCancelRx" runat="server" Text="Close Pad" CssClass="btn btn-gray" CausesValidation="false" OnClick="btnCancelRx_Click" />
                </div>
                <asp:Label ID="lblRxMsg" runat="server" CssClass="status-banner" ForeColor="#dc2626" />
            </asp:Panel>

            <div class="card">
                <div class="patient-filter-bar">
                    <h3 style="margin:0; border:none; padding:0;">
                        Patients &amp; Prescriptions — <span style="color:#0077e6;"><asp:Label ID="lblSelectedDoctorHeader" runat="server" Text="All Doctors" /></span>
                    </h3>

                    <div class="filter-controls">
                        <asp:DropDownList ID="ddlFilterDoctor" runat="server" CssClass="form-control" style="width:210px;" AutoPostBack="true"
                            OnSelectedIndexChanged="ddlFilterDoctor_SelectedIndexChanged" />
                        <asp:Button ID="btnResetFilter" runat="server" Text="Show All" CssClass="btn btn-gray" CausesValidation="false" OnClick="btnResetFilter_Click" />
                    </div>
                </div>

                <div class="table-wrap">
                    <asp:GridView ID="gvAppointments" runat="server" AutoGenerateColumns="False" DataKeyNames="AppointmentID" CssClass="grid-table" GridLines="None"
                        OnRowCommand="gvAppointments_RowCommand" OnRowDeleting="gvAppointments_RowDeleting" EmptyDataText="No patient appointments found for this selection.">
                        <HeaderStyle BackColor="#16a34a" ForeColor="White" />
                        <Columns>
                            <asp:BoundField DataField="DoctorName" HeaderText="Doctor" />
                            <asp:BoundField DataField="PatientName" HeaderText="Patient Name" />
                            <asp:BoundField DataField="PatientAge" HeaderText="Age" />
                            <asp:BoundField DataField="PatientPhone" HeaderText="Contact" />
                            <asp:BoundField DataField="AppointmentDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                            <asp:TemplateField HeaderText="10-Min Slot (AM/PM)">
                                <ItemTemplate>
                                    <span class="badge-time"><%# Format12Hour(Eval("SlotTime")) %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Rx Status">
                                <ItemTemplate>
                                    <%# (Eval("Prescription") == DBNull.Value || Eval("Prescription") == null || string.IsNullOrEmpty(Eval("Prescription").ToString())) 
                                        ? "<span style='color:#94a3b8; font-style:italic;'>Pending</span>" 
                                        : "<span style='color:#166534; font-weight:700;'><svg class='icon' aria-hidden='true'><use href='#icon-check'></use></svg> Issued</span>" %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Doctor Actions &amp; PDF">
                                <ItemTemplate>
                                    <div class="action-group" style="flex-wrap:nowrap;">
                                        <span class="icon-button-wrap"><svg class="icon" aria-hidden="true"><use href="#icon-file-medical"></use></svg><asp:Button ID="btnRx" runat="server" Text="Write Rx" CssClass="btn btn-primary" style="padding:7px 10px; font-size:12.5px;" CausesValidation="false"
                                            CommandName="OpenRx" CommandArgument='<%# Eval("AppointmentID") %>' /></span>

                                        <a href='<%# "PrescriptionPdf.aspx?id=" + Eval("AppointmentID") %>' target="_blank" class="btn btn-pdf">
                                            <svg class="icon" aria-hidden="true"><use href="#icon-file"></use></svg> PDF
                                        </a>

                                        <asp:Button ID="btnCancelSlot" runat="server" Text="Cancel" CssClass="btn btn-danger" CausesValidation="false"
                                            CommandName="Delete" OnClientClick="return confirm('Cancel this patient appointment?');" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </asp:Panel>
    </div>
</asp:Content>