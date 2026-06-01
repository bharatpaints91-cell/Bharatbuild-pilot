import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

serve(async (req) => {
  const { record } = await req.json()
  
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
  )

  const { data: tokens } = await supabase
    .from('device_tokens')
    .select('token')
    .eq('user_id', record.user_id)

  const fcmTokens = tokens?.map(t => t.token) || []

  if (fcmTokens.length > 0) {
    await fetch('https://fcm.googleapis.com/fcm/send', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `key=${Deno.env.get('FCM_SERVER_KEY')}`,
      },
      body: JSON.stringify({
        registration_ids: fcmTokens,
        notification: {
          title: "New Site Assigned",
          body: "You have been added to a new construction site.",
        },
        data: { lead_id: record.lead_id, type: "assignment" }
      }),
    })
  }

  return new Response(JSON.stringify({ status: 'ok' }), { headers: { 'Content-Type': 'application/json' } })
})