CREATE OR REPLACE FUNCTION upsert_device_token(fcm_token TEXT, device_platform TEXT)
RETURNS VOID AS $$
BEGIN
    INSERT INTO device_tokens (user_id, token, platform, last_seen)
    VALUES (auth.uid(), fcm_token, device_platform, NOW())
    ON CONFLICT (token) DO UPDATE
    SET last_seen = NOW(), user_id = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;