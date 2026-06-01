-- ENABLE RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE site_updates ENABLE ROW LEVEL SECURITY;
ALTER TABLE device_tokens ENABLE ROW LEVEL SECURITY;

-- PROFILES
CREATE POLICY "Users can view own profile" ON profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);

-- LEADS
CREATE POLICY "Owners see all business leads" ON leads FOR ALL USING (
    EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'owner' AND business_id = leads.business_id)
);
CREATE POLICY "Assigned users see leads" ON leads FOR SELECT USING (
    EXISTS (SELECT 1 FROM lead_assignments WHERE user_id = auth.uid() AND lead_id = leads.id)
);

-- SITE UPDATES
CREATE POLICY "Team can view updates for assigned leads" ON site_updates FOR SELECT USING (
    EXISTS (SELECT 1 FROM lead_assignments WHERE user_id = auth.uid() AND lead_id = site_updates.lead_id) OR
    EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'owner' AND business_id = (SELECT business_id FROM leads WHERE id = lead_id))
);
CREATE POLICY "Team can insert updates for assigned leads" ON site_updates FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM lead_assignments WHERE user_id = auth.uid() AND lead_id = site_updates.lead_id) OR
    EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'owner')
);
CREATE POLICY "Clients see visible updates" ON site_updates FOR SELECT USING (
    is_visible_to_client = true AND 
    EXISTS (SELECT 1 FROM leads l JOIN profiles p ON p.phone_number = l.client_phone WHERE l.id = site_updates.lead_id AND p.id = auth.uid())
);

-- DEVICE TOKENS
CREATE POLICY "Users manage own tokens" ON device_tokens FOR ALL USING (auth.uid() = user_id);