-- =============================================================
-- PILOT RLS — Simplified for Bharat Paints 7-day pilot
-- Any authenticated user can create, read, and update leads and
-- site updates. No role-based restrictions for the pilot phase.
-- REPLACE with full role-based policies before general rollout.
-- =============================================================

-- Drop the original restrictive policies
DROP POLICY IF EXISTS "Owners see all business leads" ON leads;
DROP POLICY IF EXISTS "Assigned users see leads" ON leads;
DROP POLICY IF EXISTS "Team can view updates for assigned leads" ON site_updates;
DROP POLICY IF EXISTS "Team can insert updates for assigned leads" ON site_updates;
DROP POLICY IF EXISTS "Clients see visible updates" ON site_updates;

-- LEADS: any authenticated user can read and create
CREATE POLICY "Pilot: authenticated users read leads"
ON leads FOR SELECT
TO authenticated
USING (true);

CREATE POLICY "Pilot: authenticated users create leads"
ON leads FOR INSERT
TO authenticated
WITH CHECK (true);

CREATE POLICY "Pilot: authenticated users update leads"
ON leads FOR UPDATE
TO authenticated
USING (true);

-- SITE UPDATES: any authenticated user can read and insert
CREATE POLICY "Pilot: authenticated users read updates"
ON site_updates FOR SELECT
TO authenticated
USING (true);

CREATE POLICY "Pilot: authenticated users insert updates"
ON site_updates FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = created_by);

-- CONSTRUCTION STAGES: public read
ALTER TABLE construction_stages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read stages"
ON construction_stages FOR SELECT
USING (true);

-- PROFILES: users manage their own
-- (policies already exist from migration 00003, keeping them)
