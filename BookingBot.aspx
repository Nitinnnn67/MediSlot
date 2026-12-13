<%@ Page Title="MediSlot — Appointment Chatbot" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="BookingBot.aspx.cs" Inherits="MediSlot.BookingBot" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .chat-wrapper { max-width: 780px; margin: 26px auto; padding: 0 16px; }
        .chat-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; box-shadow: 0 8px 24px rgba(15,23,42,0.06); overflow: hidden; }
        .chat-card-header { background: linear-gradient(135deg, #0f172a, #0077e6); color: white; padding: 16px 22px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px; }
        .chat-card-header h4 { margin: 0; font-size: 18px; font-weight: 700; }
        .chat-card-body { padding: 20px; }

        #chat-container {
            height: 410px;
            overflow-y: auto;
            border: 1px solid #e2e8f0;
            padding: 16px;
            margin-bottom: 14px;
            border-radius: 10px;
            background-color: #f8fafc;
            display: flex;
            flex-direction: column;
        }
        .chat-message { padding: 11px 15px; border-radius: 12px; margin-bottom: 10px; max-width: 84%; word-wrap: break-word; line-height: 1.5; font-size: 14.5px; }
        .bot-message { background-color: #e0f2fe; border: 1px solid #bae6fd; color: #0c4a6e; align-self: flex-start; border-bottom-left-radius: 2px; }
        .user-message { background-color: #0077e6; color: #ffffff; align-self: flex-end; text-align: right; border-bottom-right-radius: 2px; }
        .success-message { background-color: #dcfce7; border: 1px solid #86efac; color: #166534; align-self: flex-start; width: 94%; max-width: 94%; }

        .quick-choices { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }
        .choice-btn { background: #ffffff; border: 1.5px solid #0077e6; color: #0077e6; padding: 9px 14px; border-radius: 20px; font-weight: 600; font-size: 13.5px; cursor: pointer; transition: all 0.15s; }
        .choice-btn:hover { background: #0077e6; color: #ffffff; }
        .start-btn { background: #16a34a; color: white; border: none; padding: 13px 26px; border-radius: 25px; font-size: 15px; font-weight: 700; cursor: pointer; box-shadow: 0 3px 10px rgba(22,163,74,0.3); }
        .start-btn:hover { background: #15803d; }

        .input-row { display: flex; gap: 8px; }
        .chat-input { flex: 1; padding: 11px 14px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 14.5px; }
        .chat-input:focus { outline: none; border-color: #0077e6; box-shadow: 0 0 0 3px rgba(0,119,230,0.12); }
        .btn-send { background: #0077e6; color: white; border: none; padding: 11px 22px; border-radius: 8px; font-weight: 600; cursor: pointer; }
        .btn-home { background: #64748b; color: white; text-decoration: none; padding: 8px 14px; border-radius: 7px; font-size: 13.5px; display: inline-block; font-weight: 600; }
        .btn-restart { background: #f59e0b; color: #ffffff; border: none; padding: 8px 14px; border-radius: 7px; font-size: 13.5px; font-weight: 600; cursor: pointer; margin-left: 6px; }

        @media (max-width: 600px) {
            .chat-wrapper { margin: 14px auto; padding: 0 10px; }
            .chat-card-body { padding: 14px; }
            #chat-container { height: 350px; padding: 12px; }
            .chat-message { max-width: 92%; font-size: 14px; }
            .choice-btn { width: 100%; text-align: left; border-radius: 10px; }
            .input-row { flex-direction: column; }
            .btn-send { width: 100%; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="chat-wrapper">
        <div class="chat-card">
            <div class="chat-card-header">
                <h4><svg class="icon" aria-hidden="true"><use href="#icon-bot"></use></svg> MediSlot Appointment Assistant</h4>
                <span style="font-size:13px;"><%: DateTime.Today.ToString("dd MMM yyyy") %> &bull; <%: DateTime.Now.ToString("hh:mm tt") %></span>
            </div>

            <div class="chat-card-body">
                <asp:UpdatePanel ID="upChat" runat="server">
                    <ContentTemplate>
                        <div id="chat-container">
                            <asp:Literal ID="litChatHistory" runat="server" />
                        </div>

                        <asp:Panel ID="pnlStartBtn" runat="server" style="text-align:center; margin-bottom:14px;">
                            <span class="icon-button-wrap"><svg class="icon" aria-hidden="true"><use href="#icon-play"></use></svg><asp:Button ID="btnStartChat" runat="server" Text="Start Appointment Booking" CssClass="start-btn" OnClick="btnStartChat_Click" /></span>
                        </asp:Panel>

                        <asp:Panel ID="pnlDoctorButtons" runat="server" Visible="false" CssClass="quick-choices">
                            <asp:Repeater ID="rptDoctorChoices" runat="server" OnItemCommand="rptDoctorChoices_ItemCommand">
                                <ItemTemplate>
                                    <asp:Button ID="btnDocChoice" runat="server" CssClass="choice-btn"
                                        CommandName="PickDoctor" CommandArgument='<%# Eval("DoctorID") + "|" + Eval("DoctorName") %>'
                                        Text='<%# "Dr. " + Eval("DoctorName") + " (" + Eval("Specialty") + ") • " + Eval("WindowText") %>' />
                                </ItemTemplate>
                            </asp:Repeater>
                        </asp:Panel>

                        <asp:Panel ID="pnlSlotButtons" runat="server" Visible="false" CssClass="quick-choices">
                            <asp:Repeater ID="rptSlotChoices" runat="server" OnItemCommand="rptSlotChoices_ItemCommand">
                                <ItemTemplate>
                                    <span class="icon-button-wrap"><svg class="icon" aria-hidden="true"><use href="#icon-clock"></use></svg><asp:Button ID="btnSlotChoice" runat="server" CssClass="choice-btn"
                                        CommandName="PickSlot" CommandArgument='<%# Container.DataItem %>'
                                        Text='<%# Container.DataItem %>' /></span>
                                </ItemTemplate>
                            </asp:Repeater>
                        </asp:Panel>

                        <asp:Panel ID="pnlTextInput" runat="server" Visible="false" DefaultButton="btnSend" CssClass="input-row">
                            <asp:TextBox ID="txtUserInput" runat="server" CssClass="chat-input" placeholder="Type your response..." autocomplete="off" />
                            <asp:Button ID="btnSend" runat="server" Text="Send" CssClass="btn-send" OnClick="btnSend_Click" />
                        </asp:Panel>

                        <div style="margin-top: 16px; border-top: 1px solid #f1f5f9; padding-top: 12px; display:flex; flex-wrap:wrap; gap:8px;">
                            <a href="Default.aspx" class="btn-home">&larr; Back to Home</a>
                            <span class="icon-button-wrap"><svg class="icon" aria-hidden="true"><use href="#icon-rotate"></use></svg><asp:Button ID="btnRestart" runat="server" Text="Start Over" CssClass="btn-restart" OnClick="btnRestart_Click" /></span>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        function scrollChat() {
            var box = document.getElementById('chat-container');
            if (box) { box.scrollTop = box.scrollHeight; }
            var inp = document.getElementById('<%= txtUserInput.ClientID %>');
            if (inp) { inp.focus(); }
        }
        window.onload = scrollChat;
        if (typeof Sys !== 'undefined') {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(scrollChat);
        }
    </script>
</asp:Content>