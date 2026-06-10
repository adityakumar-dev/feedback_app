# 📋 Feedback App

A Flutter application for **Google-authenticated device owners** to collect structured user feedback, attach media, store data locally in SQLite, and export it securely as a CSV file — protected by biometric authentication.

---

## 📱 Screens & Flow

```
Splash (auth check)
  ├── Already signed in ──→ User Details (Step 1: Contact Info)
  └── Not signed in    ──→ Login (Google Sign-In)
                                └──→ User Details
                                       ├── Step 1: Contact Info (Name / Email / Phone)
                                       ├── Step 2: Bug Description
                                       ├── Step 3: Attach Media (image/video)
                                       └── Submit ──→ Thank You (3s auto-redirect)
```

The **AppBar export button** (download icon) on the feedback screens triggers:
1. Biometric / device-credential prompt
2. CSV generation → saved to Downloads
3. Native Android "Open with" chooser

---

## 🏗️ Architecture

```
UI (Screens)
    └── BLoC (AuthBloc · UserStepBloc · FeedbackBloc)
            └── Repository (FeedbackRepository)
                    └── Services (AuthService · BiometricService · CsvExportService)
                            └── SQLite (DatabaseHelper via sqflite)
```

Dependency injection is handled by **GetIt**. Services are lazy singletons; BLoCs are factories.

---

## 🔧 Tech Stack

| Package | Purpose |
|---|---|
| `flutter_bloc ^9.1.1` | State management |
| `get_it ^7.6.0` | Dependency injection |
| `sqflite ^2.3.0` | Local SQLite database |
| `firebase_auth ^6.5.2` | Firebase Authentication |
| `google_sign_in ^7.2.0` | Google OAuth sign-in |
| `local_auth ^2.3.0` | Biometric / PIN gate for CSV export |
| `image_picker ^1.1.2` | Gallery & camera media selection |
| `csv ^6.0.0` | CSV file generation |
| `path_provider ^2.1.5` | Downloads directory path |
| `open_filex ^4.6.0` | Native Android "Open with" chooser |
| `flutter_dotenv ^6.0.1` | `.env` based config for Firebase keys |
| `flutter_svg ^2.2.3` | SVG assets (logo, Google icon) |

---

## 🚀 Setup & Running

### Prerequisites

- Flutter `>=3.32.0` / Dart `>=3.8.0`
- Android SDK (API 21+)
- A Firebase project with **Authentication → Google** enabled
- The app's **SHA-1 fingerprint** registered in Firebase Console

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd feedback_app
```

### 2. Create your `.env` file

The app reads Firebase credentials from a `.env` file (never committed to Git).  
Create it in the project root:

```env
FIREBASE_API_KEY=your_api_key
FIREBASE_APP_ID=your_app_id
FIREBASE_MESSAGING_SENDER_ID=your_sender_id
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_STORAGE_BUCKET=your_bucket
FIREBASE_IOS_BUNDLE_ID=your_bundle_id
```

> **Note:** Values come from your Firebase Console → Project Settings → Your apps.

### 3. Add `google-services.json`

Download `google-services.json` from Firebase Console → Project Settings → Android app  
and place it at:

```
android/app/google-services.json
```

### 4. Get dependencies

```bash
flutter pub get
```

### 5. Run the app

```bash
# Debug (hot reload enabled)
flutter run

# Release
flutter run --release
```

---

## 🔐 Biometric Authentication

The CSV export is gated behind device authentication (fingerprint, face, or PIN fallback).

**Requires:** `MainActivity` extends `FlutterFragmentActivity` (already configured) — this is mandatory for `local_auth` on Android.

---

## 🗄️ Database Schema

**Table: `feedback`**

| Column | Type | Description |
|---|---|---|
| `id` | `INTEGER PRIMARY KEY` | Auto-increment |
| `name` | `TEXT` | Submitter's name |
| `email` | `TEXT` | Submitter's email |
| `phone` | `TEXT` | Submitter's phone |
| `bugDescription` | `TEXT` | Reported issue description |
| `mediaPath` | `TEXT` | Comma-separated file paths |
| `createdAt` | `TEXT` | ISO 8601 timestamp |

---

## 📦 CSV Export Format

Exported files are saved to the device **Downloads** folder:

```
feedback_export_2026-06-10T14-30-00.csv
```

Columns: `ID, Name, Email, Phone, Bug Description, Media Path, Submitted At`

---

## ⚙️ Android Permissions

| Permission | Reason |
|---|---|
| `USE_BIOMETRIC` | Biometric prompt for CSV export |
| `USE_FINGERPRINT` | Legacy fingerprint support |
| `CAMERA` | Camera capture via image_picker |
| `READ_MEDIA_IMAGES` | Android 13+ gallery images |
| `READ_MEDIA_VIDEO` | Android 13+ gallery videos |
| `WRITE_EXTERNAL_STORAGE` | Downloads folder (pre-Android 10) |

---

## 📁 Project Structure

```
lib/
├── core/
│   └── di/service_locator.dart       # GetIt registrations
├── data/
│   ├── database/database_helper.dart # SQLite singleton
│   ├── models/feedback_model.dart
│   ├── repositories/feedback_repository.dart
│   └── services/
│       ├── auth_service.dart         # Google Sign-In + Firebase Auth
│       ├── biometric_service.dart    # local_auth wrapper
│       └── csv_export_service.dart   # CSV generation + Downloads save
├── presentations/
│   ├── bloc/
│   │   ├── auth_bloc/
│   │   ├── feedback_bloc/            # CSV export state machine
│   │   └── user_steps_bloc/          # Multi-step form wizard
│   └── screens/
│       ├── splash_screen.dart        # Auth check + routing
│       ├── login_screen.dart
│       ├── user_details_screen.dart  # Steps 1–3 + AppBar export button
│       ├── bug_description.dart
│       ├── media_screen.dart
│       └── thank_you_screen.dart
└── utils/
    ├── constants/
    └── ui/                           # AppColors, AppTextStyles
```

---

## 🔑 Getting the Debug SHA-1 (required for Google Sign-In)

```bash
# From project root
cd android && ./gradlew signingReport
```

Copy the `SHA1` value from the `debug` variant and add it to:  
**Firebase Console → Project Settings → Your Android app → Add fingerprint**
