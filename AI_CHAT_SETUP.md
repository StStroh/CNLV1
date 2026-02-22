# AI Chat Setup Checklist

## Required Environment Variables in Netlify

Add these environment variables in **Netlify Dashboard → Site Settings → Environment Variables**:

### 1. OPENAI_API_KEY (NEW - REQUIRED)
- **Name**: `OPENAI_API_KEY`
- **Value**: Your OpenAI API key (starts with `sk-`)
- **Scopes**: ✅ Builds, ✅ Functions
- **Get Key**: https://platform.openai.com/api-keys

### 2. VITE_SUPABASE_URL (Already configured)
- **Name**: `VITE_SUPABASE_URL`
- **Value**: Your Supabase project URL
- **Scopes**: ✅ Builds

### 3. VITE_SUPABASE_ANON_KEY (Already configured)
- **Name**: `VITE_SUPABASE_ANON_KEY`
- **Value**: Your Supabase anon/public key
- **Scopes**: ✅ Builds

## Database Tables

The following tables were automatically created via Supabase migration:

- ✅ `chat_events` - Tracks chat opens, messages, and lead captures
- ✅ `chat_messages` - Stores complete conversation history

## Features Implemented

### Chat Functionality
- ✅ AI-powered responses using OpenAI GPT-4o-mini
- ✅ Secure server-side API calls (no exposed keys)
- ✅ Rate limiting (10 requests/min per IP)
- ✅ IP address hashing for privacy
- ✅ Conversation history (last 10 messages)
- ✅ Error handling with fallback messages

### Tracking & Analytics
- ✅ Session ID generation
- ✅ Event logging (chat_opened, first_message, message_sent, message_received)
- ✅ Message storage in Supabase
- ✅ Page URL tracking

### Lead Capture
- ✅ Automatic lead form after 5 messages
- ✅ Email (required) and phone (optional) collection
- ✅ Lead data stored in chat_events table
- ✅ Dismissable form (can click "Not now")
- ✅ Thank you message after submission

### Security
- ✅ Row Level Security (RLS) enabled on all tables
- ✅ Anonymous users can INSERT (for logging)
- ✅ Only authenticated users can SELECT (for admin)
- ✅ API keys never exposed to browser
- ✅ IP hashing instead of storing raw IPs

## Testing After Deployment

### 1. Test Chat Functionality
1. Visit your website
2. Click the chat bubble in bottom-right corner
3. Send a test message
4. Verify you receive an AI response

### 2. Verify Tracking in Supabase
1. Go to Supabase Dashboard → Table Editor
2. Open `chat_events` table
3. Look for `chat_opened` event with your session_id
4. Open `chat_messages` table
5. Verify your test messages are logged

### 3. Test Lead Capture
1. Send 5+ messages in chat
2. Lead capture form should appear
3. Enter email and phone
4. Click Submit
5. Check `chat_events` for `lead_captured` event
6. Verify lead data is in `message` field as JSON

### 4. Test Rate Limiting
1. Open browser dev console
2. Send 11+ messages rapidly
3. Should see 429 error after 10 requests
4. Wait 1 minute, should work again

## Viewing Leads in Supabase

### Quick Query for All Leads
```sql
SELECT
  session_id,
  message as lead_data,
  page_url,
  created_at
FROM chat_events
WHERE event_type = 'lead_captured'
ORDER BY created_at DESC;
```

### Query for Full Conversation with Lead
```sql
SELECT
  ce.session_id,
  ce.message as lead_data,
  cm.role,
  cm.content as message_content,
  cm.created_at
FROM chat_events ce
JOIN chat_messages cm ON ce.session_id = cm.session_id
WHERE ce.event_type = 'lead_captured'
ORDER BY ce.created_at DESC, cm.created_at ASC;
```

## Troubleshooting

### Chat shows "Missing authorization header"
- ✅ FIXED: Now uses Netlify Function instead of Supabase Edge Function
- No authorization needed from browser

### Chat shows "Chat service is not configured"
- ❌ Missing `OPENAI_API_KEY` in Netlify environment variables
- Add the key and redeploy

### Rate limit errors (429)
- ⚠️ User is sending too many messages
- This is working as intended (10 req/min limit)
- Wait 60 seconds between bursts

### Messages not appearing in Supabase
- Check Supabase RLS policies are enabled
- Verify `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` are correct
- Check browser console for errors

### AI responses are slow
- OpenAI API can take 2-5 seconds
- This is normal behavior
- Loading animation shows during wait

## Cost Considerations

### OpenAI Costs
- Model: GPT-4o-mini (most cost-effective)
- ~$0.00015 per message (input) + $0.0006 per response (output)
- Average chat: 5-10 messages = ~$0.003-$0.006
- 1000 chats/month ≈ $3-$6

### Supabase Costs
- Free tier includes 500MB database
- Chat data is text-only, very small
- Unlikely to exceed free tier

## Files Modified

- ✅ `netlify/functions/chat.ts` - New chat endpoint
- ✅ `netlify.toml` - Added `/api/chat` redirect
- ✅ `src/components/AIChatbot.tsx` - Complete rewrite with tracking
- ✅ `src/lib/chatLogger.ts` - New logging utilities
- ✅ `supabase/migrations/create_chat_tracking_tables.sql` - New migration
- ✅ `README.md` - Added comprehensive documentation

## Support

For issues or questions:
1. Check browser console for errors
2. Check Netlify Functions logs
3. Check Supabase logs
4. Review this document
