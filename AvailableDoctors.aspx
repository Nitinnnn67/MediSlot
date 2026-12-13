<%@ Page Title="MediSlot — Today's Doctors" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AvailableDoctors.aspx.cs" Inherits="MediSlot.AvailableDoctors" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-wrap { max-width: 1120px; margin: 30px auto; padding: 0 18px; }
        .page-header { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 24px; }
        .page-header h2 { margin: 0; color: #0f172a; font-size: 24px; font-weight: 800; }
        .live-badge { background: #eff6ff; border: 1px solid #bfdbfe; color: #1d4ed8; padding: 7px 14px; border-radius: 20px; font-weight: 700; font-size: 13.5px; }

        .doc-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
        .doc-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 24px; box-shadow: 0 3px 10px rgba(0,0,0,0.04); border-top: 4px solid #0077e6; display: flex; flex-direction: column; justify-content: space-between; }
        .doc-card.expired { border-top-color: #94a3b8; opacity: 0.85; background: #f8fafc; }
        .doc-name { font-size: 19px; font-weight: 700; color: #0f172a; margin: 0 0 6px 0; }
        .doc-spec { color: #0284c7; font-weight: 600; font-size: 14px; margin-bottom: 14px; }
        .doc-meta { font-size: 13.5px; color: #475569; margin-bottom: 18px; line-height: 1.75; }
        .badge-open { display: inline-block; background: #dcfce7; color: #166534; padding: 4px 10px; border-radius: 12px; font-weight: 700; font-size: 12px; }
        .badge-closed { display: inline-block; background: #fee2e2; color: #991b1b; padding: 4px 10px; border-radius: 12px; font-weight: 700; font-size: 12px; }
        .btn-book { display: block; text-align: center; background: #0077e6; color: #ffffff; text-decoration: none; padding: 11px; border-radius: 8px; font-weight: 600; font-size: 14px; }
        .btn-book:hover { background: #005bb5; }
        .btn-disabled { display: block; text-align: center; background: #cbd5e1; color: #475569; padding: 11px; border-radius: 8px; font-weight: 600; font-size: 14px; cursor: not-allowed; }
        .empty-box { background: #ffffff; padding: 40px 20px; text-align: center; border-radius: 12px; border: 1px solid #e2e8f0; color: #64748b; }

        @media (max-width: 960px) { .doc-grid { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 600px) {
            .doc-grid { grid-template-columns: 1fr; }
            .page-header h2 { font-size: 20px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-wrap">
        <div class="page-header">
            <h2><svg class="icon" aria-hidden="true"><use href="#icon-stethoscope"></use></svg> MediSlot — Today's Doctors (<%: DateTime.Today.ToString("dd MMM yyyy") %>)</h2>
            <div class="live-badge"><svg class="icon" aria-hidden="true"><use href="#icon-clock"></use></svg> Live Time: <%: DateTime.Now.ToString("hh:mm tt") %></div>
        </div>

        <asp:Repeater ID="rptDoctors" runat="server">
            <HeaderTemplate>
                <div class="doc-grid">
            </HeaderTemplate>
            <ItemTemplate>
                <div class='<%# Convert.ToInt32(Eval("RemainingFutureSlots")) > 0 ? "doc-card" : "doc-card expired" %>'>
                    <div>
                        <h3 class="doc-name">Dr. <%# Eval("DoctorName") %></h3>
                        <div class="doc-spec"><%# Eval("Specialty") %></div>
                        <div class="doc-meta">
                            <strong>Shift Timing:</strong> <%# Eval("WindowText") %><br />
                            <strong>Availability:</strong>
                            <span class='<%# Convert.ToInt32(Eval("RemainingFutureSlots")) > 0 ? "badge-open" : "badge-closed" %>'>
                                <%# Convert.ToInt32(Eval("RemainingFutureSlots")) > 0 
                                    ? Eval("RemainingFutureSlots") + " Upcoming 10-Min Slots Open" 
                                    : Eval("ClosedReason") %>
                            </span>
                        </div>
                    </div>

                    <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("RemainingFutureSlots")) > 0 %>'>
                        <a href="BookingBot.aspx" class="btn-book">Book 10-Min Slot &rarr;</a>
                    </asp:PlaceHolder>
                    <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("RemainingFutureSlots")) <= 0 %>'>
                        <span class="btn-disabled">Doctor Not Available Now</span>
                    </asp:PlaceHolder>
                </div>
            </ItemTemplate>
            <FooterTemplate>
                </div>
            </FooterTemplate>
        </asp:Repeater>

        <asp:Panel ID="pnlNoDoctors" runat="server" Visible="false" CssClass="empty-box">
            <h3>No doctors scheduled for today at this clinic.</h3>
            <p>Please select another clinic from the top dropdown or check back later.</p>
        </asp:Panel>
    </div>
</asp:Content>