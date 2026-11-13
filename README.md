# 🚌 BTMS Mobile App (CPMA) - Bus Transport Management System

**BTMS (Bus Transport Management System)** is a mobile application built with **Flutter** for bus transport operations (Prem Transit / NPBS). Designed for drivers, conductors, and transport staff, the application streamlines daily duty assignments, ticket book issuance, cash collection, expense reporting, leave applications, and document management.

---

## 🌟 Key Features

### 📅 1. Duty & Bus Schedule Management
- **Assigned & Upcoming Trips:** View active, upcoming, and past duty assignments.
- **Route & Stop Details:** Detailed view of bus routes, stops, and fare charts.
- **Bus Allocation:** View assigned bus details and route information.

### 💰 2. Finance & Cash Collection
- **Cash Collection Submission:** Conductors can submit daily cash collections with detailed denomination breakdowns (e.g., ₹2000, ₹500, ₹200, ₹100, etc.).
- **Expense Logging:** Submit and track daily operational expenses with category selection.
- **Daily Cash Reports:** Summary reports for daily collections and balance reconciliation.

### 🎟️ 3. Ticket Book Management
- **Ticket Book Issuance:** Track ticket books issued to conductors.
- **Issuance Records:** History of ticket numbers and books handed over for duty.

### 📋 4. Leave Management System
- **Apply for Leave:** Submit leave applications with date pickers and reason selection.
- **Emergency Leave Support:** Bypass advance notice rules for urgent situations.
- **Leave Status Tracking:** Real-time updates on pending, approved, or rejected leaves.

### 👤 5. Profile & Document Vault
- **User Profile:** Manage driver/conductor profile information.
- **Document Management:** Securely upload, view, and delete official documents (e.g., Driving License, ID proofs).

### 🔒 6. Security & Auth
- **Security & Auth:** Mobile OTP login, JWT token management, Dio interceptors, and local biometric support.

### 🌐 7. Multi-Language & Theme
- **Localization:** Full support for **English** and **Hindi (हिन्दी / एनपीबीएस)**.
- **Dark/Light Mode:** Theme toggle for optimal readability.

---

## 🏗️ Architecture & Tech Stack

The app follows **Clean Architecture** principles separated into three main layers: `Domain`, `Data`, and `Presentation`.

- **Framework:** Flutter (Dart SDK ^3.12.2)
- **State Management:** `flutter_bloc` / `bloc` (BLoC & Cubit pattern)
- **Dependency Injection:** `get_it` & `injectable`
- **Networking:** `dio` with custom interceptors for Auth & Basic Auth
- **Storage:** `flutter_secure_storage` & `shared_preferences`
- **Routing:** Named routes via `AppNavigator` and `RouteGenerator`

---

## 📂 Project Structure

```
lib/
├── core/                   # Core utilities, network, theme, localizations, DI
│   ├── config/             # App environment configuration & license verification
│   ├── di/                 # Dependency injection wiring (GetIt / Injectable)
│   ├── error/              # Failures and Exception mappers
│   ├── localization/       # English & Hindi localizations
│   ├── navigation/          # Route generator and navigator
│   ├── network/            # Dio client, Auth interceptors, event bus
│   └── theme/              # Colors, AppTheme, ThemeCubit
│
├── features/               # Feature modules (Clean Architecture)
│   ├── auth/               # OTP Verification & Login
│   ├── device/             # FCM Device Token Registration
│   ├── duty/               # Bus Assignments & Route Details
│   ├── finance/            # Cash Collection & Expenses
│   ├── leaves/             # Leave Applications & Status
│   ├── notifications/      # FCM Notifications Feed
│   ├── profile/            # Profile Details & Document Uploads
│   ├── reports/            # Daily Cash Reports
│   └── tickets/            # Ticket Book Issuance
│
└── main.dart               # App entry point
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.12.2 or higher)
- Android Studio / VS Code with Flutter extensions
- Android SDK / Emulator or physical device

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd cpma
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate Dependency Injection & Serializers:**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the App:**
   ```bash
   flutter run
   ```

   *To run with custom API Base URL or Basic Auth parameters:*
   ```bash
   flutter run \
     --dart-define=API_BASE_URL=https://newpremtransit.com/api \
     --dart-define=BASIC_AUTH_USER=internal \
     --dart-define=BASIC_AUTH_PASSWORD=your_secret_key
   ```

---

## 🔐 Environment Variables & Configuration

The app relies on `--dart-define` values for compile-time configurations:

| Variable | Description | Default Value |
| --- | --- | --- |
| `API_BASE_URL` | Backend REST API Base URL | `https://newpremtransit.com/api` |
| `BASIC_AUTH_USER` | Basic Auth Username for Nginx layer | `internal` |
| `BASIC_AUTH_PASSWORD` | Basic Auth Secret | Provided per build config |

---

## 📄 License

This project is proprietary software for **Prem Transit / NPBS**. All rights reserved.
