# Required Secrets & Environment Variables Checklist

## Frontend Environment Variables (.env)

Add these to your `.env` file and Netlify/Vercel environment variables:

```bash
# Supabase
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key-here

# Google Analytics (Optional but recommended)
VITE_GA_MEASUREMENT_ID=G-XXXXXXXXXX
```

## Supabase Edge Functions Secrets

Add these through the Supabase Dashboard → Edge Functions → Secrets:

### 1. Email (Resend) - REQUIRED
```bash
RESEND_API_KEY=re_xxxxxxxxxxxx
```
**Setup:**
- Create account at https://resend.com
- Verify domain: certifiednutralabs.com
- Generate API key
- Add to Supabase secrets

**Status:** Already configured per previous implementation

---

### 2. SMS/WhatsApp (Twilio) - REQUIRED
```bash
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_PHONE_NUMBER=+1234567890
TWILIO_WHATSAPP_NUMBER=whatsapp:+1234567890
```
**Setup:**
- Create account at https://twilio.com/console
- Get Account SID and Auth Token from dashboard
- Purchase phone number with SMS capability
- For WhatsApp: Apply for WhatsApp Business API access (optional)
- Add all secrets to Supabase Edge Functions

**Used by:** `send-sms-notification` function, `capture-lead` function

---

### 3. AI Chatbot (OpenAI) - REQUIRED
```bash
OPENAI_API_KEY=sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```
**Setup:**
- Create account at https://platform.openai.com
- Navigate to API Keys section
- Create new secret key
- Add to Supabase Edge Functions secrets

**Used by:** `ai-chat` function

**Note:** The chatbot has built-in FDA/FTC compliance guardrails to prevent disease claims.

---

### 4. Calendly Integration (Optional)
Update the Calendly links in:
- `src/components/StickyCTABar.tsx`
- `src/pages/Home.tsx`

Replace `https://calendly.com/certifiednutralabs` with your actual Calendly booking URL.

---

## How to Add Secrets to Supabase

### Via Dashboard:
1. Go to Supabase Dashboard
2. Select your project
3. Navigate to Edge Functions → Secrets
4. Click "New Secret"
5. Enter name and value
6. Deploy

### Via CLI (Alternative):
```bash
supabase secrets set RESEND_API_KEY=re_xxxx
supabase secrets set TWILIO_ACCOUNT_SID=ACxxxx
supabase secrets set TWILIO_AUTH_TOKEN=xxxx
supabase secrets set TWILIO_PHONE_NUMBER=+1234567890
supabase secrets set OPENAI_API_KEY=sk-xxxx
```

---

## Testing Your Configuration

### Test Lead Capture (with email/SMS):
```bash
curl -X POST https://your-project.supabase.co/functions/v1/capture-lead \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "phone": "+1234567890",
    "company": "Test Co",
    "formType": "quote",
    "metadata": {
      "product_type": "Capsules",
      "est_volume": "5-10k"
    }
  }'
```

Expected result:
- Email sent to sales@certifiednutralabs.com
- Confirmation email sent to test@example.com
- SMS sent to +1234567890 (if Twilio configured)
- Lead created in database

### Test AI Chat:
```bash
curl -X POST https://your-project.supabase.co/functions/v1/ai-chat \
  -H "Content-Type: application/json" \
  -d '{
    "message": "What is your minimum order quantity?",
    "sessionId": "test_123"
  }'
```

Expected result:
- Response about MOQ (5,000-10,000 units typically)
- Conversation saved to database

### Test SMS:
```bash
curl -X POST https://your-project.supabase.co/functions/v1/send-sms-notification \
  -H "Content-Type: application/json" \
  -d '{
    "to": "+1234567890",
    "message": "Test message from Certified Nutra Labs",
    "channel": "sms"
  }'
```

Expected result:
- SMS delivered to phone number
- Notification logged in database

---

## Cost Estimates (Monthly)

### Low Volume (50 leads/month):
- **Resend Email:** Free tier (100/day = 3,000/month)
- **Twilio SMS:** $0.0079 per SMS × 100 = $0.79
- **OpenAI:** ~$1-2 for 100 chat messages (GPT-4o-mini)
- **Total:** ~$3-5/month

### Medium Volume (200 leads/month):
- **Resend Email:** $10/month (50,000/month)
- **Twilio SMS:** $0.0079 per SMS × 400 = $3.16
- **OpenAI:** ~$5-10 for 500 chat messages
- **Total:** ~$20-25/month

### High Volume (1000 leads/month):
- **Resend Email:** $50/month (500,000/month)
- **Twilio SMS:** $0.0079 per SMS × 2000 = $15.80
- **OpenAI:** ~$20-40 for 2500 chat messages
- **Total:** ~$90-110/month

---

## Security Notes

1. **Never commit secrets** to git repository
2. **Rotate keys** every 90 days
3. **Use separate keys** for development and production
4. **Monitor usage** to detect anomalies
5. **Enable rate limiting** on edge functions if possible

---

## Support Resources

- **Supabase Docs:** https://supabase.com/docs/guides/functions/secrets
- **Resend Docs:** https://resend.com/docs
- **Twilio Docs:** https://www.twilio.com/docs/sms
- **OpenAI Docs:** https://platform.openai.com/docs

---

**Last Updated:** January 2026
**Status:** Ready for production pending API configuration
