# BharatBuild Pilot — Deployment Guide

**Version:** 1.0.0 Pilot  
**Last Updated:** June 2026  
**Stack:** Flutter 3.22+ · Supabase (free tier) · Android · Web  
**Audience:** This document is written for a non-technical founder as the primary reader, with technical sections clearly marked for the developer.

---

## Table of Contents

1. [What You Are Deploying](#1-what-you-are-deploying)
2. [What You Need Before Starting](#2-what-you-need-before-starting)
3. [Part A — Supabase Backend Setup](#part-a--supabase-backend-setup)
4. [Part B — Flutter Development Environment](#part-b--flutter-development-environment)
5. [Part C — Android APK Build](#part-c--android-apk-build)
6. [Part D — Web Deployment](#part-d--web-deployment)
7. [Environment Variables Reference](#environment-variables-reference)
8. [Production Checklist](#production-checklist)
9. [Distributing to Pilot Users](#distributing-to-pilot-users)

---

## 1. What You Are Deploying

BharatBuild Pilot is a mobile-first construction site tracking application. It allows a paint dealer and their site supervisors to:

- Log in with a phone number (OTP SMS)
- Create and view construction sites
- Post photos and text notes to a site timeline
- Track which construction stage each site is at
- View updates in real time across all devices

**What this version does NOT include** (Sprint 2 scope):
- Push notifications
- Voice notes
- Hindi language
- Client-facing view for homeowners

**Infrastructure cost for pilot:** ₹0 per month. Everything runs on free tiers.

---

## 2. What You Need Before Starting

### Accounts to Create (all free)

| Account | URL | Cost | What It's Used For |
|---|---|---|---|
| Supabase | supabase.com | Free | Database, authentication, file storage |
| Twilio | twilio.com | $15 trial credit | SMS delivery for OTP login |
| GitHub | github.com | Free | Store the source code |
| Netlify or GitHub Pages | netlify.com | Free | Host the web version |

### Software for the Developer's Machine

| Software | Version Required | Download |
|---|---|---|
| Flutter SDK | 3.22.0 or newer | flutter.dev/docs/get-started/install |
| Android Studio | 2023.x or newer | developer.android.com/studio |
| Java JDK | 11 or 17 | adoptium.net |
| Git | Any recent version | git-scm.com |
| Node.js | 18+ (for Supabase CLI) | nodejs.org |

### Credentials to Have Ready

Before the developer starts, gather these and store them in a password manager:

- Supabase Project URL (obtained after creating project)
- Supabase Anon Key (obtained after creating project)
- Twilio Account SID
- Twilio Auth Token
- Twilio Phone Number or Messaging Service SID

---

## Part A — Supabase Backend Setup

> **For the founder:** Supabase is the database and login system for the app. It's free for the pilot. Think of it like a managed spreadsheet that the app reads and writes to. The full step-by-step setup is in `SUPABASE_SETUP.md`.

### Quick Summary

1. Create a Supabase project at supabase.com → choose region **ap-south-1 (Mumbai)**
2. Run 10 SQL migration files in order (see SUPABASE_SETUP.md for exact steps)
3. Enable Phone authentication and connect Twilio
4. Copy the Project URL and anon key

### Free Tier Limits (Pilot Safe)

| Resource | Free Limit | Expected Pilot Usage |
|---|---|---|
| Database storage | 500 MB | ~5 MB for 7-day pilot |
| File storage | 2 GB | ~150 MB (500 photos × 300 KB) |
| Monthly active users | 50,000 | 6 users |
| Realtime connections | 200 concurrent | 6 max |
| OTP SMS (via Twilio) | $15 trial credit | ~300 OTPs (well within credit) |

---

## Part B — Flutter Development Environment

> **For the developer.** Follow these steps exactly. Each command must succeed before moving to the next.

### Step 1 — Install Flutter

**Windows:**
```
# Download Flutter SDK from: https://docs.flutter.dev/get-started/install/windows
# Extract to C:\flutter
# Add C:\flutter\bin to your system PATH environment variable
```

**macOS:**
```bash
brew install --cask flutter
```

**Linux:**
```bash
sudo snap install flutter --classic
```

**Verify installation:**
```bash
flutter --version
# Must show: Flutter 3.22.x or higher
# Must show: Dart 3.x.x
```

### Step 2 — Install Android SDK

1. Download Android Studio from developer.android.com/studio
2. Open Android Studio → SDK Manager → Install:
   - Android SDK Platform 34 (API 34)
   - Android SDK Build-Tools 34.0.0
   - Android Emulator
   - Android SDK Command-line Tools
3. Accept all licences:
```bash
flutter doctor --android-licenses
# Type 'y' and press Enter for each licence
```

### Step 3 — Verify Everything

```bash
flutter doctor -v
```

All items must show a green tick except iOS (not required for pilot). Expected output:
```
[✓] Flutter (Channel stable, 3.22.x)
[✓] Android toolchain
[✓] Android Studio
[✗] Xcode — not required for Android pilot
[✓] VS Code (or Android Studio)
[✓] Connected device
[✓] Network resources
```

### Step 4 — Clone and Install Dependencies

```bash
git clone https://github.com/your-org/bharatbuild.git
cd bharatbuild
flutter pub get
```

Expected output ends with: `Got dependencies!`

### Step 5 — Verify the Project Compiles

```bash
flutter analyze --no-fatal-infos
```

Expected: `No issues found!` (or only style hints, no errors)

```bash
flutter test
```

Expected: `All tests passed!`

---

## Part C — Android APK Build

### Debug APK (for pilot distribution — fastest)

```bash
# Windows
flutter build apk --debug ^
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co ^
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY

# macOS / Linux
flutter build apk --debug \
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

**Output file:**
```
build/app/outputs/flutter-apk/app-debug.apk
```

**File size:** Approximately 25–35 MB

### Release APK (signed, for wider distribution)

> Release APKs require a keystore file. Generate one with:

```bash
keytool -genkey -v \
  -keystore bharatbuild-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias bharatbuild
```

> Store the .jks file securely. Copy `android/key.properties.example` to `android/key.properties` and fill in the values.

```bash
# Windows
flutter build apk --release --split-per-abi ^
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co ^
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY

# macOS / Linux
flutter build apk --release --split-per-abi \
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

**Output files:**
```
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk   ← Modern Android (use this)
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk ← Older Android
```

### Install on a Test Device

```bash
# Enable USB debugging on the Android device first
# Settings → About Phone → tap Build Number 7 times → Developer Options → USB Debugging

adb install build/app/outputs/flutter-apk/app-debug.apk
```

### Distribute Without USB (Pilot Method)

1. Upload `app-debug.apk` to Google Drive or WhatsApp
2. Send the link to pilot users
3. Users open the link on their Android phone
4. Android will prompt: "Install unknown apps" → tap **Settings** → enable for their browser → go back → tap **Install**

---

## Part D — Web Deployment

> The web version works in any browser. Camera upload uses the browser file picker. All other features are identical to the Android app.

### Build the Web Version

```bash
# Windows
flutter build web --release ^
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co ^
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY

# macOS / Linux
flutter build web --release \
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

**Output directory:** `build/web/`

### Deploy to Netlify (Free)

**Option A — Drag and Drop (no terminal required):**
1. Go to app.netlify.com → Sign up free
2. Click **"Deploy manually"**
3. Drag the entire `build/web/` folder onto the Netlify page
4. Netlify gives you a URL like: `https://random-name.netlify.app`

**Option B — Netlify CLI:**
```bash
npm install -g netlify-cli
netlify deploy --prod --dir=build/web
```

### Deploy to GitHub Pages (Free)

```bash
# Install gh-pages tool
npm install -g gh-pages

# Deploy
gh-pages -d build/web
```

### Important Web Configuration

After deploying to any host, add a `_redirects` file inside `build/web/` before deploying:

```
/* /index.html 200
```

This ensures that refreshing a page does not return a 404 error.

### Web URL for Pilot

Share the Netlify URL with pilot users. They open it in Chrome on their phone. No installation required.

---

## Environment Variables Reference

These two values are the only runtime configuration the app needs.

| Variable | Where to Get It | Example Value |
|---|---|---|
| `SUPABASE_URL` | Supabase Dashboard → Settings → API → Project URL | `https://abcdefgh.supabase.co` |
| `SUPABASE_ANON_KEY` | Supabase Dashboard → Settings → API → anon public | `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` |

**Security note:** The anon key is safe to include in the APK. It is a public key. Security is enforced by Row Level Security policies in the database, not by hiding this key.

**Never use** the `service_role` key in the Flutter app. That key has full database access and must only be used server-side.

### How Variables Are Passed at Build Time

```bash
flutter build apk --dart-define=SUPABASE_URL=value --dart-define=SUPABASE_ANON_KEY=value
```

For development without passing every time, you can permanently set them in `lib/main.dart` by replacing the `defaultValue` strings. **Only do this for a closed pilot, not for public distribution.**

---

## Production Checklist

Run through this list before giving the APK to any pilot user.

### Backend (Supabase)
- [ ] All 10 migrations run without errors
- [ ] Test OTP: send OTP to your own phone number, confirm SMS arrives within 30 seconds
- [ ] `construction_stages` table has exactly 13 rows: `SELECT COUNT(*) FROM construction_stages;`
- [ ] `site-assets` storage bucket exists and is set to **Public**
- [ ] Auto-profile trigger works: sign up a test user, confirm a row appears in `profiles` table
- [ ] Realtime enabled: two browser tabs open to the same timeline — post from one, confirm it appears on the other

### Application
- [ ] APK installs successfully on an Android device
- [ ] Splash screen loads and navigates automatically
- [ ] Phone number validation rejects invalid numbers (e.g., entering "12345" should show error)
- [ ] OTP flow completes end-to-end: phone → receive SMS → enter code → reach site list
- [ ] Create a site: fill name field only → tap Create → site appears in list
- [ ] Open site timeline → tap camera → take photo → photo appears in timeline
- [ ] Open same timeline on a second device → confirm photo appeared without refreshing
- [ ] Text note: tap edit icon → type a note → tap Post → note appears in timeline
- [ ] Profile screen shows correct phone number
- [ ] Sign out works: tapping logout returns to the login screen

### Security
- [ ] The `service_role` key is not present anywhere in the Flutter code
- [ ] The keystore `.jks` file is not in the git repository
- [ ] `android/key.properties` is not in the git repository (check: `git status`)

---

## Distributing to Pilot Users

### Step 1 — Create the business in Supabase

After creating a Supabase project and running migrations, run this SQL once:

```sql
INSERT INTO businesses (name) VALUES ('Bharat Paints – Zirakpur Pilot');
```

Note the ID it returns — you will need it in Step 3.

### Step 2 — Install the app

Send the APK file via WhatsApp to the dealer and all 5 supervisors.

**Instructions for users who receive the APK:**
1. Open WhatsApp → tap the APK file → tap **Install**
2. If prompted: go to **Settings → Security → Install unknown apps → WhatsApp → Allow**
3. Go back to WhatsApp and tap the APK file again → **Install**
4. Open BharatBuild from the home screen

### Step 3 — Onboard each user

Each user opens the app and logs in with their phone number. After they log in:

1. Go to Supabase Dashboard → Table Editor → `profiles` table
2. Find their row (search by phone number)
3. Set `business_id` to the UUID from Step 1
4. Set `full_name` to their name
5. Set `role` to `owner` for the dealer, `supervisor` for site supervisors

**Or run as SQL:**
```sql
-- For the dealer/owner:
UPDATE profiles
SET
  business_id = 'PASTE-BUSINESS-UUID-HERE',
  full_name   = 'Dealer Full Name',
  role        = 'owner'
WHERE phone_number = '+91DEALER_PHONE_NUMBER';

-- Repeat for each supervisor (change full_name, role, phone_number):
UPDATE profiles
SET
  business_id = 'PASTE-BUSINESS-UUID-HERE',
  full_name   = 'Supervisor Name',
  role        = 'supervisor'
WHERE phone_number = '+91SUPERVISOR_PHONE_NUMBER';
```

### Step 4 — Verify the setup

1. Log in as the dealer → confirm the site list is empty and shows the "No sites yet" empty state
2. Log in as a supervisor → tap **+ New Site** → create a test site → confirm it appears in the dealer's app within 2 seconds
3. From the supervisor's app, tap the site → tap the camera icon → take a photo → confirm the photo appears for the dealer

The pilot is live.
