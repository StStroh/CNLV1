# Quick Fix Checklist for Custom Domain

## Problem
`certifiednutralabs.com` loads successfully but serves an OLD deployment without the new AI chat features.

## Solution
Redeploy the custom domain site with latest code.

---

## Steps to Fix (5 minutes)

### 1. Find the Netlify Site
- [ ] Log into Netlify Dashboard
- [ ] Find the site serving `certifiednutralabs.com`
- [ ] Note the site name/ID

### 2. Add Missing Environment Variable
- [ ] Go to **Site settings** → **Environment variables**
- [ ] Click **Add a variable**
- [ ] Name: `OPENAI_API_KEY`
- [ ] Value: `sk-...` (your OpenAI API key)
- [ ] Scopes: Check ✅ **Builds** and ✅ **Functions**
- [ ] Click **Save**

### 3. Trigger Deployment
- [ ] Go to **Deploys** tab
- [ ] Click **Trigger deploy** dropdown
- [ ] Select **Clear cache and deploy site**
- [ ] Wait 2-3 minutes for build to complete

### 4. Verify Fix
- [ ] Visit https://certifiednutralabs.com
- [ ] Open browser DevTools (F12) → Network tab
- [ ] Refresh page (Ctrl+Shift+R or Cmd+Shift+R)
- [ ] Check HTML source includes: `/assets/index-CZxDH78f.js` or newer hash
- [ ] Click chat bubble (bottom-right)
- [ ] Send test message
- [ ] Verify NO authorization error
- [ ] Verify you get an AI response

### 5. Verify Tracking
- [ ] Log into Supabase Dashboard
- [ ] Go to **Table Editor** → `chat_events`
- [ ] Look for `chat_opened` event with recent timestamp
- [ ] Send a few more messages
- [ ] Check that messages appear in `chat_messages` table

---

## Alternative: Link Custom Domain to Current Bolt Deployment

If you can't redeploy the old site, link the custom domain to the current deployment:

### Option A: In Netlify Dashboard
1. Find the site for `certified-nutra-labs-z6be.bolt.host`
2. Go to **Domain management** → **Add custom domain**
3. Enter `certifiednutralabs.com`
4. Follow DNS verification (if needed)
5. Wait for SSL provisioning

### Option B: In Bolt.new Dashboard
1. Open this project in Bolt.new
2. Look for domain/deployment settings
3. Add custom domain: `certifiednutralabs.com`
4. Follow instructions to update DNS

---

## Verification Commands

After deploying, run these to confirm:

```bash
# Check asset hash
curl -s https://certifiednutralabs.com | grep -o '/assets/index-[^.]*\.js'

# Should match bolt.host:
curl -s https://certified-nutra-labs-z6be.bolt.host | grep -o '/assets/index-[^.]*\.js'

# Test chat API
curl -I https://certifiednutralabs.com/api/chat
# Should return: HTTP 200 or 405 (not 404)
```

---

## Need Help?

See `DOMAIN_DEPLOYMENT_DIAGNOSIS.md` for complete technical details.
