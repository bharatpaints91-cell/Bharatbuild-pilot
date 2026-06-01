CREATE INDEX idx_leads_business_id ON leads(business_id);
CREATE INDEX idx_site_updates_lead_id ON site_updates(lead_id);
CREATE INDEX idx_lead_assignments_lead_id ON lead_assignments(lead_id);
CREATE INDEX idx_lead_assignments_user_id ON lead_assignments(user_id);
CREATE INDEX idx_profiles_business_id ON profiles(business_id);
CREATE INDEX idx_device_tokens_user_id ON device_tokens(user_id);