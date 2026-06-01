-- =============================================================
-- Enable Supabase Realtime (Postgres CDC) on key tables
-- Must be run AFTER all tables are created.
-- =============================================================

-- Set REPLICA IDENTITY so UPDATE/DELETE payloads include old values
ALTER TABLE site_updates  REPLICA IDENTITY FULL;
ALTER TABLE leads         REPLICA IDENTITY FULL;
ALTER TABLE lead_assignments REPLICA IDENTITY FULL;

-- Add tables to the realtime publication
ALTER PUBLICATION supabase_realtime ADD TABLE site_updates;
ALTER PUBLICATION supabase_realtime ADD TABLE leads;
ALTER PUBLICATION supabase_realtime ADD TABLE lead_assignments;
