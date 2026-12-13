<%@ Page Title="MediSlot — Smart Clinic Booking" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="MediSlot.Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .hero {
            background: linear-gradient(135deg, #0f172a 0%, #0077e6 100%);
            color: #ffffff;
            padding: 64px 20px;
            text-align: center;
        }
        .hero-inner { max-width: 820px; margin: 0 auto; }
        .hero-pill {
            display: inline-block;
            background: rgba(255, 255, 255, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        .hero h1 { font-size: 38px; margin: 0 0 14px 0; line-height: 1.2; font-weight: 800; }
        .hero p { font-size: 17px; color: #e0f2fe; margin: 0 auto 28px auto; max-width: 640px; line-height: 1.6; }
        .hero-actions { display: flex; justify-content: center; gap: 14px; flex-wrap: wrap; }
        .btn-hero-primary {
            background: #16a34a;
            color: #ffffff;
            text-decoration: none;
            padding: 14px 26px;
            border-radius: 8px;
            font-weight: 700;
            font-size: 15.5px;
            box-shadow: 0 4px 12px rgba(22, 163, 74, 0.35);
            transition: 0.15s;
        }
        .btn-hero-primary:hover { background: #15803d; }
        .btn-hero-secondary {
            background: #ffffff;
            color: #0f172a;
            text-decoration: none;
            padding: 14px 26px;
            border-radius: 8px;
            font-weight: 700;
            font-size: 15.5px;
            transition: 0.15s;
        }
        .btn-hero-secondary:hover { background: #f1f5f9; }

        .features-wrap { max-width: 1120px; margin: 42px auto; padding: 0 20px; }
        .features-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
        .feat-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 26px;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);
        }
        .feat-icon { width: 30px; height: 30px; color: #0077e6; margin-bottom: 12px; }
        .feat-card h3 { margin: 0 0 8px 0; font-size: 18px; color: #0f172a; }
        .feat-card p { margin: 0; font-size: 14.5px; color: #475569; line-height: 1.6; }

        @media (max-width: 900px) {
            .features-grid { grid-template-columns: repeat(2, 1fr); }
            .hero h1 { font-size: 30px; }
        }
        @media (max-width: 600px) {
            .features-grid { grid-template-columns: 1fr; }
            .hero { padding: 44px 16px; }
            .hero h1 { font-size: 26px; }
            .hero p { font-size: 15px; }
            .btn-hero-primary, .btn-hero-secondary { width: 100%; text-align: center; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="hero">
        <div class="hero-inner">
            <div class="hero-pill"><svg class="icon" aria-hidden="true"><use href="#icon-hospital"></use></svg> Welcome to MediSlot Healthcare</div>
            <h1>Zero Waiting Room Delays with Smart 10-Minute Slots</h1>
            <p>Check live doctor availability, book an instant 10-minute consultation with our automated assistant, and receive digital prescriptions.</p>
            <div class="hero-actions">
                <a href="BookingBot.aspx" class="btn-hero-primary"><svg class="icon" aria-hidden="true"><use href="#icon-bot"></use></svg> Book 10-Min Appointment</a>
                <a href="AvailableDoctors.aspx" class="btn-hero-secondary"><svg class="icon" aria-hidden="true"><use href="#icon-stethoscope"></use></svg> View Today's Doctors</a>
            </div>
        </div>
    </section>

    <section class="features-wrap">
        <div class="features-grid">
            <div class="feat-card">
                <svg class="feat-icon" aria-hidden="true"><use href="#icon-clock"></use></svg>
                <h3>Real-Time 10-Min Slots</h3>
                <p>Live clock validation ensures expired shifts are automatically closed and only upcoming open slots can be reserved.</p>
            </div>
            <div class="feat-card">
                <svg class="feat-icon" aria-hidden="true"><use href="#icon-bot"></use></svg>
                <h3>Guided Booking Bot</h3>
                <p>Select your doctor, pick an available 12-hour AM/PM slot, and receive instant email confirmation in seconds.</p>
            </div>
            <div class="feat-card">
                <svg class="feat-icon" aria-hidden="true"><use href="#icon-file-medical"></use></svg>
                <h3>Digital Rx &amp; PDF</h3>
                <p>Doctors issue structured prescriptions with dosage schedules and downloadable A4 PDF reports from the Admin Dashboard.</p>
            </div>
        </div>
    </section>
</asp:Content>