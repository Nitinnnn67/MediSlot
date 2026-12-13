@"
# 🏥 MediSlot — Smart 10-Minute Clinic Appointment & Digital Prescription System

[![Live Demo](https://img.shields.io/badge/Live%20Demo-medislot.runasp.net-0077e6?style=for-the-badge)](https://medislot.runasp.net/Default.aspx)
[![Framework](https://img.shields.io/badge/ASP.NET%20WebForms-.NET%204.7.2-512bd4?style=for-the-badge)](#technology-stack)
[![Database](https://img.shields.io/badge/Database-MS%20SQL%20Server-cc2927?style=for-the-badge)](#database-schema)

**Live Deployed Application:** 👉 [https://medislot.runasp.net/Default.aspx](https://medislot.runasp.net/Default.aspx)

---

## 📌 Overview & Problem Statement

Traditional outpatient clinics and polyclinics rely heavily on walk-in registers, phone-call bookings, and static online forms that ignore real-time doctor shift status. This leads to:
- **Long Waiting Room Delays:** Unstructured appointment durations create bottlenecks and overcrowded waiting rooms.
- **Expired & Double-Booked Slots:** Static forms allow patients to select shifts that have already ended or slots already taken by another patient.
- **Manual Prescription Errors:** Handwritten prescriptions are difficult to read, track, or share digitally.

**MediSlot** solves these challenges with a **multi-tenant, real-time 10-minute medical slot engine**, an interactive **chatbot-style booking workflow**, automated **HTML email confirmations**, and a **role-based Doctor & Admin Dashboard** with one-click **A4 PDF prescription generation**.

---

## ✨ Key Features

### 1. Multi-Tenant Clinic Branch Switcher (`Site.Master`)
- Supports multiple clinic locations (e.g., *CityCare Clinic, Pune* and *MediSlot Central Clinic, Mumbai*) from a unified sticky navigation bar.
- Fully responsive layout engineered for **Desktop, Tablet, and Mobile** viewports with an interactive mobile drawer toggle.

### 2. Real-Time 10-Minute Slot Engine (`AvailableDoctors.aspx`)
- Synchronizes with live **Indian Standard Time (IST)** (`UTC+5:30`) to compute exact remaining 10-minute consultation windows.
- Automatically hides expired time slots and marks shifts as closed once the doctor's end time has passed.

### 3. Guided Appointment Chatbot (`BookingBot.aspx`)
- Conversational step-by-step booking assistant:
  1. Displays only doctors with active upcoming shifts today.
  2. Lists open 10-minute slots in 12-hour AM/PM format.
  3. Validates patient inputs (Full Name, Age `1–120`, 10-digit mobile number, and email address).
  4. Executes an atomic database check before inserting to prevent concurrent double-bookings.
- **Automated HTML Email Confirmation:** Sends a formatted booking receipt via Gmail SMTP (TLS 1.2) containing the Booking Reference ID (`#MS-XXXX`), doctor details, clinic branch, and arrival instructions.

### 4. Admin & Doctor Command Center (`AdminLogin.aspx` & `AdminPanel.aspx`)
- **Live KPI Cards:** Displays Total Doctors, Available Doctors, Total Appointments, and Pending Prescriptions.
- **Doctor Roster Management:** Add new doctors, filter patient queues by doctor, or toggle real-time availability status.
- **12-Hour AM/PM Schedule Generator:** Create doctor shifts with past-date protection, shift-end validation, and overlap detection.
- **Digital Prescription Pad (`Rx`) & PDF Export (`PrescriptionPdf.aspx`):** Build structured prescriptions with medicine strength, `M-A-N` dosage (`1-0-1`, `1-1-1`, `SOS`), meal instructions, and duration—then generate a clean, print-ready A4 PDF prescription.

---

## 🛠️ Technology Stack

| Layer | Technologies Used |
| :--- | :--- |
| **Frontend** | HTML5, CSS3 (Responsive Grid & Flexbox), JavaScript, ASP.NET WebForms Controls, AJAX `UpdatePanel` |
| **Backend** | C#, .NET Framework 4.7.2, ADO.NET (`System.Data.SqlClient`), `System.Net.Mail` (SMTP TLS 1.2) |
| **Database** | Microsoft SQL Server (Hosted MSSQL with `Web.Release.config` XML transforms) |
| **Hosting** | RunASP.net / MonsterASP IIS Cloud Hosting |

---

## 🗄️ Database Schema

MediSlot uses 5 normalized relational tables:
1. **`Clinics`** — Stores multi-tenant clinic branches (`ClinicID`, `ClinicName`, `City`).
2. **`ClinicAdmins`** — Stores authenticated staff/doctor accounts (`AdminID`, `ClinicID`, `Username`, `PasswordHash`).
3. **`Doctors`** — Stores doctor profiles, medical specialties, and live availability flags (`IsActive`).
4. **`DoctorSchedules`** — Stores daily date-bound shifts (`AvailableDate`, `StartTime`, `EndTime`) subdivided into 10-minute intervals.
5. **`Appointments`** — Stores patient demographics, booked 10-minute `SlotTime`, booking status, `Diagnosis`, and `Prescription`.

---

## 📂 Project Structure

```text
MediSlot/
├── Default.aspx              # Responsive landing page & feature highlights
├── AvailableDoctors.aspx     # Live IST doctor availability & remaining 10-min slot counter
├── BookingBot.aspx           # Conversational appointment booking bot & HTML email sender
├── AdminLogin.aspx           # Role-based clinic admin authentication
├── AdminPanel.aspx           # KPI dashboard, doctor management, 12-hr scheduler & Rx builder
├── PrescriptionPdf.aspx      # Print-ready A4 digital medical prescription generator
├── Site.Master               # Responsive sticky navbar, clinic switcher & footer
├── Web.example.config        # Sample configuration template (safe for version control)
└── README.md                 # Project documentation
