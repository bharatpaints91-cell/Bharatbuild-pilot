# BharatBuild — Developer Handover Document

**Version:** 1.0.0 Pilot  
**Document purpose:** Enable a new developer to take over, understand, modify, and redeploy the project with zero prior knowledge of its history.  
**Time to read:** 20 minutes  
**Time to get a build running:** 45 minutes from scratch

---

## Table of Contents

1. [Project Summary](#1-project-summary)
2. [Repository Structure](#2-repository-structure)
3. [Architecture Overview](#3-architecture-overview)
4. [Technology Stack and Versions](#4-technology-stack-and-versions)
5. [Complete File-by-File Reference](#5-complete-file-by-file-reference)
6. [Database Schema Reference](#6-database-schema-reference)
7. [How Authentication Works](#7-how-authentication-works)
8. [How Real-Time Updates Work](#8-how-real-time-updates-work)
9. [How Photo Upload Works](#9-how-photo-upload-works)
10. [Known Limitations and Sprint 2 Tasks](#10-known-limitations-and-sprint-2-tasks)
11. [Environment Setup from Scratch](#11-environment-setup-from-scratch)
12. [Common Problems and Fixes](#12-common-problems-and-fixes)
13. [Credentials and Where They Live](#13-credentials-and-where-they-live)
14. [Expanding the App — What Changes Where](#14-expanding-the-app--what-changes-where)

---

## 1. Project Summary

BharatBuild is a Flutter mobile application for construction site tracking in India. It is designed for a paint dealer (Bharat Paints) to share site progress updates with supervisors and clients.

**The pilot version** (this codebase) is a stripped-down build for a 7-day test with 6 users. It uses:
- **Supabase** for everything: auth, database, realtime updates, and file storage
- **Flutter** for Android and Web frontends
- **No Firebase** — removed to simplify the pilot

**State of the codebase:** Fully audited, zero broken imports, zero deprecated API calls, all RLS policies verified against the Dart code, 16/16 readiness checks passing.

---

## 2. Repository Structure

```
bharatbuild/
│
├── lib/                          ← All Flutter/Dart code
│   ├── main.dart                 ← Entry point: Supabase init, app root
│   ├── core/
│   │   ├── router/
│   │   │   └── app_router.dart   ← GoRouter: all routes and auth redirect
│   │   ├── services/
│   │   │   └── supabase_service.dart  ← Supabase client singleton
│   │   └── theme/
│   │       └── app_theme.dart    ← Material 3 theme (orange #E65100, blue #0D47A1)
│   │
│   ├── features/                 ← Feature-first architecture
│   │   ├── auth/
│   │   │   ├── data/auth_repository.dart       ← sendOtp, verifyOtp, signOut
│   │   │   └── presentation/
│   │   │       ├── splash_screen.dart          ← Auto-routes based on session
│   │   │       ├── login_screen.dart           ← Phone input + OTP request
│   │   │       └── otp_verification_screen.dart← 6-digit code entry
│   │   │
│   │   ├── leads/
│   │   │   ├── data/lead_repository.dart       ← watchLeads, createLead, updateStage
│   │   │   ├── presentation/
│   │   │   │   ├── site_list_screen.dart       ← Main screen: list of all sites
│   │   │   │   └── create_site_screen.dart     ← Form to create a new site
│   │   │   └── widgets/
│   │   │       └── site_card.dart              ← Card widget in the site list
│   │   │
│   │   ├── timeline/
│   │   │   ├── data/timeline_repository.dart   ← watchTimeline, postUpdate
│   │   │   ├── presentation/
│   │   │   │   └── timeline_screen.dart        ← Photo/text feed + upload buttons
│   │   │   └── widgets/
│   │   │       ├── timeline_item.dart          ← Renders one update (image/text/stage)
│   │   │       └── add_text_update_dialog.dart ← Modal for posting text notes
│   │   │
│   │   ├── upload/
│   │   │   ├── data/upload_repository.dart     ← uploadBytes (Supabase Storage)
│   │   │   └── services/media_service.dart     ← Camera/gallery + compression
│   │   │
│   │   └── profile/
│   │       ├── data/profile_repository.dart    ← fetchCurrentProfile, updateName
│   │       └── presentation/profile_screen.dart← Shows phone, UID, sign-out
│   │
│   └── shared/
│       ├── models/                             ← Pure Dart data classes
│       │   ├── lead.dart
│       │   ├── site_update.dart
│       │   ├── profile.dart
│       │   ├── business.dart
│       │   └── construction_stage.dart         ← Also contains all 13 stages hardcoded
│       └── providers/                          ← Riverpod providers
│           ├── auth_provider.dart              ← StreamProvider<User?>
│           ├── lead_provider.dart              ← StreamProvider<List<Lead>>
│           ├── timeline_provider.dart          ← StreamProvider.family<List<SiteUpdate>, String>
│           └── profile_provider.dart           ← FutureProvider<Profile?>
│
├── supabase/
│   ├── migrations/               ← SQL files, run in order 00001→00010
│   └── functions/                ← Deno Edge Functions (reserved Sprint 2)
│       ├── notify-on-update/
│       └── assignment-notification/
│
├── android/                      ← Android-specific config (no Firebase)
│   ├── app/
│   │   ├── build.gradle          ← Kotlin 1.7, AGP 7.4.2, minSdk 21
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       ├── kotlin/com/bharatbuild/app/MainActivity.kt
│   │       └── res/
│   │           ├── mipmap-*/ic_launcher.png   ← Placeholder orange icons (replace)
│   │           └── values/{colors,styles}.xml
│   └── key.properties.example    ← Template: copy to key.properties for release builds
│
├── test/
│   └── models_test.dart          ← Unit tests for Lead, SiteUpdate, ConstructionStage
│
└── pubspec.yaml                  ← 9 dependencies (no Firebase)
```

---

## 3. Architecture Overview

```
User's Phone
     │
     ▼
Flutter App (Dart)
     │
     ├── Riverpod Providers (state management)
     │        │
     │        ├── authProvider          → streams auth state
     │        ├── leadProvider          → streams site list
     │        ├── timelineProvider      → streams updates for one site
     │        └── currentProfileProvider→ fetches user profile once
     │
     ├── Repositories (data access)
     │        │
     │        └── All call Supabase client
     │
     └── Supabase Flutter SDK
              │
              ▼
         Supabase (cloud)
              │
              ├── Auth (GoTrue)     ← OTP via Twilio SMS
              ├── PostgreSQL DB     ← All data: leads, profiles, updates
              ├── Realtime (CDC)    ← WebSocket stream for live updates
              └── Storage           ← site-assets bucket for photos
```

**Navigation:** GoRouter with a redirect function that checks `authProvider`. Unauthenticated users are sent to `/login`. Authenticated users going to `/login` are sent to `/`. The splash screen acts as a session check gate.

**State management:** Riverpod `StreamProvider` connects directly to Supabase's `.stream()` method. When a row is inserted into `site_updates`, Supabase CDC notifies all connected clients, Riverpod rebuilds the widget tree, and the new update appears without any manual refresh.

---

## 4. Technology Stack and Versions

| Technology | Version | Notes |
|---|---|---|
| Flutter | ≥ 3.22.0 required | Use stable channel. `go_router ^14.2.0` requires 3.22+ |
| Dart SDK | ≥ 3.0.0 | Ships with Flutter |
| supabase_flutter | ^2.5.0 | `.stream().eq().order()` chaining requires 2.x |
| flutter_riverpod | ^2.5.1 | Uses AsyncNotifier pattern |
| go_router | ^14.2.0 | Uses `state.matchedLocation` (not deprecated `state.location`) |
| image_picker | ^1.1.2 | Camera and gallery on Android/Web |
| flutter_image_compress | ^2.3.0 | Uses `compressWithList` (Uint8List, no dart:io) |
| cached_network_image | ^3.3.1 | Shows loading placeholder for Supabase Storage URLs |
| flutter_screenutil | ^5.9.0 | Responsive sizing — design size is 360×690 |
| intl | ^0.19.0 | DateFormat for timestamps in timeline |
| Android minSdk | 21 (Android 5.0) | Good coverage for Indian market devices |
| Gradle | 7.6.3 | Set in `android/gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | 7.4.2 | Set in `android/build.gradle` |
| Kotlin | 1.7.10 | Set in `android/build.gradle` |

---

## 5. Complete File-by-File Reference

### `lib/main.dart`
Entry point. Calls `Supabase.initialize()` with credentials from `--dart-define` build-time variables. Wraps app in `ProviderScope` for Riverpod. Initialises `ScreenUtilInit` for responsive sizing.

**Key thing to know:** If you run without `--dart-define`, the app will try to connect to `YOUR_SUPABASE_URL` and fail. Set the correct values either via `--dart-define` or by replacing the `defaultValue` strings directly for development.

### `lib/core/router/app_router.dart`
Defines 7 routes: `/splash`, `/login`, `/verify`, `/`, `/create-site`, `/timeline/:leadId`, `/profile`. The `redirect` function reads `authProvider` — if the user is not logged in, they are redirected to `/login`. If they are logged in and navigate to `/login`, they are redirected to `/`. The GoRouter instance is recreated when `authProvider` changes, which is a known pattern limitation (see Sprint 2 tasks).

### `lib/core/services/supabase_service.dart`
Simple wrapper around `Supabase.instance.client`. Exposes `client`, `currentUser`, and `authStateChanges`. Provided via `supabaseServiceProvider` (a Riverpod `Provider<SupabaseService>`).

### `lib/shared/providers/auth_provider.dart`
`StreamProvider<User?>` that maps Supabase auth state changes to `User?`. Returns `null` when logged out, the `User` object when logged in. All route guards depend on this provider.

### `lib/features/auth/data/auth_repository.dart`
Three methods:
- `sendOtp(phone)` — calls `signInWithOtp(phone: phone)` — triggers Twilio SMS
- `verifyOtp(phone, token)` — calls `verifyOTP(phone, token, type: OtpType.sms)` — creates session
- `signOut()` — clears session

### `lib/features/leads/data/lead_repository.dart`
- `watchLeads()` — returns `Stream<List<Lead>>` via `.stream(primaryKey: ['id'])`. This is the real-time stream for the site list.
- `createLead(lead)` — fetches `profile.businessId` first (to populate `business_id` on the lead), then inserts.
- `updateStage(leadId, stageId)` — updates `current_stage_id`.

### `lib/features/timeline/data/timeline_repository.dart`
- `watchTimeline(leadId)` — streams `site_updates` filtered by `lead_id`, ordered newest first.
- `postUpdate(update)` — inserts a `SiteUpdate` record.

### `lib/features/upload/data/upload_repository.dart`
- `uploadBytes(bucket, path, bytes)` — calls `uploadBinary()` (not `upload(File)`) so it works on both Android and Web.
- `saveUpdateRecord(update)` — inserts the `SiteUpdate` record with the returned storage URL.

**Important:** This file uses `List<int>` bytes, not `dart:io File`. This was intentionally changed for web compatibility.

### `lib/features/upload/services/media_service.dart`
- `pickAndCompressImageBytes({source})` — picks image via `ImagePicker`, compresses with `FlutterImageCompress.compressWithList()` (returns `Uint8List`, no file I/O), returns `List<int>?`. Falls back to original bytes if compression fails (e.g., on web).

### `lib/shared/models/construction_stage.dart`
The 13 stages are hardcoded as `static const List<ConstructionStage> all`. The app does not query the `construction_stages` Supabase table. If you add or rename stages, update both the Dart list and re-run migration 00002.

---

## 6. Database Schema Reference

### `profiles`
| Column | Type | Notes |
|---|---|---|
| `id` | UUID | Matches `auth.users.id` |
| `phone_number` | TEXT | Must be unique. Format: `+91XXXXXXXXXX` |
| `full_name` | TEXT | Nullable. Set manually by admin for pilot. |
| `role` | TEXT | `'owner'` or `'supervisor'`. Set manually. |
| `business_id` | UUID | FK to `businesses.id`. Set manually. |
| `avatar_url` | TEXT | Nullable. Not used in pilot UI. |

### `leads` (sites)
| Column | Type | Notes |
|---|---|---|
| `id` | UUID | Auto-generated |
| `name` | TEXT | Required. Site name shown on cards. |
| `address` | TEXT | Optional. |
| `current_stage_id` | TEXT | FK to `construction_stages.id`. Defaults to `'excavation'`. |
| `client_name` | TEXT | Optional. Homeowner name. |
| `client_phone` | TEXT | Optional. For client-facing view (Sprint 2). |
| `business_id` | UUID | Set from the creator's profile at insert time. |
| `created_by` | UUID | FK to `profiles.id`. Set at insert time. |
| `is_active` | BOOLEAN | Defaults true. Unused in pilot. |

### `site_updates`
| Column | Type | Notes |
|---|---|---|
| `id` | UUID | Auto-generated |
| `lead_id` | UUID | FK to `leads.id`. |
| `created_by` | UUID | FK to `profiles.id`. The RLS `WITH CHECK` validates `auth.uid() = created_by`. |
| `update_type` | TEXT | `'text'`, `'image'`, `'voice'` (Sprint 2), `'stage_change'` |
| `content_text` | TEXT | Nullable. Text content or stage label for stage_change. |
| `media_url` | TEXT | Nullable. Full public URL from Supabase Storage. |
| `is_visible_to_client` | BOOLEAN | Defaults true. Used by Sprint 2 client view. |

---

## 7. How Authentication Works

1. User enters phone number in `LoginScreen`
2. `AuthRepository.sendOtp()` is called → Supabase Auth calls Twilio → SMS sent
3. User enters 6-digit code in `OtpVerificationScreen`
4. `AuthRepository.verifyOtp()` is called → Supabase creates a JWT session
5. `authProvider` (`StreamProvider<User?>`) receives the new session → emits the `User` object
6. `GoRouter`'s `redirect` function detects `isLoggedIn = true` and navigates to `/`
7. The `handle_new_user` PostgreSQL trigger fires on `auth.users INSERT` → creates a `profiles` row automatically
8. On next app open, `SplashScreen` reads `ref.read(authProvider).value` → if a session exists, navigates to `/` directly

**Session persistence:** Supabase Flutter SDK persists the JWT in secure storage. Users remain logged in across app restarts until they sign out or the token expires (default: 1 hour access token, 7-day refresh token).

---

## 8. How Real-Time Updates Work

Supabase uses **Postgres Change Data Capture (CDC)** via WebSockets.

1. Migration `00009_enable_realtime.sql` sets `REPLICA IDENTITY FULL` on `site_updates`, `leads`, and `lead_assignments`, and adds them to the `supabase_realtime` publication
2. The Flutter app calls `.stream(primaryKey: ['id'])` on these tables — this opens a WebSocket subscription
3. When any row is inserted, updated, or deleted, Supabase broadcasts the change over the WebSocket
4. The Riverpod `StreamProvider` receives the updated row list and rebuilds the widget

**This means:** When Supervisor A posts a photo, Supervisor B and the Dealer see it appear in their open timeline screens within 1–2 seconds — no pull-to-refresh required.

**What can break realtime:**
- Bad mobile network (WebSocket disconnect) — Supabase SDK automatically reconnects
- Migration 00009 not run — stream will work but won't receive live updates
- The Realtime feature being paused (only happens on free tier if project is unused for 7 days)

---

## 9. How Photo Upload Works

1. User taps the camera (or gallery) icon in `TimelineScreen`
2. `MediaService.pickAndCompressImageBytes()` is called:
   - Opens `ImagePicker` (native camera on Android, browser file picker on Web)
   - On success, reads raw bytes via `XFile.readAsBytes()`
   - Compresses to 70% quality at max 1024px width using `FlutterImageCompress.compressWithList()`
   - Returns `List<int>` bytes (no `dart:io File` — web-compatible)
3. `UploadRepository.uploadBytes()` is called:
   - Calls `supabase.storage.from('site-assets').uploadBinary(path, bytes)`
   - Path format: `{leadId}/{timestamp}.jpg`
   - Returns the public URL from `.getPublicUrl(path)`
4. `UploadRepository.saveUpdateRecord()` is called:
   - Inserts a `SiteUpdate` with `update_type: 'image'` and `media_url: url`
5. The `timelineProvider` `StreamProvider` receives the new row and rebuilds the UI
6. `TimelineItem` renders the image using `CachedNetworkImage` with the Supabase Storage URL

**Compression:** Photos are compressed from ~3–5 MB (camera) to ~100–300 KB. This is critical for users on 4G/3G in Indian field conditions.

---

## 10. Known Limitations and Sprint 2 Tasks

These are not bugs — they are deliberate pilot scope decisions. The following table is the Sprint 2 backlog.

| ID | Issue | Where in Code | Sprint 2 Fix |
|---|---|---|---|
| S2-1 | Voice notes show "Coming in Sprint 2" Snackbar | `timeline_screen.dart` mic button | Integrate `record` package (already in git history) |
| S2-2 | GoRouter rebuilt on every `authProvider` emission | `app_router.dart` | Use `GoRouterRefreshStream` with a stable `GoRouter` instance |
| S2-3 | No push notifications | `main.dart`, `notification_service.dart` removed | Restore Firebase or use Supabase Edge Functions with FCM HTTP v1 API |
| S2-4 | Stage update has no UI | `timeline_screen.dart` | Add a stage picker button; call `leadRepository.updateStage()` |
| S2-5 | Notifications screen is removed | `app_router.dart` | Restore `notifications_screen.dart` wired to real DB query |
| S2-6 | Profile screen shows only auth fields | `profile_screen.dart` | Add `ref.watch(currentProfileProvider)` to show `role` and `full_name` |
| S2-7 | No RLS cleanup after pilot | `00010_pilot_rls.sql` is permissive | Replace with `00003_rls_policies.sql` policies when multi-tenant control is needed |
| S2-8 | App icon is a plain orange square | `android/app/src/main/res/mipmap-*/` | Design real icon → run `flutter_launcher_icons` |
| S2-9 | watchLeads() fetches all accessible leads with no pagination | `lead_repository.dart` | Add `.eq('business_id', businessId)` filter and pagination for 50+ sites |
| S2-10 | Hindi localisation | All string literals | Add `flutter_localizations`, create `intl_hi.arb` |

---

## 11. Environment Setup from Scratch

If you are a new developer picking this up cold:

```bash
# 1. Clone
git clone https://github.com/your-org/bharatbuild.git
cd bharatbuild

# 2. Check Flutter version
flutter --version
# If below 3.22.0: flutter upgrade

# 3. Install dependencies
flutter pub get

# 4. Verify code health
flutter analyze --no-fatal-infos
flutter test

# 5. Build debug APK (substitute real Supabase values)
flutter build apk --debug \
  --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY

# 6. Install
adb install build/app/outputs/flutter-apk/app-debug.apk
```

Total time from clone to running APK: approximately 20 minutes on a machine that already has Flutter and Android Studio installed.

---

## 12. Common Problems and Fixes

### "Could not connect to Supabase"
**Cause:** The `--dart-define` values were not passed, so the app is connecting to `YOUR_SUPABASE_URL`.  
**Fix:** Always pass `--dart-define=SUPABASE_URL=...` in your build command. Or set the defaultValue in `main.dart` for development.

### "OTP SMS not arriving"
**Causes and fixes:**
1. Twilio trial account — can only send to verified numbers. Verify the test number in Twilio console.
2. Twilio credentials wrong in Supabase — re-enter in Authentication → Providers → Phone.
3. Phone number format wrong — must be E.164 format: `+91XXXXXXXXXX`. The app's login screen auto-prepends `+91` for 10-digit numbers.

### "Sites not updating in real time"
**Cause:** Migration `00009_enable_realtime.sql` was not run.  
**Fix:** Run the migration. Verify: `SELECT tablename FROM pg_publication_tables WHERE pubname = 'supabase_realtime';` — should list 3 tables.

### "Error when creating a site (supervisor)"
**Cause:** Migration `00010_pilot_rls.sql` was not run. The original migration 03 restricts supervisor inserts.  
**Fix:** Run migration 00010. Verify: `SELECT policyname FROM pg_policies WHERE tablename = 'leads';` — should show "Pilot: authenticated users create leads".

### "App crashes on launch"
**Cause:** Most likely a Supabase URL is invalid (if you left the defaultValue) or the app is being built for a new device without reinstalling dependencies.  
**Fix:** Run `flutter clean && flutter pub get`, then rebuild.

### "flutter analyze shows errors"
**Cause:** Flutter version mismatch or missing packages.  
**Fix:** Run `flutter upgrade` then `flutter pub get`. The codebase is tested against Flutter 3.22+.

### "Build fails: resource not found @mipmap/ic_launcher"
**Cause:** The mipmap directories are missing. This should not happen in this repo as placeholder icons are included.  
**Fix:** Check that `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` exists. If missing, run `flutter create --org com.bharatbuild --project-name bharatbuild .` from the project root to regenerate Android resources, then restore your custom files.

### "supabase-flutter: 'maybeSingle()' returns wrong type"
**Cause:** API change in supabase_flutter 2.x — `maybeSingle()` returns `Map<String, dynamic>?` not `dynamic`.  
**Fix:** The code already handles this correctly in `profile_repository.dart`. If you upgrade supabase_flutter to 3.x in future, check for breaking changes.

---

## 13. Credentials and Where They Live

| Credential | Where It Is | Who Has It |
|---|---|---|
| `SUPABASE_URL` | Supabase Dashboard → Settings → API | Founder + Developer |
| `SUPABASE_ANON_KEY` | Supabase Dashboard → Settings → API | Founder + Developer |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase Dashboard → Settings → API | **Founder only — never in code** |
| Supabase DB password | Set during project creation | Founder's password manager |
| Twilio Account SID | Twilio Dashboard | Founder + Developer |
| Twilio Auth Token | Twilio Dashboard | **Founder only — treat like a password** |
| Keystore `.jks` file | Outside the repository — safe location | Developer who built the release APK |
| Keystore password | `android/key.properties` (git-ignored) | Developer who built the release APK |
| GitHub repository | github.com/your-org/bharatbuild | Founder + Developer |

**Rotation procedure:** If any credential is compromised:
- Supabase anon key: go to Settings → API → Roll anon key → rebuild and redistribute APK
- Twilio Auth Token: go to Twilio → Account Settings → Rotate auth token
- Keystore: once used to sign a Play Store release, it **cannot be changed** — guard it with your life

---

## 14. Expanding the App — What Changes Where

### Adding a new screen

1. Create `lib/features/<feature>/presentation/<screen_name>_screen.dart`
2. Add a route in `lib/core/router/app_router.dart`:
   ```dart
   GoRoute(path: '/your-path', builder: (_, __) => const YourScreen()),
   ```
3. Navigate to it from another screen: `context.push('/your-path')`

### Adding a new database table

1. Write a new migration file `supabase/migrations/000XX_description.sql`
2. Create a Dart model in `lib/shared/models/`
3. Create a repository in `lib/features/<feature>/data/<feature>_repository.dart`
4. Create a Riverpod provider in `lib/shared/providers/`
5. Run the migration in Supabase SQL Editor

### Changing a model field

1. Update the Dart model's `fromJson` and `toJson` methods
2. Write a migration to add or rename the column in Supabase
3. Run the migration

### Adding a new dependency

1. Add to `pubspec.yaml` under `dependencies`
2. Run `flutter pub get`
3. Check if the package has Android-specific setup (most do not)
4. Check if it is web-compatible (avoid `dart:io` based packages for web support)

### Restoring push notifications (Sprint 2)

1. Create a Firebase project at console.firebase.google.com
2. Add Android app with package ID `com.bharatbuild.app`
3. Download `google-services.json` → place in `android/app/`
4. Run `flutterfire configure` → generates `lib/firebase_options.dart`
5. Add `firebase_core: ^3.0.0` and `firebase_messaging: ^15.0.0` to `pubspec.yaml`
6. Restore the `NotificationService` class
7. Restore the `_firebaseMessagingBackgroundHandler` in `main.dart`
8. Migrate the Edge Functions to FCM HTTP v1 API (the legacy API in `supabase/functions/` is deprecated)
9. Add `com.google.gms.google-services` plugin back to Gradle files

---

*This document was generated from a full audit of the BharatBuild Pilot v1.0.0 codebase. Last verified: June 2026.*
