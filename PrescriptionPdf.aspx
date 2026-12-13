<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="PrescriptionPdf.aspx.cs" Inherits="MediSlot.PrescriptionPdf" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Medical Prescription PDF — MediSlot</title>
    <style>
        * { box-sizing: border-box; }
        .icon { width: 1em; height: 1em; display: inline-block; vertical-align: -0.125em; fill: none; stroke: currentColor; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
        .icon-sprite { position: absolute; width: 0; height: 0; overflow: hidden; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #e2e8f0; margin: 0; padding: 20px; color: #0f172a; }
        .toolbar { max-width: 820px; margin: 0 auto 16px auto; display: flex; justify-content: space-between; align-items: center; background: #0f172a; color: white; padding: 12px 20px; border-radius: 8px; }
        .btn-print { background: #16a34a; color: white; border: none; padding: 10px 20px; border-radius: 6px; font-weight: 700; font-size: 14px; cursor: pointer; }
        .btn-print:hover { background: #15803d; }

        /* A4 Prescription Sheet */
        .rx-sheet { max-width: 820px; margin: 0 auto; background: #ffffff; padding: 38px 46px; border-radius: 6px; box-shadow: 0 8px 24px rgba(0,0,0,0.12); border-top: 8px solid #0077e6; }
        .clinic-header { display: flex; justify-content: space-between; align-items: flex-start; border-bottom: 2px solid #0077e6; padding-bottom: 16px; margin-bottom: 20px; }
        .clinic-name { font-size: 26px; font-weight: 800; color: #0077e6; margin: 0; }
        .clinic-city { font-size: 13.5px; color: #475569; margin-top: 4px; }
        .doc-info { text-align: right; }
        .doc-name { font-size: 18px; font-weight: 700; color: #0f172a; margin: 0; }
        .doc-spec { font-size: 13.5px; color: #0284c7; font-weight: 600; }

        .patient-box { background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 6px; padding: 14px 18px; display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; font-size: 14px; margin-bottom: 20px; }
        
        .diagnosis-box { background: #eff6ff; border-left: 4px solid #0077e6; padding: 10px 14px; font-size: 14.5px; margin-bottom: 20px; border-radius: 4px; }
        
        .rx-symbol { font-size: 32px; font-weight: 800; color: #0077e6; font-family: Georgia, serif; margin-bottom: 10px; display: flex; align-items: center; gap: 10px; }
        .rx-symbol span { font-family: 'Segoe UI', Arial, sans-serif; font-size: 14px; font-weight: 700; color: #475569; text-transform: uppercase; letter-spacing: 0.5px; }

        /* Medicines Table */
        .med-table { width: 100%; border-collapse: collapse; margin-bottom: 22px; font-size: 14px; }
        .med-table th { background: #0077e6; color: #ffffff; text-align: left; padding: 10px 12px; font-weight: 600; border: 1px solid #0077e6; }
        .med-table td { padding: 10px 12px; border: 1px solid #cbd5e1; vertical-align: top; }
        .med-table tr:nth-child(even) { background: #f8fafc; }

        .notes-box { border: 1px dashed #cbd5e1; border-radius: 6px; padding: 14px 16px; background: #ffffff; font-size: 14px; line-height: 1.7; white-space: pre-wrap; margin-bottom: 20px; }
        .notes-title { font-weight: 700; color: #0f172a; margin-bottom: 6px; font-size: 13.5px; text-transform: uppercase; }

        .rx-footer { margin-top: 45px; display: flex; justify-content: space-between; align-items: flex-end; border-top: 1px solid #e2e8f0; padding-top: 18px; font-size: 13px; color: #64748b; }
        .sig-box { text-align: center; }
        .sig-line { width: 190px; border-top: 1.5px solid #0f172a; margin-bottom: 6px; }

        @media print {
            body { background: #ffffff; padding: 0; }
            .toolbar { display: none !important; }
            .rx-sheet { box-shadow: none; border-radius: 0; max-width: 100%; padding: 18px 26px; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <svg class="icon-sprite" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
            <symbol id="icon-file" viewBox="0 0 24 24"><path d="M6 3h8l5 5v13H6a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2Z" /><path d="M14 3v5h5M8 13h8m-8 4h8" /></symbol>
            <symbol id="icon-download" viewBox="0 0 24 24"><path d="M12 3v12m-5-5 5 5 5-5M4 17v4h16v-4" /></symbol>
            <symbol id="icon-hospital" viewBox="0 0 24 24"><path d="M3 21h18M5 21V5h14v16M9 5V3h6v2M12 8v6M9 11h6M8 17h2m4 0h2" /></symbol>
            <symbol id="icon-file-medical" viewBox="0 0 24 24"><path d="M7 3h7l5 5v13H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2Z" /><path d="M14 3v5h5m-5 4v6m-3-3h6" /></symbol>
        </svg>
        <div class="toolbar">
            <span><svg class="icon" aria-hidden="true"><use href="#icon-file"></use></svg> Digital Medical Prescription Preview</span>
            <button type="button" class="btn-print" onclick="window.print();"><svg class="icon" aria-hidden="true"><use href="#icon-download"></use></svg> Download / Save as PDF</button>
        </div>

        <div class="rx-sheet">
            <div class="clinic-header">
                <div>
                    <h1 class="clinic-name"><svg class="icon" aria-hidden="true"><use href="#icon-hospital"></use></svg> <asp:Label ID="lblClinicName" runat="server" /></h1>
                    <div class="clinic-city"><asp:Label ID="lblClinicCity" runat="server" /> | 10-Minute Smart Healthcare Clinic</div>
                </div>
                <div class="doc-info">
                    <div class="doc-name">Dr. <asp:Label ID="lblDoctorName" runat="server" /></div>
                    <div class="doc-spec"><asp:Label ID="lblSpecialty" runat="server" /></div>
                    <div style="font-size:12.5px; color:#64748b; margin-top:4px;">Rx ID: #<asp:Label ID="lblRxId" runat="server" /></div>
                </div>
            </div>

            <div class="patient-box">
                <div><strong>Patient Name:</strong> <asp:Label ID="lblPatientName" runat="server" /></div>
                <div><strong>Date &amp; Slot:</strong> <asp:Label ID="lblApptDate" runat="server" /></div>
                <div><strong>Age:</strong> <asp:Label ID="lblPatientAge" runat="server" /> Years</div>
                <div><strong>Contact:</strong> <asp:Label ID="lblPatientPhone" runat="server" /></div>
            </div>

            <!-- Clinical Diagnosis Section -->
            <asp:Panel ID="pnlDiagnosis" runat="server" Visible="false" CssClass="diagnosis-box">
                <strong>Clinical Diagnosis:</strong> <asp:Label ID="lblDiagnosis" runat="server" />
            </asp:Panel>

            <!-- Prescribed Medicines Table -->
            <div class="rx-symbol"><svg class="icon" aria-hidden="true"><use href="#icon-file-medical"></use></svg> <span>Prescribed Medicines</span></div>

            <asp:Panel ID="pnlMedTable" runat="server" Visible="false">
                <table class="med-table">
                    <thead>
                        <tr>
                            <th style="width:45px;">#</th>
                            <th>Medicine Name &amp; Strength</th>
                            <th>Dosage (M-A-N)</th>
                            <th>Timing / Instructions</th>
                            <th>Duration</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptMedicines" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td><%# Container.ItemIndex + 1 %></td>
                                    <td><strong><%# Eval("MedicineName") %></strong></td>
                                    <td><%# Eval("Dosage") %></td>
                                    <td><%# Eval("Timing") %></td>
                                    <td><%# Eval("Duration") %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </asp:Panel>

            <!-- Additional Notes / Free-Text Prescription -->
            <asp:Panel ID="pnlExtraNotes" runat="server" Visible="false" CssClass="notes-box">
                <div class="notes-title">Doctor Advice &amp; Instructions:</div>
                <asp:Literal ID="litExtraNotes" runat="server" />
            </asp:Panel>

            <div class="rx-footer">
                <div>
                    Generated electronically via MediSlot Portal.<br />
                    Valid for medical consultation &amp; pharmacy dispensing.
                </div>
                <div class="sig-box">
                    <div class="sig-line"></div>
                    <strong>Dr. <asp:Label ID="lblSignDoctor" runat="server" /></strong><br />
                    Authorized Medical Practitioner
                </div>
            </div>
        </div>
    </form>
</body>
</html>