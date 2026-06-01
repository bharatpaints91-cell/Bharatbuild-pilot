# BharatBuild — Pilot Launch Checklist

**Pilot:** Bharat Paints, Zirakpur  
**Users:** 1 Dealer (owner) + 5 Site Supervisors  
**Duration:** 7 days  
**Goal:** Validate that supervisors will post updates daily and the dealer finds it valuable

Print this checklist and physically tick each item before going live.

---

## Pre-Launch: Developer Checklist (Day 0)

### Backend

- [ ] **1.1** Supabase project created with region set to ap-south-1 (Mumbai)
- [ ] **1.2** Migration `00001_init_schema.sql` executed — no errors
- [ ] **1.3** Migration `00002_seed_stages.sql` executed — 13 rows returned
- [ ] **1.4** Migration `00003_rls_policies.sql` executed — no errors
- [ ] **1.5** Migration `00004_storage_policies.sql` executed — `site-assets` bucket created
- [ ] **1.6** Migration `00005_triggers.sql` executed — no errors
- [ ] **1.7** Migration `00006_indexes.sql` executed — no errors
- [ ] **1.8** Migration `00007_device_token_fn.sql` executed — no errors
- [ ] **1.9** Migration `00008_auto_profile_trigger.sql` executed — no errors
- [ ] **1.10** Migration `00009_enable_realtime.sql` executed — no errors
- [ ] **1.11** Migration `00010_pilot_rls.sql` executed — no errors
- [ ] **1.12** Verify: `SELECT COUNT(*) FROM construction_stages;` returns `13`
- [ ] **1.13** `site-assets` storage bucket is **Public**
- [ ] **1.14** Phone Auth enabled in Supabase → Twilio credentials entered and saved
- [ ] **1.15** OTP delivery tested: sent to developer's own phone, SMS arrived within 30 seconds
- [ ] **1.16** Auto-profile trigger tested: signed up test account, row appeared in `profiles` table
- [ ] **1.17** Supabase Project URL and anon key copied and stored in password manager

### Application Build

- [ ] **2.1** `flutter pub get` ran without errors
- [ ] **2.2** `flutter analyze --no-fatal-infos` shows zero errors
- [ ] **2.3** `flutter test` all tests pass
- [ ] **2.4** Debug APK built with correct `SUPABASE_URL` and `SUPABASE_ANON_KEY`
- [ ] **2.5** APK file size confirmed under 40 MB
- [ ] **2.6** APK installed on developer's personal Android device

### End-to-End Test (on the developer's device)

- [ ] **3.1** App opens → splash screen shows → navigates to login screen
- [ ] **3.2** Enter developer's own phone number → tap Get OTP → SMS arrives
- [ ] **3.3** Enter OTP code → reaches the Sites screen (empty state message)
- [ ] **3.4** Tap **+ New Site** → fill in site name → tap **Create Site** → site appears in list
- [ ] **3.5** Tap the site card → timeline opens
- [ ] **3.6** Tap camera icon → take a photo → photo appears in timeline
- [ ] **3.7** Tap edit icon → type a text note → tap Post → note appears in timeline
- [ ] **3.8** Tap gallery icon → select photo from gallery → photo appears in timeline
- [ ] **3.9** Open same timeline on a **second device** → confirm real-time: post from first device, appears on second within 5 seconds
- [ ] **3.10** Tap profile icon → phone number shows correctly
- [ ] **3.11** Tap logout → returns to login screen
- [ ] **3.12** Sign in again without re-entering OTP — if the session persists (within 1 hour), this is correct
- [ ] **3.13** Invalid phone number (e.g., "12345") shows an error message, does not call Supabase

### Security

- [ ] **4.1** `git status android/key.properties` shows the file is untracked (not in git)
- [ ] **4.2** No `firebase_options.dart` file exists in the repository
- [ ] **4.3** `grep -r "service_role" lib/` returns no results
- [ ] **4.4** The `.jks` keystore file is saved outside the repository folder

---

## Launch Day: Onboarding Checklist (Day 1)

### APK Distribution

- [ ] **5.1** APK file sent to dealer via WhatsApp
- [ ] **5.2** APK file sent to all 5 supervisors via WhatsApp
- [ ] **5.3** Dealer has successfully installed the APK
- [ ] **5.4** At least 3 supervisors have successfully installed the APK

### User Accounts

- [ ] **5.5** Create business record in Supabase:
  ```sql
  INSERT INTO businesses (name) VALUES ('Bharat Paints – Zirakpur Pilot');
  ```
- [ ] **5.6** Dealer has signed up via OTP — row visible in `profiles` table
- [ ] **5.7** Dealer's profile updated: `role = 'owner'`, `business_id` set, `full_name` set
- [ ] **5.8** Supervisor 1 signed up and profile updated
- [ ] **5.9** Supervisor 2 signed up and profile updated
- [ ] **5.10** Supervisor 3 signed up and profile updated
- [ ] **5.11** Supervisor 4 signed up and profile updated
- [ ] **5.12** Supervisor 5 signed up and profile updated
- [ ] **5.13** Verify: `SELECT full_name, role FROM profiles ORDER BY role;` shows 1 owner and 5 supervisors

### Live Handoff Test

- [ ] **5.14** Dealer creates the first real site from their device
- [ ] **5.15** A supervisor opens the site timeline and can see it
- [ ] **5.16** Supervisor posts a photo from their device
- [ ] **5.17** Dealer's phone shows the photo in the timeline within 5 seconds (no refresh needed)
- [ ] **5.18** Confirm photo is stored in Supabase Storage (Dashboard → Storage → site-assets)
- [ ] **5.19** Dealer confirms they can see the update without any technical assistance

---

## During Pilot: Daily Monitoring Checklist (Days 2–7)

Run these checks each morning:

### Activity Check

- [ ] **6.1** At least one supervisor logged in today:
  ```sql
  SELECT COUNT(*) FROM auth.users
  WHERE last_sign_in_at > NOW() - INTERVAL '24 hours';
  ```
- [ ] **6.2** At least one site update posted today:
  ```sql
  SELECT COUNT(*) FROM site_updates
  WHERE created_at > NOW() - INTERVAL '24 hours';
  ```

### Health Check

- [ ] **6.3** Storage usage is under 500 MB (Settings → Usage)
- [ ] **6.4** No error reports from users (check in with pilot users directly)
- [ ] **6.5** Twilio SMS credit balance is above $5 (Twilio dashboard → Billing)

### Weekly Summary Query (run at end of pilot)

```sql
SELECT
  l.name             AS site_name,
  COUNT(su.id)       AS total_updates,
  SUM(CASE WHEN su.update_type = 'image' THEN 1 ELSE 0 END) AS photos,
  SUM(CASE WHEN su.update_type = 'text'  THEN 1 ELSE 0 END) AS text_notes,
  MAX(su.created_at) AS last_update
FROM leads l
LEFT JOIN site_updates su ON su.lead_id = l.id
GROUP BY l.name
ORDER BY total_updates DESC;
```

---

## Pilot Success Criteria

The pilot is considered successful if, after 7 days, **all three** criteria are met:

| Criterion | Target | How to Measure |
|---|---|---|
| All supervisors active | 5/5 logged in at least once | `SELECT COUNT(DISTINCT created_by) FROM site_updates;` |
| Update frequency | ≥ 3 updates per site per week | Run the weekly summary query above |
| Dealer satisfaction | Dealer says "I would use this every day" | Direct conversation |

If any criterion is not met, do not expand the pilot until the root cause is addressed.

---

## Post-Pilot Decision Checklist

After the 7-day pilot, make one of these decisions:

### If pilot succeeded — expand:

- [ ] Identify 10 more sites for the next cohort
- [ ] Brief the developer on Sprint 2 features: push notifications, voice notes, stage update button
- [ ] Consider upgrading to Supabase Pro ($25/month) if storage is above 400 MB
- [ ] Plan the Play Store submission for wider distribution

### If pilot had issues — diagnose:

- [ ] Low usage: Interview 2 supervisors — was the phone not charged, no internet on site, or found the app confusing?
- [ ] Photo upload failures: Check Supabase Storage logs for error messages
- [ ] OTP not arriving: Check Twilio Monitor logs for delivery failures
- [ ] App crashes: Ask users to describe what they were doing when the app stopped

---

## Emergency Contacts and Escalation

| Issue | Who to Contact | Action |
|---|---|---|
| OTP not arriving | Twilio support: twilio.com/help | Check Monitor logs first |
| App crashes on all devices | Developer | Share exact steps to reproduce |
| Database error in SQL | Supabase support: supabase.com/support | Share the error message text |
| Storage full | Supabase dashboard | Upgrade to Pro plan |
| User forgot their phone number | Supabase Auth → Users → find by any method | Cannot recover; user creates new account |
