# Certified Nutra Labs Website

Professional supplement manufacturing company website built with React, TypeScript, and Vite.

## Features

- Modern, responsive design
- SEO-optimized pages
- Netlify Forms integration for quote requests
- Lead tracking with Supabase
- AI-powered chatbot
- WhatsApp integration

## Tech Stack

- **Frontend**: React 18, TypeScript, Tailwind CSS
- **Build Tool**: Vite
- **Routing**: React Router v7
- **Icons**: Lucide React
- **Database**: Supabase
- **Hosting**: Netlify
- **Forms**: Netlify Forms

## Development

```bash
npm install
npm run dev
```

Visit `http://localhost:5173`

## Build

```bash
npm run build
npm run preview
```

## Quote Request Form - Netlify Forms

The quote request form uses Netlify Forms for reliable, zero-config form handling with manual POST submission for SPA compatibility.

### How It Works

1. **Static Detection File**: `/public/netlify-forms/quote-request.html` tells Netlify about the form structure during build time
2. **React Form**: `/src/pages/Quote.tsx` is the actual user-facing form
3. **Manual POST Submission**: Form uses `fetch()` to POST to `/` with FormData for SPA-friendly handling
4. **In-Page Success**: Success state shown on same page (no navigation/redirect)

### Features

- Unique Request ID tracking (`REQ-{timestamp}-{random}`)
- File upload support (up to 10MB per file)
- Honeypot spam protection (`bot-field`)
- Client-side validation before submission
- In-page success/error states
- No route changes (SPA-safe)
- Debug mode (add `?debug=1` to URL)
- Safe SSR/build-time handling (no window usage during render)

### Verifying Form Submissions in Netlify

After deploying to Netlify:

1. Go to your Netlify dashboard
2. Navigate to **Forms** tab
3. You should see a form named **quote-request**
4. View submissions in the **Submissions** subtab
5. Each submission includes the unique `requestId` field

### Enabling Email Notifications

To receive email notifications when someone submits a quote:

1. Go to Netlify Dashboard → Forms → quote-request
2. Click **Settings and notifications**
3. Under **Form notifications**, click **Add notification**
4. Select **Email notification**
5. Enter the email address(es) to notify
6. Save

### Webhook Integration (Optional)

To integrate with external systems:

1. Go to Netlify Dashboard → Forms → quote-request → Settings
2. Under **Form notifications**, click **Add notification**
3. Select **Webhook**
4. Enter your webhook URL (e.g., a Supabase Edge Function)
5. Save

### Form Fields

The form captures:

- **Required**: name, email, productType, quantity, message, agreeToContact
- **Optional**: company, phone, timeline, attachments (files)
- **Opt-in**: smsUpdates, whatsappUpdates
- **Hidden**: requestId, pageUrl, submittedAt, form-name
- **Anti-spam**: bot-field (honeypot)

### Testing Locally

1. Run `npm run build && npm run preview` to test production build
2. Visit `http://localhost:4173/quote`
3. Fill out the form with all required fields
4. Submit and verify in-page success message appears
5. Form should disappear and success panel should show

### Testing in Production

1. Visit your deployed site at `/quote`
2. Fill out the form completely
3. Submit and verify success message appears on the same page
4. Go to Netlify Dashboard → Forms → quote-request
5. Verify the submission appears with all fields including `requestId`
6. If file was uploaded, check it appears in submission details

### Debug Mode

Add `?debug=1` to the quote page URL to see real-time form state:
- Request ID (generated on page load)
- Form name (`quote-request`)
- Page URL (set in useEffect)
- Submit status (idle, submitting, success, error)
- Selected files with names and sizes
- Validation status and errors
- Consent checkbox state

Example: `https://certifiednutralabs.com/quote?debug=1`

The debug panel appears below the form and updates as you interact with it.

### Troubleshooting

**Form not appearing in Netlify Dashboard:**
- Ensure `/public/netlify-forms/quote-request.html` exists
- Redeploy the site (Netlify scans for forms during build)
- Check that the form `name` attribute is `quote-request` in both files
- Verify the detection file is being copied to `dist/` during build

**File uploads failing:**
- Verify `encType="multipart/form-data"` is set on the form
- Check file size is under 10MB per file
- Ensure `name="attachments"` matches in both detection file and React form
- Files larger than 10MB are blocked with an error message

**Submissions not captured:**
- Verify form has `data-netlify="true"` attribute
- Check `form-name` hidden input has value `quote-request`
- Ensure honeypot field `bot-field` is present and hidden
- Open browser DevTools Network tab and check the POST to `/` returns 200
- Verify all required field names match between detection file and React form

**Success message not showing:**
- Check browser console for JavaScript errors
- Verify `submitStatus` state is being set to `'success'`
- Check the fetch response is returning status 200
- Try with `?debug=1` to see submit status in real-time

**Build-time errors:**
- Ensure all `window` usage is inside `useEffect` or type-guarded
- The `pageUrl` and `isDebugMode` states must be set in useEffect
- Never access `window.location` during initial component render

## AI Chat Assistant

The website includes an AI-powered chat assistant that uses OpenAI's GPT model to answer visitor questions about manufacturing services.

### Features

- Real-time AI responses about company services
- Session tracking with unique session IDs
- Comprehensive event logging to Supabase
- Automatic lead capture after 5 messages
- Rate limiting (10 requests per minute per IP)
- IP hashing for privacy compliance

### Architecture

1. **Frontend**: `src/components/AIChatbot.tsx` - Chat UI component
2. **Netlify Function**: `netlify/functions/chat.ts` - Server-side OpenAI integration
3. **API Redirect**: `/api/chat` → `/.netlify/functions/chat`
4. **Logging**: `src/lib/chatLogger.ts` - Supabase event tracking

### Chat Events Tracked

All events are logged to Supabase for analytics and lead generation:

- `chat_opened` - Visitor opens chat widget
- `first_message` - Visitor sends their first message
- `message_sent` - Each user message
- `message_received` - Each AI response
- `lead_captured` - Visitor provides email/phone

### Database Tables

**chat_events**
- Tracks all chat events and lead captures
- Stores hashed IP addresses for rate limiting
- Records page URL where chat was opened

**chat_messages**
- Stores complete conversation history
- Links messages by session_id
- Allows reviewing customer interactions

### Viewing Chat Data in Supabase

1. Log into Supabase Dashboard
2. Navigate to **Table Editor**
3. View **chat_events** for session tracking and leads
4. View **chat_messages** for conversation history
5. Filter by `event_type = 'lead_captured'` to see leads
6. Join tables on `session_id` to see full conversation context

### Lead Capture Flow

After a visitor exchanges 5 messages:
1. Chat shows inline lead capture form
2. Visitor can enter email (required) and phone (optional)
3. Lead data saved to `chat_events` table as JSON
4. Event type set to `lead_captured`
5. Visitor receives confirmation message

### Rate Limiting

Built-in protection against abuse:
- 10 requests per minute per IP address
- In-memory rate limit tracking
- Returns 429 status with Retry-After header
- Automatic cleanup of expired rate limit records

## Environment Variables

Required environment variables:

```env
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
OPENAI_API_KEY=your_openai_api_key
```

### Setting Up OpenAI API Key in Netlify

1. Go to Netlify Dashboard → Site Settings → Environment Variables
2. Click **Add a variable**
3. Name: `OPENAI_API_KEY`
4. Value: Your OpenAI API key (starts with `sk-`)
5. Scopes: Select both **Builds** and **Functions**
6. Save and redeploy

## Project Structure

```
src/
├── components/       # Reusable components
├── pages/           # Route pages
├── lib/             # Utilities and configs
public/
├── netlify-forms/   # Form detection files
supabase/
├── functions/       # Edge functions
├── migrations/      # Database migrations
```

## Deployment

The site is configured for automatic deployment on Netlify:

1. Push to main branch
2. Netlify automatically builds and deploys
3. Forms are automatically detected and registered
4. Environment variables are set in Netlify dashboard

## License

Proprietary - Certified Nutra Labs
