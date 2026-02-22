# API Documentation - Certified Nutra Labs Automation System

## Edge Functions

### 1. capture-lead

**Endpoint:** `POST /functions/v1/capture-lead`

**Purpose:** Unified lead capture with automated multi-channel notifications

**Request Body:**
```json
{
  "name": "John Smith",
  "email": "john@example.com",
  "company": "Acme Supplements",
  "phone": "+12345678900",
  "source": "website",
  "utmParams": {
    "utm_source": "google",
    "utm_medium": "cpc",
    "utm_campaign": "supplement-manufacturer",
    "utm_term": "nsf certified manufacturer",
    "utm_content": "ad-variant-a"
  },
  "formType": "quote",
  "metadata": {
    "product_type": "capsules",
    "quantity": "10000 units",
    "timeline": "3 months",
    "message": "Looking for NSF certified manufacturer..."
  },
  "language": "en"
}
```

**Response:**
```json
{
  "success": true,
  "leadId": "uuid-here",
  "message": "Lead captured successfully"
}
```

**Automated Actions:**
- Creates or updates lead in database
- Logs activity with timestamp
- Sends email to sales@certifiednutralabs.com
- Sends confirmation email to customer (EN or ES)
- Sends SMS confirmation (if phone provided)
- Returns lead UUID for tracking

**Form Types:**
- `quote` - Quote request form
- `contact` - General contact form
- `lead-magnet` - Resource download
- `chat` - Chat conversation capture

---

### 2. ai-chat

**Endpoint:** `POST /functions/v1/ai-chat`

**Purpose:** AI-powered chatbot with FDA/FTC compliance guardrails

**Request Body:**
```json
{
  "message": "What is your minimum order quantity?",
  "sessionId": "session_12345_abc",
  "conversationHistory": [
    {
      "role": "user",
      "content": "Hi, I'm looking for a manufacturer"
    },
    {
      "role": "assistant",
      "content": "Hello! I'd be happy to help. What type of product are you looking to manufacture?"
    }
  ]
}
```

**Response:**
```json
{
  "success": true,
  "message": "Our minimum order quantity typically ranges from 5,000 to 10,000 units depending on the product type and formulation complexity. For capsules, the MOQ is usually 5,000 units. Would you like to discuss your specific project?",
  "sentiment": "neutral",
  "intent": "moq",
  "escalated": false
}
```

**Compliance Guardrails:**
- Rejects disease claims
- Redirects medical questions
- Uses structure/function language only
- Auto-escalates if user requests human

**Intent Detection:**
- `pricing` - Cost and quote questions
- `moq` - Minimum order quantity
- `timeline` - Lead time questions
- `technical` - Formulation and specs
- `general` - Other inquiries

**Sentiment:**
- `positive` - Happy, satisfied
- `neutral` - Standard inquiry
- `negative` - Frustrated, disappointed
- `urgent` - Time-sensitive matter

---

### 3. send-sms-notification

**Endpoint:** `POST /functions/v1/send-sms-notification`

**Purpose:** Send SMS or WhatsApp messages via Twilio

**Request Body:**
```json
{
  "to": "+12345678900",
  "message": "Hi John, thanks for your quote request. Our team will review it and reach out within 1-2 business days. - Certified Nutra Labs",
  "channel": "sms",
  "leadId": "uuid-here",
  "template": "quote_confirmation"
}
```

**Response:**
```json
{
  "success": true,
  "messageId": "SM1234567890abcdef",
  "status": "queued"
}
```

**Channels:**
- `sms` - Standard SMS message
- `whatsapp` - WhatsApp message (requires approved number)

**Best Practices:**
- Keep messages under 160 characters
- Include brand name
- Provide value (not just marketing)
- Include opt-out instructions for campaigns

---

### 4. send-quote-email (Legacy - still functional)

**Endpoint:** `POST /functions/v1/send-quote-email`

**Purpose:** Original quote email notification

**Note:** This function still works but is superseded by `capture-lead` which provides better tracking and multi-channel support.

---

## Database Schema

### leads Table

```sql
CREATE TABLE leads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text UNIQUE NOT NULL,
  name text NOT NULL,
  company text,
  phone text,
  source text DEFAULT 'direct',
  utm_source text,
  utm_medium text,
  utm_campaign text,
  utm_term text,
  utm_content text,
  lifecycle_stage text DEFAULT 'lead',
  score integer DEFAULT 0,
  first_seen timestamptz DEFAULT now(),
  last_activity timestamptz DEFAULT now(),
  converted_at timestamptz,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Querying Leads:**
```sql
-- Get all leads from this week
SELECT * FROM leads
WHERE created_at >= NOW() - INTERVAL '7 days'
ORDER BY created_at DESC;

-- Get high-scoring leads
SELECT * FROM leads
WHERE score >= 50
ORDER BY score DESC;

-- Get SQL-stage leads (quote requests)
SELECT * FROM leads
WHERE lifecycle_stage = 'sql'
AND converted_at >= NOW() - INTERVAL '30 days';

-- Get leads by source
SELECT source, COUNT(*) as count
FROM leads
GROUP BY source
ORDER BY count DESC;
```

### lead_activities Table

```sql
CREATE TABLE lead_activities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lead_id uuid REFERENCES leads(id) ON DELETE CASCADE,
  activity_type text NOT NULL,
  channel text NOT NULL,
  details jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);
```

**Activity Types:**
- `quote_submission`
- `contact_submission`
- `lead-magnet_submission`
- `page_view`
- `email_open`
- `email_click`
- `sms_sent`
- `whatsapp_sent`
- `chat_message`
- `phone_click`

**Querying Activities:**
```sql
-- Get all activities for a lead
SELECT * FROM lead_activities
WHERE lead_id = 'uuid-here'
ORDER BY created_at DESC;

-- Get engagement metrics
SELECT
  activity_type,
  COUNT(*) as count,
  COUNT(DISTINCT lead_id) as unique_leads
FROM lead_activities
WHERE created_at >= NOW() - INTERVAL '30 days'
GROUP BY activity_type;
```

### chat_conversations Table

```sql
CREATE TABLE chat_conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lead_id uuid REFERENCES leads(id) ON DELETE SET NULL,
  session_id text NOT NULL,
  messages jsonb DEFAULT '[]'::jsonb,
  sentiment text DEFAULT 'neutral',
  intent text,
  escalated boolean DEFAULT false,
  started_at timestamptz DEFAULT now(),
  last_message_at timestamptz DEFAULT now()
);
```

**Querying Conversations:**
```sql
-- Get escalated conversations
SELECT * FROM chat_conversations
WHERE escalated = true
AND started_at >= NOW() - INTERVAL '24 hours';

-- Get conversations by intent
SELECT intent, COUNT(*) as count
FROM chat_conversations
WHERE intent IS NOT NULL
GROUP BY intent;
```

---

## Analytics Integration

### Track Page Views
```typescript
import { trackPageView } from './lib/analytics';

// In React Router or route change handler
trackPageView(window.location.pathname);
```

### Track Events
```typescript
import {
  trackFormStart,
  trackFormSubmit,
  trackLeadMagnetClick,
  trackCTAClick
} from './lib/analytics';

// Form interaction
trackFormStart('quote');
trackFormSubmit('quote');

// Lead magnet
trackLeadMagnetClick('moq-guide', 'Understanding MOQ Guide');

// CTA button
trackCTAClick('homepage-hero', 'Request a Quote');
```

### Get UTM Parameters
```typescript
import { getUTMParams, identifyLeadSource } from './lib/analytics';

const utmParams = getUTMParams();
const source = identifyLeadSource();

// Use in lead capture
fetch('/functions/v1/capture-lead', {
  method: 'POST',
  body: JSON.stringify({
    ...formData,
    source: source,
    utmParams: utmParams
  })
});
```

---

## Testing

### Test Lead Capture
```bash
curl -X POST https://your-project.supabase.co/functions/v1/capture-lead \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "formType": "quote",
    "metadata": {
      "product_type": "capsules",
      "quantity": "5000"
    },
    "language": "en"
  }'
```

### Test Chat
```bash
curl -X POST https://your-project.supabase.co/functions/v1/ai-chat \
  -H "Content-Type: application/json" \
  -d '{
    "message": "What is your minimum order quantity?",
    "sessionId": "test_session_123"
  }'
```

### Test SMS
```bash
curl -X POST https://your-project.supabase.co/functions/v1/send-sms-notification \
  -H "Content-Type: application/json" \
  -d '{
    "to": "+1234567890",
    "message": "Test message",
    "channel": "sms"
  }'
```

---

## Error Handling

All functions return consistent error format:

```json
{
  "success": false,
  "error": "Error message here"
}
```

**Common Errors:**
- Missing required fields (400)
- API key not configured (500)
- External service failure (500)
- Rate limit exceeded (429)

**Best Practices:**
- Always check `success` field
- Display user-friendly error messages
- Log errors for debugging
- Provide fallback contact methods

---

## Rate Limits

### Twilio SMS
- Default: 1 message per second
- Increase: Contact Twilio support

### OpenAI
- Depends on plan
- Monitor usage in OpenAI dashboard
- Implement caching for common questions

### Resend Email
- Free tier: 100 emails/day
- Paid tier: 50,000+/month

---

## Security Best Practices

1. **Never expose API keys** in client-side code
2. **Use environment variables** for all secrets
3. **Validate input** on server side
4. **Sanitize user content** before storing
5. **Enable RLS** on all Supabase tables
6. **Use HTTPS** everywhere
7. **Rate limit** sensitive endpoints
8. **Monitor logs** for suspicious activity

---

## Monitoring

### Supabase Dashboard
- Edge Functions → Logs
- Database → Table Editor
- Authentication → Users

### External Services
- Twilio: Console → Monitor
- Resend: Dashboard → Logs
- OpenAI: Usage → Overview

### Alerts
Set up alerts for:
- Function failures (>5% error rate)
- Email bounces (>10% rate)
- SMS delivery failures
- High API costs
- Database growth

---

## Support

For technical issues:
1. Check Supabase logs
2. Review error messages
3. Test endpoints independently
4. Check API credentials
5. Review this documentation

Common issues:
- **"API key not configured"** → Add secret to Supabase
- **"Failed to send email"** → Check Resend domain verification
- **"Twilio error"** → Verify phone number format
- **"OpenAI timeout"** → Check API quota

---

**Last Updated:** January 2026
