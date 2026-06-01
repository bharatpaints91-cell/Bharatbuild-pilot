-- SITE ASSETS BUCKET
INSERT INTO storage.buckets (id, name, public) VALUES ('site-assets', 'site-assets', true);

CREATE POLICY "Authenticated users can upload assets" ON storage.objects
FOR INSERT TO authenticated WITH CHECK (bucket_id = 'site-assets');

CREATE POLICY "Public read access for assets" ON storage.objects
FOR SELECT TO authenticated USING (bucket_id = 'site-assets');