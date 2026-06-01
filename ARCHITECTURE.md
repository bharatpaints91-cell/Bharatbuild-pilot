# MVP System Architecture

## High-Level Flow
1. **Mobile Frontend (Flutter):** Captures user input (Camera/Mic).
2. **Backend (Supabase):** Handles Auth, Database, and Realtime sync.
3. **Storage (Supabase Storage):** Stores compressed media.
4. **Notifications (FCM + Edge Functions):** Triggers alerts based on DB changes.

## Frontend Architecture
- **Framework:** Flutter (Android focused).
- **State Management:** Riverpod (AsyncNotifier for real-time streams).
- **Navigation:** GoRouter (Deep linking for notifications).

## Backend Architecture
- **Database:** PostgreSQL on Supabase.
- **Auth:** Supabase GoTrue (Phone OTP).
- **Serverless:** Supabase Edge Functions (TypeScript) for notification logic.

## Realtime Architecture
- **Postgres CDC (Change Data Capture):** The app subscribes to the `site_updates` table. New rows are pushed via WebSockets to all assigned users.

## Storage Architecture
- **Bucket:** `site-assets`.
- **Strategy:** Client-side JPEG compression (70% quality) before upload to optimize for Indian 4G/3G speeds.

## Notification Architecture
- **Trigger:** Database Webhook on `INSERT` in `site_updates`.
- **Worker:** Edge Function sends payload to Firebase Cloud Messaging (FCM).