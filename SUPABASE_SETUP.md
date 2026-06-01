# Supabase Setup Guide for BharatBuild

1. **SQL Execution:**
   - Run `migrations.sql` in the Supabase SQL Editor.
   - Run `seed_data.sql` to populate construction stages.
   - Run `rls_policies.sql` to secure tables.
   - Run `storage_policies.sql` to initialize buckets.
   - Run `triggers.sql`, `indexes.sql`, and `device_token_functions.sql`.

2. **Edge Functions Deployment:**
   - Install Supabase CLI.
   - Run `supabase functions deploy notify-on-update`.
   - Run `supabase functions deploy assignment-notification`.

3. **Webhooks Setup:**
   - Go to Database -> Webhooks in Supabase Dashboard.
   - **Update Webhook:** Enable for `site_updates` table (INSERT). Target: `notify-on-update` function.
   - **Assignment Webhook:** Enable for `lead_assignments` table (INSERT). Target: `assignment-notification` function.

4. **Environment Variables:**
   - Set `FCM_SERVER_KEY` in Supabase Secrets for FCM integration.

5. **Auth Configuration:**
   - Enable Phone Auth in Authentication -> Providers.
   - Set up your SMS provider (Twilio or MessageBird).