<%@ Page Title="MediSlot — Admin Sign In" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AdminLogin.aspx.cs" Inherits="MediSlot.AdminLogin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .login-wrap {
            min-height: calc(100vh - 180px);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 28px 16px;
        }
        .login-card {
            width: 100%;
            max-width: 420px;
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 32px 28px;
            box-shadow: 0 10px 28px rgba(15, 23, 42, 0.08);
            border-top: 5px solid #0077e6;
        }
        .login-logo { text-align: center; margin-bottom: 22px; }
        .login-logo h2 { margin: 0 0 6px 0; font-size: 23px; color: #0f172a; font-weight: 800; }
        .login-logo p { margin: 0; font-size: 13.5px; color: #64748b; }

        .form-group { margin-bottom: 16px; }
        .form-group label { display: block; font-size: 13.5px; font-weight: 600; color: #334155; margin-bottom: 6px; }
        .input-wrap { position: relative; display: flex; align-items: center; }
        .form-control {
            width: 100%;
            padding: 11px 13px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 14.5px;
            color: #0f172a;
            background: #f8fafc;
            transition: 0.15s;
        }
        .form-control:focus {
            outline: none;
            border-color: #0077e6;
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(0, 119, 230, 0.12);
        }
        .toggle-pwd {
            position: absolute;
            right: 10px;
            background: none;
            border: none;
            color: #64748b;
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
            padding: 4px 6px;
        }
        .toggle-pwd:hover { color: #0077e6; }

        .field-err { display: block; color: #dc2626; font-size: 12.5px; font-weight: 600; margin-top: 5px; }
        .alert-box {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            padding: 11px 14px;
            border-radius: 8px;
            font-size: 13.5px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        .btn-login {
            width: 100%;
            background: #0077e6;
            color: #ffffff;
            border: none;
            padding: 12px;
            border-radius: 8px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 6px;
            transition: 0.15s;
        }
        .btn-login:hover { background: #005bb5; }
        .back-link { display: block; text-align: center; margin-top: 18px; font-size: 13.5px; color: #64748b; text-decoration: none; font-weight: 600; }
        .back-link:hover { color: #0077e6; }

        @media (max-width: 480px) {
            .login-card { padding: 24px 18px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="login-wrap">
        <div class="login-card">
            <div class="login-logo">
                <h2><svg class="icon" aria-hidden="true"><use href="#icon-lock"></use></svg> MediSlot Admin Sign In</h2>
                <p>Authorized Clinic Staff &amp; Doctors Only</p>
            </div>

            <asp:Panel ID="pnlLoginError" runat="server" Visible="false" CssClass="alert-box">
                <asp:Label ID="lblError" runat="server" />
            </asp:Panel>

            <div class="form-group">
                <label for="<%= txtUsername.ClientID %>">Username</label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter your username" autocomplete="username" MaxLength="50" />
                <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtUsername"
                    ErrorMessage="* Username is required." CssClass="field-err" Display="Dynamic" ValidationGroup="LoginGroup" />
                <asp:RegularExpressionValidator ID="revUser" runat="server" ControlToValidate="txtUsername"
                    ValidationExpression="^[a-zA-Z0-9._@-]{3,50}$"
                    ErrorMessage="* Enter a valid username (3–50 characters, no spaces)." CssClass="field-err" Display="Dynamic" ValidationGroup="LoginGroup" />
            </div>

            <div class="form-group">
                <label for="<%= txtPassword.ClientID %>">Password</label>
                <div class="input-wrap">
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter your password" autocomplete="current-password" MaxLength="64" style="padding-right:55px;" />
                    <button type="button" class="toggle-pwd" onclick="togglePwd(this)">Show</button>
                </div>
                <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPassword"
                    ErrorMessage="* Password is required." CssClass="field-err" Display="Dynamic" ValidationGroup="LoginGroup" />
                <asp:RegularExpressionValidator ID="revPass" runat="server" ControlToValidate="txtPassword"
                    ValidationExpression="^.{4,64}$"
                    ErrorMessage="* Password must be at least 4 characters." CssClass="field-err" Display="Dynamic" ValidationGroup="LoginGroup" />
            </div>

            <asp:Button ID="btnLogin" runat="server" Text="Sign In to Dashboard" CssClass="btn-login" OnClick="btnLogin_Click" ValidationGroup="LoginGroup" />

            <a href="Default.aspx" class="back-link">&larr; Return to MediSlot Home</a>
        </div>
    </div>

    <script type="text/javascript">
        function togglePwd(btn) {
            var pwdBox = document.getElementById('<%= txtPassword.ClientID %>');
            if (pwdBox.type === 'password') {
                pwdBox.type = 'text';
                btn.innerText = 'Hide';
            } else {
                pwdBox.type = 'password';
                btn.innerText = 'Show';
            }
        }
    </script>
</asp:Content>