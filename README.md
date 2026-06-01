# 🏗️ BharatBuild — Pilot Version

> 7-day pilot for Bharat Paints dealers and contractors.
> Firebase-free. Supabase-only. Android APK.

## What This Version Does

| Feature | Status |
|---|---|
| OTP Phone Login | ✅ |
| Site Creation | ✅ |
| Site List (real-time) | ✅ |
| Site Timeline | ✅ |
| Photo Upload | ✅ |
| Text Notes | ✅ |
| Stage Tracking | ✅ |
| Push Notifications | ❌ Removed for pilot |
| Voice Notes | ❌ Sprint 2 |

## Quick Start (Developer)

### 1. Get dependencies

```bash
flutter pub get
```

### 2. Set up Supabase

1. Create project at [supabase.com](https://supabase.com) (free tier)
2. Run SQL migrations in order — see `supabase/migrations/`
3. Enable Phone Auth → set up Twilio
4. Copy Project URL and anon key

### 3. Build debug APK

```bash
flutter build apk --debug \
  --dart-define=SUPABASE_URL=https://your-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

APK output: `build/app/outputs/flutter-apk/app-debug.apk`

### 4. Install on device

```bash
adb install build/app/outputs/flutter-apk/app-debug.apk
```

Or share APK via WhatsApp/Drive for sideloading.

## Supabase Migrations (run in order)

```
00001_init_schema.sql
00002_seed_stages.sql
00003_rls_policies.sql        (original — will be partially overridden)
00004_storage_policies.sql
00005_triggers.sql
00006_indexes.sql
00007_device_token_fn.sql
00008_auto_profile_trigger.sql
00009_enable_realtime.sql
00010_pilot_rls.sql           ← PILOT: simplified open policies
```

## One Remaining Manual Step

The app icon is missing. Run after `flutter pub get`:

```bash
# 1. Add to pubspec.yaml dev_dependencies:
#    flutter_launcher_icons: ^0.13.1
# 2. Create assets/icon/icon.png (any 1024x1024 PNG)
# 3. Run:
flutter pub run flutter_launcher_icons
```

Without this, the build will use Flutter's default blue icon. The app still works.

## Pilot Users Setup (Supabase SQL Editor)

```sql
-- Create the business
INSERT INTO businesses (name) VALUES ('Bharat Paints – Pilot');

-- After each user signs up via OTP, set their business:
UPDATE profiles
SET business_id = (SELECT id FROM businesses WHERE name = 'Bharat Paints – Pilot'),
    full_name = 'Dealer Name',
    role = 'owner'
WHERE phone_number = '+919876543210';
```
