# Strikkly Lead Recovery System (v1)

## Setup (about 20 min)
1. **Supabase:** paste `schema.sql` into the SQL Editor and run. Edit the `business_config` row (business name, your email, Cal.com link).
2. **n8n (local):** copy `.env.example` to `.env`, fill it in, start n8n with the command inside that file.
3. **Public URL:** Twilio and Cal.com must reach your laptop. Run `cloudflared tunnel --url http://localhost:5678` (or ngrok) and start n8n with `WEBHOOK_URL=<that https url>`.
4. **Import** the 4 files in `workflows/` (n8n -> Import from file), then **activate** all four.
5. **Twilio:** number -> Messaging -> "A message comes in" -> Webhook POST `<url>/webhook/strikkly-sms`.
6. **Cal.com:** Settings -> Developer -> Webhooks -> `<url>/webhook/strikkly-booking`, event "Booking created".
7. **Test:** `curl -X POST <url>/webhook/strikkly-lead -H 'Content-Type: application/json' -d '{"name":"Test","phone":"YOUR_VERIFIED_NUMBER","email":"you@example.com","service":"roof leak","consent":true}'`

## Notes
- Resend's `onboarding@resend.dev` only delivers to your own account email until you verify a domain.
- Twilio trial can only text verified numbers. US delivery to real leads needs A2P 10DLC registration (per client business).
- Tables to watch: `leads` (status, cadence_step, next_touch_at) and `messages` (full conversation log).
- Rotate any keys that were pasted into chat once testing is done.

## Flow
01 intake -> instant SMS + email (<60s, quiet hours respected) -> 02 AI agent handles replies and sends booking link -> 03 booking marks lead booked and confirms -> 04 cadence engine follows up every 5 min on leads that stay silent (14 days, then marks cold).
