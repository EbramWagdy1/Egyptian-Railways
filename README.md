<p align="center">
  <img src="Passenger App/assets/images/logo1.png" width="220" alt="Egyptian Railways Logo" />
</p>

<h1 align="center">Egyptian Railways App (تطبيق سكة حديد مصر)</h1>

<p align="center">
  <strong>Digital Transformation of Railway Ticketing, Activation & On-Board Operations</strong><br />
  <em>Built under the Digital Egypt Pioneers Initiative (DEPI) — Mobile Development Track (MCIT) · December 2026</em>
</p>

---

## Table of Contents

- [Project Overview & Idea](#project-overview--idea)
- [Problems Solved & Core Business Rules](#problems-solved--core-business-rules)
- [Repository & `Egyptian_Railways.rar` Structure](#repository--egyptian_railwaysrar-structure)
- [System Modules & Key Features](#system-modules--key-features)
  - [1. Passenger App](#1-passenger-app)
  - [2. Cashier App](#2-cashier-app)
  - [3. Conductor App](#3-conductor-app)
  - [4. Backend (.NET 10 Web API & SignalR)](#4-backend-net-10-web-api--signalr)
- [App Screenshots](#app-screenshots)
- [System Architecture](#system-architecture)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
- [Future Roadmap (V2)](#future-roadmap-v2)
- [Team](#team)
- [License](#license)

---

## Project Overview & Idea

**Egyptian Railways App (سكة حديد مصر)** is an integrated, multi-role railway ecosystem that digitizes the entire train travel lifecycle—from searching trains and reserving seats to station counter activation and on-board ticket inspection.

Instead of treating ticketing as an isolated passenger booking form, the platform connects **three operational mobile applications** (**Passenger**, **Station Cashier**, and **On-Board Conductor**) alongside **administrative operations** through a unified **ASP.NET Core (.NET 10) REST API**, **SignalR real-time hubs**, and a **SQL Server** database.

### How the End-to-End Flow Works

1. **Discover & Hold:** A passenger searches trains on a fixed timetable, views live carriage seat availability, and places a temporary hold on their chosen seat(s).
2. **Book & Receive QR Ticket:** After reviewing and accepting the booking terms, the passenger receives a digital ticket with a secure QR code (also cacheable for offline viewing).
3. **Activate at the Station (≥ 30 Minutes Before Departure):** The passenger arrives at the station at least **1 hour** before departure and presents the QR ticket to a station cashier. The cashier verifies the passenger's identity, activates the ticket, and handles cash collection/fines.
4. **Auto-Cancellation & Anti-Hoarding Protection:** Any unactivated ticket is **automatically cancelled 30 minutes before departure**, releasing the seat back to inventory for other travelers and recording a **1/8 (12.5%) fine** payable on the passenger's next counter transaction.
5. **Board & Track:** On board, the train conductor scans passenger QR tickets, tracks checked vs. unchecked passengers per carriage, and logs incident notes. Meanwhile, passengers follow fixed-timetable trip progress, earn loyalty points, and rate their journey.

---

## Problems Solved & Core Business Rules

| Pain Point                            | How Egyptian Railways App Solves It                                                                                                                                                               |
| :------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Long station ticket queues**        | Passengers search trains, select seats, and reserve tickets directly from their phones, visiting the counter only for quick QR activation or walk-in purchases.                                   |
| **Ghost bookings & wasted seats**     | A server-authoritative **30-minute activation cutoff** automatically cancels unactivated reservations, frees seats immediately, and applies a **1/8 ticket-price fine** to prevent seat hoarding. |
| **Underutilized multi-stop seats**    | **Segment-based seat reuse** allows the same seat to be sold to different passengers on non-overlapping route segments within the same trip run.                                                  |
| **Manual & slow boarding checks**     | Conductors verify tickets via instant QR scanning and live per-carriage passenger lists instead of manual paper checks.                                                                           |
| **Poor connectivity inside stations** | Passengers can save active QR tickets locally on their device (`OfflineTicketsStorage`) so tickets remain accessible without an active internet connection.                                       |
| **Lack of real-time visibility**      | SignalR hubs push live seat holds/releases, notifications, and timetable-based tracking updates without manual page refreshes.                                                                    |

### Core Operational Rules

- **Fixed Timetable Model:** Trains run on a structured fixed timetable (`Routes`, `RouteStops`, `TrainSchedules`, `TrainRuns`, `TrainRunStops`), with platform updates managed centrally.
- **Arrival & Cutoff Policy:** Passengers are advised to arrive **1 hour** before departure; tickets must be activated by a cashier at least **30 minutes** before departure.
- **Cancellation Policy:** Voluntary cancellations display fee rules clearly beforehand (25% deduction if cancelled 48+ hours before departure; 50% deduction within 24–48 hours before departure).
- **Concurrency & Token Security:** Seat bookings enforce concurrency protection (`RowVersion` + overlap validation) to prevent double-booking, and QR payloads use unique, non-sequential **32-byte opaque tokens** with full scan audit logging.

---

## Repository & `Egyptian_Railways.rar` Structure

The full project workspace consists of **7 folders**. On GitHub (`main` branch):

- The **repository root** hosts the **Passenger App** Flutter source code directly (`lib/`, `assets/`, `android/`, `ios/`, `pubspec.yaml`, etc.).
- The compressed archive **`Egyptian_Railways.rar`** (located in the repository root) bundles the **6 companion project folders**—backend services, staff applications, documentation, presentation, and infographic—so the entire ecosystem is available in one place.

```text
Egyptian-Railways/                  # Repository root (Passenger App Flutter project)
├── lib/                            # Passenger App source code (app, core, features, l10n)
├── assets/                         # Fonts (Cairo, ReemKufi), images, SVGs, design previews
├── pubspec.yaml                    # Passenger App dependencies & asset configuration
├── README.md                       # Project documentation
└── Egyptian_Railways.rar           # Complete companion bundle containing:
    ├── Backend/                    # ASP.NET Core 10.0 Web API solution (EgyptRailways.slnx)
    ├── Cashier App/                # Flutter app for station ticket-window cashiers
    ├── Conductor App/              # Flutter app for on-board train conductors
    ├── Info Graph/                 # High-resolution project overview infographic (.png)
    ├── Official_Documentation/     # Official project proposal & planning document (.pdf)
    └── Presentation/               # Final 20-slide project presentation deck (.pptx)
```

### Inside `Egyptian_Railways.rar` (and the Full Project Ecosystem)

| Folder                            | Location                                            | Description                                                                                                                                                                                                                                                                                                                |
| :-------------------------------- | :-------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`Passenger App`** _(Repo Root)_ | Repository root (`lib/`, `assets/`, `pubspec.yaml`) | Cross-platform Flutter app for Egyptian and foreign passengers—bilingual (Arabic RTL & English LTR) booking, live seat map, offline QR tickets, live tracking, loyalty rewards, and support.                                                                                                                               |
| **`Backend/`**                    | Inside `Egyptian_Railways.rar`                      | Clean Architecture **.NET 10** solution (`EgyptRailways.API`, `EgyptRailways.Application`, `EgyptRailways.Domain`, `EgyptRailways.Infrastructure`, `EgyptRailways.Shared`) with REST controllers, SignalR hubs, EF Core + SQL Server, ASP.NET Core Identity, JWT auth, Swagger/OpenAPI, and automated background services. |
| **`Cashier App/`**                | Inside `Egyptian_Railways.rar`                      | Dedicated Flutter app (`egyptian_railways`) for station window agents featuring staff login, scan-first dashboard, QR ticket scanning & booking-ref lookup, passenger ID verification, one-tap activation & QR issuance, automated 1/8 fine collection, walk-in booking, refunds, transaction logs, and shift closing.     |
| **`Conductor App/`**              | Inside `Egyptian_Railways.rar`                      | Dedicated Flutter app for on-board conductors featuring staff login, active trip & per-carriage occupancy counts, instant QR boarding verification, filterable carriage passenger lists (`all`, `checked`, `unchecked`, `inactive`), and one-step incident note logging.                                                   |
| **`Info Graph/`**                 | Inside `Egyptian_Railways.rar`                      | Contains `Egyptian Railways App Infographic.png`, summarizing the business problem, fixed-timetable & QR-activation solution, user roles, architecture flow, tech stack, timeline, and V2 roadmap.                                                                                                                         |
| **`Official_Documentation/`**     | Inside `Egyptian_Railways.rar`                      | Contains `Egypt_Railways_Official_Documentation_Cover.pdf` covering project overview, objectives, scope of work, Gantt timeline, team task assignments, risk mitigation, KPIs, literature review, stakeholder analysis, user stories, use cases, and functional/non-functional requirements.                               |
| **`Presentation/`**               | Inside `Egyptian_Railways.rar`                      | Contains `Egyptian Railways App.pptx` (20 slides) covering project idea, pain points, market & business feasibility, revenue/value impact, UI/UX transformation (50 Figma screens), user journeys, architecture, and roadmap.                                                                                              |

> **Extracting the archive:** You can unpack `Egyptian_Railways.rar` using **WinRAR**, **7-Zip**, or Windows 10/11 built-in `tar`:
>
> ```powershell
> mkdir extracted_ecosystem
> tar -xf Egyptian_Railways.rar -C extracted_ecosystem
> ```

---

## System Modules & Key Features

### 1. Passenger App

_(Located at the repository root — `lib/features/`)_

- **Authentication & Onboarding (`splash`, `onboarding`, `auth`):**
  - Branded splash & 3-step onboarding walkthrough.
  - Registration for **Egyptian citizens** (14-digit National ID) and **Foreign passengers** (Nationality & Passport number).
  - Email OTP confirmation, login with JWT refresh-token handling (`flutter_secure_storage`), and full password recovery flow (`forgot-password` → `reset-code` → `new-password`).
- **Home, Search & Station Directory (`home`, `stations`, `results`):**
  - Search origin and destination stations grouped by region (**Cairo**, **Giza**, **Alexandria**, **Upper Egypt**, **Delta**).
  - One-way and round-trip date selection, **Quick Book**, and **Frequent Trips**.
  - Station departure boards filtered by _Next Now_, _Today_, _Tomorrow_, or custom date.
  - Train results with filters (_All_, _Fastest_, _First Class_, _A/C_) across classes (_Economy_, _A/C_, _VIP_, _Mixed Class_, _Tahya Misr_).
- **Interactive Seat Selection & Booking (`seat_selection`, `booking`):**
  - Visual carriage and seat layout showing _Available_, _Selected_, and _Booked_ seats, plus seat-availability alerts for full trains.
  - Manage **Saved Passengers** (self, family, friends) and add new passengers during checkout.
  - Explicit **Booking Terms Bottom Sheet** detailing arrival time, 30-minute activation cutoff, and 1/8 fine policy before confirming.
  - Digital QR ticket generation (`qr_flutter`), **Save to Phone** for offline access (`SavedTicketsView` + `OfflineView`), shareable ticket links, and ticket cancellation with penalty preview.
- **My Trips & Live Tracking (`my_trips`, `live_tracking`):**
  - Categorized trip history (_Upcoming_, _Past_, _Cancelled_) with smart **Return Trip Suggestions**.
  - Post-trip 5-star rating with feedback tags and loyalty points reward.
  - Timetable-based live tracking showing trip progress, next station, platform number, and manual passenger status/location reporting.
- **Account, Support & Localization (`account`, `l10n`):**
  - Profile management, saved passengers management, loyalty points & referral rewards, and **Suggestions & Complaints** tracking.
  - Full **Arabic (RTL)** and **English (LTR)** localization (`app_ar.arb`, `app_en.arb`) with Cairo & ReemKufi typography, plus account deletion.

### 2. Cashier App

_(Located inside `Egyptian_Railways.rar` → `Cashier App/`)_

- **Staff Authentication:** Employee code + password login scoped to assigned station and ticket window.
- **Scan-First Dashboard:** Live summary of recent ticket transactions and quick access to activation, walk-in booking, refunds, and shift closing.
- **QR Ticket Activation:** Camera QR scanning (`mobile_scanner`) or booking reference lookup, passenger identity verification dialog, and one-tap ticket activation with QR ticket view/print flow.
- **Fine Collection:** Automatically detects and displays any outstanding **1/8 auto-cancellation fine** to be settled alongside counter transactions.
- **Walk-In Booking & Refunds:** Counter-side trip booking with interactive seat selection, ticket issuance, and cancellation/refund processing.
- **Transactions & Shift Closing:** Full transaction filtering/lookup and end-of-shift reconciliation summary.

### 3. Conductor App

_(Located inside `Egyptian_Railways.rar` → `Conductor App/`)_

- **Staff Login & Active Trip Dashboard:** Displays the conductor's assigned active train run, route details, and real-time checked-in vs. pending counts per carriage.
- **Instant QR Boarding Check:** Fast camera QR scan (`mobile_scanner`) returning clear validation results (_Valid Ticket_, _Already Activated_, _Fine / Invalid Status_).
- **Carriage Passenger List:** View passengers per carriage with status filters (_All_, _Checked_, _Unchecked_, _Inactive_).
- **Incident Notes:** One-step logging and review of on-board incident notes linked to the active run.

### 4. Backend (.NET 10 Web API & SignalR)

_(Located inside `Egyptian_Railways.rar` → `Backend/`)_

Organized as a multi-project Clean Architecture solution (`EgyptRailways.slnx`):

- **`EgyptRailways.Domain`:** Core entities across `Booking` (`Booking`, `Ticket`, `SeatHold`, `SeatAlert`, `Fine`, `TicketScanLog`, `CashierTransaction`, `ConductorAssignment`, `ConductorIncidentNote`), `Network` (`Station`, `TicketWindow`, `Train`, `Carriage`, `Seat`), `Routes` (`Route`, `RouteStop`, `TrainSchedule`, `TrainRun`, `TrainRunStop`, `FareRule`), `Loyalty`, `Users`, `Notification`, `TripRating`, `Complaint`, `SupportConversation`, and `SupportMessage`.
- **`EgyptRailways.Application`:** Services, DTOs, and AutoMapper profiles for auth, accounts, travel, tickets, tracking, rewards, notifications, support, cashier, conductor, and staff administration.
- **`EgyptRailways.Infrastructure`:** Entity Framework Core 10 with SQL Server, ASP.NET Core Identity, and repositories.
- **`EgyptRailways.API`:**
  - **REST Controllers:** `Auth`, `Accounts`, `Stations`, `Trips`, `Seats`, `Bookings`, `Tickets`, `Tracking`, `Notifications`, `Support`, `Cashier`, `Conductor`, `Admin`, `Staff`, `Users`, `App`, and `Health` (documented via Swagger/OpenAPI).
  - **SignalR Hubs:** `/hubs/seats` (`SeatsHub`), `/hubs/notifications` (`NotificationsHub`), and `/hubs/tracking` (`TrackingHub`).
  - **Background Services:**
    - `TripRunGenerationService` — generates scheduled train runs from fixed timetables.
    - `SeatHoldExpirationService` — releases expired temporary seat holds.
    - `TicketLifecycleService` — enforces the 30-minute activation cutoff, auto-cancels unactivated tickets, triggers 1/8 fines, and broadcasts updates.
    - `TrackingUpdatesService` — publishes timetable-based tracking updates.

---

## App Screenshots

UI screens from [`assets/temp/`](assets/temp/) illustrating the core Passenger App user flows:

### Onboarding, Authentication & Recovery

<table>
  <tr>
    <td align="center"><img src="assets/temp/05%20Login.png" width="190" alt="Login" /><br /><sub><b>05 · Login</b></sub></td>
    <td align="center"><img src="assets/temp/06%20Signup.png" width="190" alt="Signup" /><br /><sub><b>06 · Signup (Egyptian)</b></sub></td>
    <td align="center"><img src="assets/temp/07%20Foreigner%20signup.png" width="190" alt="Foreigner Signup" /><br /><sub><b>07 · Foreigner Signup</b></sub></td>
    <td align="center"><img src="assets/temp/08%20OTP%20verification.png" width="190" alt="OTP Verification" /><br /><sub><b>08 · OTP Verification</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/temp/10%20Forgot%20password.png" width="190" alt="Forgot Password" /><br /><sub><b>10 · Forgot Password</b></sub></td>
    <td align="center"><img src="assets/temp/11%20Reset%20code.png" width="190" alt="Reset Code" /><br /><sub><b>11 · Reset Code</b></sub></td>
    <td align="center"><img src="assets/temp/12%20New%20password.png" width="190" alt="New Password" /><br /><sub><b>12 · New Password</b></sub></td>
    <td></td>
  </tr>
</table>

### Stations, Seat Selection & Booking Flow

<table>
  <tr>
    <td align="center"><img src="assets/temp/16%20Stations.png" width="190" alt="Stations" /><br /><sub><b>16 · Stations</b></sub></td>
    <td align="center"><img src="assets/temp/18%20Seat%20selection.png" width="190" alt="Seat Selection" /><br /><sub><b>18 · Seat Selection</b></sub></td>
    <td align="center"><img src="assets/temp/19%20Add%20passenger.png" width="190" alt="Add Passenger" /><br /><sub><b>19 · Add Passenger</b></sub></td>
    <td align="center"><img src="assets/temp/20%20Booking%20terms%20alert.png" width="190" alt="Booking Terms Alert" /><br /><sub><b>20 · Booking Terms Alert</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/temp/21%20Booking%20confirmed.png" width="190" alt="Booking Confirmed" /><br /><sub><b>21 · Booking Confirmed</b></sub></td>
    <td></td>
    <td></td>
    <td></td>
  </tr>
</table>

### Digital QR Ticket, My Trips & Live Tracking

<table>
  <tr>
    <td align="center"><img src="assets/temp/22%20Ticket.png" width="190" alt="Digital QR Ticket" /><br /><sub><b>22 · QR Ticket</b></sub></td>
    <td align="center"><img src="assets/temp/23%20My%20trips.png" width="190" alt="My Trips" /><br /><sub><b>23 · My Trips</b></sub></td>
    <td align="center"><img src="assets/temp/24%20My%20trips%20%C2%B7%20Past.png" width="190" alt="My Trips Past" /><br /><sub><b>24 · My Trips (Past)</b></sub></td>
    <td align="center"><img src="assets/temp/25%20Live%20tracking.png" width="190" alt="Live Tracking" /><br /><sub><b>25 · Live Tracking</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/temp/26%20Cancel%20ticket.png" width="190" alt="Cancel Ticket" /><br /><sub><b>26 · Cancel Ticket</b></sub></td>
    <td align="center"><img src="assets/temp/27%20Ticket%20auto-cancelled.png" width="190" alt="Ticket Auto-Cancelled" /><br /><sub><b>27 · Ticket Auto-Cancelled</b></sub></td>
    <td></td>
    <td></td>
  </tr>
</table>

### Offline Support, Rating, Account & Settings

<table>
  <tr>
    <td align="center"><img src="assets/temp/28%20Offline.png" width="190" alt="Offline Mode" /><br /><sub><b>28 · Offline Mode</b></sub></td>
    <td align="center"><img src="assets/temp/30%20Rate%20trip.png" width="190" alt="Rate Trip" /><br /><sub><b>30 · Rate Trip</b></sub></td>
    <td align="center"><img src="assets/temp/31%20Account.png" width="190" alt="Account" /><br /><sub><b>31 · Account</b></sub></td>
    <td align="center"><img src="assets/temp/33%20Settings.png" width="190" alt="Settings" /><br /><sub><b>33 · Settings</b></sub></td>
  </tr>
</table>

---

## System Architecture

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                       Flutter Client Applications                       │
│   ┌─────────────────┐   ┌─────────────────┐   ┌─────────────────────┐   │
│   │  Passenger App  │   │   Cashier App   │   │    Conductor App    │   │
│   │  (Repo Root)    │   │ (in RAR bundle) │   │   (in RAR bundle)   │   │
│   └────────┬────────┘   └────────┬────────┘   └──────────┬──────────┘   │
└────────────┼─────────────────────┼───────────────────────┼──────────────┘
             │ HTTPS / JSON + WebSockets (SignalR)         │
             ▼                     ▼                       ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                 ASP.NET Core 10 Web API (Backend/ in RAR)               │
│  • REST Controllers + Swagger/OpenAPI + Global Exception Middleware     │
│  • JWT Bearer Auth + ASP.NET Core Identity                              │
│  • SignalR Hubs: /hubs/seats · /hubs/notifications · /hubs/tracking     │
│  • Background Workers: TripRunGeneration · SeatHoldExpiry · Lifecycle   │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ Entity Framework Core 10
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         SQL Server Database                             │
│   Users · Staff · Stations · Trains · Seats · Bookings · Tickets ·      │
│   SeatHolds · Fines · ScanLogs · Loyalty · Notifications · Support      │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Tech Stack

| Layer                                 | Technologies & Packages                                                                                                                                                                                                     |
| :------------------------------------ | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Mobile (Passenger App)**            | Flutter (`Dart SDK ^3.13.4`), `flutter_bloc`, `go_router`, `dio`, `get_it`, `qr_flutter`, `geolocator`, `connectivity_plus`, `flutter_secure_storage`, `shared_preferences`, `flutter_svg`, `flutter_localizations`, `intl` |
| **Mobile (Cashier & Conductor Apps)** | Flutter, `dio`, `mobile_scanner`, `qr_flutter`, `flutter_localizations`, Material 3                                                                                                                                         |
| **Backend & Real-Time**               | .NET 10 (`net10.0`), ASP.NET Core Web API, SignalR, AutoMapper 17, Swashbuckle (Swagger / OpenAPI)                                                                                                                          |
| **Database & Security**               | Microsoft SQL Server, Entity Framework Core 10, ASP.NET Core Identity, JWT Bearer Authentication                                                                                                                            |

---

## Getting Started

### 1. Run the Passenger App (Repository Root)

**Prerequisites:** Flutter SDK compatible with Dart `^3.13.4`, Android Studio / Xcode / VS Code.

```bash
# 1. Clone the repository
git clone https://github.com/EbramWagdy1/Egyptian-Railways.git
cd Egyptian-Railways

# 2. Install Flutter dependencies
flutter pub get

# 3. Generate localization files (Arabic & English)
flutter gen-l10n

# 4. Run the Passenger App
flutter run
```

> By default, the Flutter clients target the hosted API endpoint (`https://egyptrailway.runasp.net/api/` in `lib/core/constants/api_constants.dart`).

### 2. Extract and Run the Companion Modules (`Egyptian_Railways.rar`)

First extract `Egyptian_Railways.rar` using WinRAR, 7-Zip, or `tar -xf Egyptian_Railways.rar`:

#### Cashier App

```bash
cd "Cashier App"
flutter pub get
flutter run
# Optional override: flutter run --dart-define=API_BASE_URL=https://localhost:xxxx
```

#### Conductor App

```bash
cd "Conductor App"
flutter pub get
flutter run
```

#### .NET Backend API

**Prerequisites:** [.NET 10 SDK](https://dotnet.microsoft.com/) and SQL Server.

```bash
cd Backend
dotnet restore EgyptRailways.slnx
# Configure your SQL Server connection string, JWT, and email settings in
# src/EgyptRailways.API/appsettings.Development.json (or user secrets)
dotnet run --project src/EgyptRailways.API
```

Once running, Swagger UI is available at `/swagger`.

---

## Future Roadmap (V2)

- **Online Payment Gateway Integration** for direct in-app digital payments.
- **Live GPS Telemetry Feed** to provide real-time train speed, exact coordinates, and dynamic delay reporting.
- **Push Notifications (FCM & APNs)** alongside current in-app notifications and email OTP.
- **AI-Powered Support Assistant** upgrading the rule-based support flow into conversational AI assistance.

---

## Team

Developed as part of the **Digital Egypt Pioneers Initiative (DEPI)** — Mobile Development Track:

| Name                   | Role                                                                                                                                         |
| :--------------------- | :------------------------------------------------------------------------------------------------------------------------------------------- |
| **Ebram Wagdy**        | Team Leader & Flutter Mobile Developer _(Passenger App)_ · [Portfolio](https://ebramwagdy.online) · [GitHub](https://github.com/EbramWagdy1) |
| **Abdelrahim Mohamed** | Flutter Mobile Developer _(Passenger App)_                                                                                                   |
| **Abdallah Hamdy**     | Flutter Mobile Developer _(Cashier App)_                                                                                                     |
| **Abrar Ahmed**        | Flutter Mobile Developer _(Conductor App)_                                                                                                   |
| **Sara Abdelmoniem**   | Flutter Mobile Developer _(Conductor App)_                                                                                                   |
| **Mohammed Atef**      | .NET Backend Developer _(Backend & Database)_                                                                                                |

---

## License

**All Rights Reserved — Proprietary License**

Copyright © 2026 **Ebram Wagdy**.

No part of this project—including the source code, assets, documentation, or the contents of `Egyptian_Railways.rar`—may be used, copied, modified, distributed, or deployed for any commercial or non-commercial purpose without **prior explicit written permission from Ebram Wagdy** ([Portfolio](https://ebramwagdy.online) · [GitHub](https://github.com/EbramWagdy1)).

See the [LICENSE](LICENSE) file for full details.
