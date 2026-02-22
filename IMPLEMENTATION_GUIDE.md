# Certified Nutra Labs — 2026 Growth & Automation System

## Overview

This system transforms Certified Nutra Labs into a modern, automated customer acquisition machine with:
- Multi-channel lead capture and routing
- AI-powered chatbot with FDA/FTC compliance guardrails
- SMS/WhatsApp automation via Twilio
- Lead magnet download system
- Advanced analytics tracking
- Enhanced SEO with Schema.org markup

## Architecture

### Database Layer (Supabase)
**Tables Created:**
- `leads` - Consolidated lead database with UTM tracking
- `lead_activities` - Multi-channel interaction tracking
- `lead_magnets` - Downloadable resources
- `lead_magnet_downloads` - Download tracking
- `chat_conversations` - AI chatbot history
- `notification_log` - Communication audit trail

### Automation Layer (Edge Functions)
1. **capture-lead** - Unified lead capture with multi-channel notifications
2. **ai-chat** - OpenAI-powered chatbot with compliance guardrails
3. **send-sms-notification** - Twilio SMS/WhatsApp delivery
4. **send-quote-email** - Email notifications (existing)

### Frontend Layer
**New Components:**
- `AIChatbot.tsx` - Floating chat interface
- `Resources.tsx` - Lead magnet listing page
- `ResourceDownload.tsx` - Gated download pages

**Enhanced Components:**
- SEO with Service, FAQ, and Breadcrumb schemas
- Analytics tracking utilities
- Quote form using new automation

## Configuration Required

### 1. Email (Resend)
Already configured. Verify:
- RESEND_API_KEY is set in Supabase Edge Functions secrets
- Domain verification for certifiednutralabs.com

### 2. SMS/WhatsApp (Twilio)
**Required Secrets (add to Supabase Edge Functions):**
```
TWILIO_ACCOUNT_SID=AC...
TWILIO_AUTH_TOKEN=...
TWILIO_PHONE_NUMBER=+1...
TWILIO_WHATSAPP_NUMBER=whatsapp:+1... (optional)
```

**Setup Steps:**
1. Create Twilio account at twilio.com
2. Get Account SID and Auth Token from dashboard
3. Purchase phone number with SMS capability
4. For WhatsApp: Apply for WhatsApp Business API access
5. Add secrets to Supabase Edge Functions

### 3. AI Chatbot (OpenAI)
**Required Secret:**
```
OPENAI_API_KEY=sk-...
```

**Setup Steps:**
1. Create OpenAI account at platform.openai.com
2. Generate API key
3. Add to Supabase Edge Functions secrets

**Compliance Features:**
- NO disease claims allowed
- Structure/function language only
- Auto-escalation for medical questions
- Intent detection (pricing, technical, timeline)
- Sentiment analysis

### 4. Analytics (Google Analytics 4)
**Required Environment Variable:**
```
VITE_GA_MEASUREMENT_ID=G-XXXXXXXXXX
```

Add to `.env` file and Netlify environment variables.

**Events Tracked:**
- Form starts/submissions
- Lead magnet clicks/downloads
- Chat open/messages
- CTA clicks
- Phone/WhatsApp clicks

## Lead Magnet System

### Seeded Resources
1. **Supplement Manufacturing Readiness Checklist**
   - Slug: `supplement-manufacturing-checklist`
   - 50-point checklist

2. **Understanding MOQ: A Brand Owner's Guide**
   - Slug: `moq-guide`
   - Cost calculation and planning

3. **FDA Compliance Primer for Supplement Brands**
   - Slug: `fda-compliance-primer`
   - Essential FDA/FTC guidelines

### Adding New Resources
```sql
INSERT INTO lead_magnets (slug, title, description, type, active) VALUES
  ('your-slug', 'Resource Title', 'Description', 'guide', true);
```

Upload PDF to hosting and update `file_url` column.

## Automation Flow

### Quote Request Flow
1. User fills quote form
2. `capture-lead` function:
   - Creates/updates lead in database
   - Logs activity
   - Sends email to sales team
   - Sends confirmation email to customer
   - Sends SMS confirmation (if phone provided)
3. Lead appears in Supabase dashboard

### Lead Magnet Flow
1. User clicks download on resource
2. Fills gated form (name, email, company)
3. `capture-lead` function:
   - Creates lead with resource metadata
   - Sends download link via email
   - Logs download activity
4. User receives instant email with resource

### Chat Flow
1. User opens chatbot
2. Messages sent to `ai-chat` function
3. OpenAI processes with compliance guardrails
4. Response checked for escalation triggers
5. Conversation stored in database
6. Analytics tracked

## Lead Scoring & Lifecycle

### Lifecycle Stages
- `visitor` - Anonymous site visitor
- `lead` - Submitted form/downloaded resource
- `mql` - Marketing qualified (high engagement)
- `sql` - Sales qualified (quote requested)
- `customer` - Active manufacturing client

### Scoring Criteria
Points added for:
- Quote request: +40
- Lead magnet download: +10
- Multiple page views: +5
- Chat engagement: +10
- Phone/WhatsApp click: +15

## SEO Implementation

### Schema.org Markup
- Organization schema (global)
- Local business schema (global)
- Service schema (services page)
- FAQ schema (homepage)
- Breadcrumb schema (all pages)

### Meta Tags
- Open Graph for social sharing
- Twitter Card support
- Dynamic title/description per page

## Compliance Safeguards

### FDA/FTC Requirements
1. NO disease claims (treat, cure, prevent, diagnose)
2. Structure/function language only ("supports", "promotes")
3. Clear disclosure of facility registration (not product approval)
4. Accurate certification claims (NSF, NSF Sport)

### Chatbot Guardrails
- System prompt enforces compliance
- Medical questions redirected to healthcare professionals
- Disease claims detected and corrected
- Focus on manufacturing capabilities, not health benefits

## Paid Acquisition Setup

### Google Ads Campaign Structure
**Campaign 1: Search - High Intent**
- Ad Group: "supplement manufacturer"
- Ad Group: "private label supplements"
- Ad Group: "NSF certified manufacturer"

**Campaign 2: Search - Services**
- Ad Group: "capsule manufacturing"
- Ad Group: "tablet manufacturing"
- Ad Group: "powder blending"

**Landing Pages:**
- Homepage for brand terms
- /services for service-specific searches
- /quote for high-intent queries

### LinkedIn Ads
**Targeting:**
- Job Titles: Founder, CEO, Brand Manager, Product Manager
- Industries: Health & Wellness, E-commerce, Retail
- Company Size: 1-50 employees
- Location: United States

**Ad Formats:**
- Sponsored Content (thought leadership)
- Message Ads (direct outreach)
- Lead Gen Forms (native LinkedIn capture)

## KPIs & Reporting

### Traffic Metrics
- Organic sessions by source
- Paid sessions by campaign
- Referral traffic
- Direct traffic

### Engagement Metrics
- Pages per session
- Average session duration
- Chat open rate
- Resource download rate

### Conversion Funnel
1. Visitor → Lead (form submit or download)
2. Lead → MQL (multiple engagements)
3. MQL → SQL (quote request)
4. SQL → Customer (contract signed)

### Targets (90-day)
- Traffic: 2,500 sessions/month
- Lead capture rate: 3-5%
- SQL conversion: 15-20%
- Win rate: 25-30%

## Next Steps

### Immediate (Week 1)
1. Configure Twilio credentials
2. Configure OpenAI API key
3. Set up Google Analytics 4
4. Verify Resend domain
5. Test all automation flows

### Short-term (Weeks 2-4)
1. Create actual lead magnet PDFs
2. Upload to hosting and update URLs
3. Launch Google Ads campaigns
4. Launch LinkedIn Ads campaigns
5. Monitor and optimize

### Ongoing
1. Weekly review of lead quality
2. Monthly campaign optimization
3. Quarterly content calendar refresh
4. Continuous chatbot training

## Support & Monitoring

### Health Checks
- Monitor Supabase Edge Function logs
- Track email delivery rates
- Review chat escalations weekly
- Check lead scoring accuracy

### Error Handling
All functions include try/catch with:
- Console error logging
- User-friendly error messages
- Fallback to direct contact methods

## Security & Privacy

### Data Protection
- RLS enabled on all tables
- API keys stored as secrets
- No PII in client-side code
- HTTPS enforced

### Compliance
- GDPR-friendly (EU visitors can opt out)
- CAN-SPAM compliant emails
- SMS opt-in required
- Privacy policy link in footer

---

**Built:** January 2026
**Stack:** React + Vite + Supabase + Twilio + Resend + OpenAI
**Status:** Production-ready pending API configuration
