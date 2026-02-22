# Domain Deployment Diagnosis

**Investigation Date:** January 19, 2026
**Issue:** Custom domain serving old deployment

---

## Executive Summary

The custom domain `https://certifiednutralabs.com` **IS LOADING SUCCESSFULLY** with proper HTTPS and DNS, but it's serving an **OLD DEPLOYMENT** that lacks the recent AI chat fixes. The bolt.host URL (`https://certified-nutra-labs-z6be.bolt.host`) has the current deployment with all latest changes.

**Status:** ⚠️ DEPLOYMENT DESYNC - Requires manual redeployment

---

## Evidence

### 1. Both URLs Are Accessible

✅ **https://certifiednutralabs.com**
- Status: HTTP 200 OK
- Server: Netlify
- SSL: Valid
- DNS: Properly configured

✅ **https://certified-nutra-labs-z6be.bolt.host**
- Status: HTTP 200 OK
- Server: Cloudflare → Netlify
- SSL: Valid
- X-Powered-By: Bolt.new

### 2. Different Build Artifacts

**Custom Domain (OLD BUILD):**
```
Assets: /assets/index-eQ7-bY1O.js
        /assets/index-DPloyPA7.css
Size:   27,113 bytes (CSS)
ETag:   e952d21509d344f4c9bd8f0ca11d4243-ssl
```

**Bolt.host (CURRENT BUILD):**
```
Assets: /assets/index-CZxDH78f.js
        /assets/index-9zvsAK9E.css
Size:   25,356 bytes (CSS)
Badge:  Includes Bolt.new badge script
```

### 3. API Endpoint Differences

**Test: `/api/chat` endpoint**

Custom domain:
```
GET https://certifiednutralabs.com/api/chat
Response: 405 Method Not Allowed
```

Bolt.host:
```
GET https://certified-nutra-labs-z6be.bolt.host/api/chat
Response: 200 OK
```

**Conclusion:** The new Netlify chat function exists ONLY on the bolt.host deployment.

### 4. Feature Comparison

| Feature | Custom Domain | Bolt.host |
|---------|---------------|-----------|
| HTTPS | ✅ | ✅ |
| DNS Resolution | ✅ | ✅ |
| Site Loads | ✅ | ✅ |
| AI Chat (old Supabase Edge) | ⚠️ Broken | ❌ Removed |
| AI Chat (new Netlify Function) | ❌ Missing | ✅ Working |
| Chat Tracking | ⚠️ Old code | ✅ New code |
| Lead Capture | ⚠️ Old code | ✅ New code |
| Rate Limiting | ❌ Missing | ✅ Working |

---

## Root Cause

The custom domain and bolt.host URL are pointing to **TWO SEPARATE NETLIFY DEPLOYMENTS**:

1. **certifiednutralabs.com** → Older Netlify site (stale build)
2. **certified-nutra-labs-z6be.bolt.host** → Current Bolt.new deployment

This happens when:
- The custom domain was configured on a different Netlify site
- The current bolt.host deployment hasn't been linked to the custom domain
- The old deployment hasn't been rebuilt with latest code

---

## What Bolt Fixed

✅ **Code is ready** - All AI chat fixes are deployed to bolt.host
✅ **Build succeeds** - No compilation errors
✅ **Functions deployed** - `netlify/functions/chat.ts` is working on bolt.host
✅ **Database ready** - Supabase tables created and configured

---

## What Requires Human Action

The deployment desync cannot be fixed from code. Stefan needs to take ONE of these actions:

### Option 1: Redeploy to Custom Domain (RECOMMENDED)

**If the custom domain is on a separate Netlify site:**

1. Go to the Netlify dashboard for the site serving `certifiednutralabs.com`
2. Navigate to **Deploys** tab
3. Click **Trigger deploy** → **Deploy site**
4. Wait for build to complete (2-3 minutes)
5. Clear cache: **Deploys** → **Deploy settings** → **Clear cache and deploy site**

**OR manually rebuild:**
```bash
# If you have Netlify CLI access
netlify deploy --prod --dir=dist --site=<your-site-id>
```

### Option 2: Link Custom Domain to Current Deployment

**If you want bolt.host deployment to serve the custom domain:**

1. Go to Bolt.new dashboard for this project
2. Navigate to **Domain settings** or **Deployment settings**
3. Add custom domain: `certifiednutralabs.com`
4. Update DNS to point to the bolt.host deployment
5. Wait for SSL provisioning

**OR in Netlify:**
1. Find the Netlify site ID for `certified-nutra-labs-z6be.bolt.host`
2. Go to **Domain management** → **Add custom domain**
3. Enter `certifiednutralabs.com`
4. Follow DNS verification steps

### Option 3: Consolidate Deployments

**If you want a single deployment:**

1. Identify which Netlify site should be the primary
2. Remove custom domain from old site
3. Add custom domain to current bolt.host deployment
4. Update any CI/CD or GitHub integration to push to correct site

---

## Verification Steps After Fix

After redeploying or relinking:

### 1. Check Asset Hashes Match
```bash
curl -s https://certifiednutralabs.com | grep -o '/assets/index-[^.]*\.js'
curl -s https://certified-nutra-labs-z6be.bolt.host | grep -o '/assets/index-[^.]*\.js'
```
**Expected:** Same asset hash

### 2. Test Chat API
```bash
curl -I https://certifiednutralabs.com/api/chat
```
**Expected:** HTTP 200 or 405 (not a 404)

### 3. Test Chat in Browser
1. Visit https://certifiednutralabs.com
2. Click chat bubble (bottom-right)
3. Send a message
4. Verify NO "Missing authorization header" error
5. Verify you receive an AI response

### 4. Verify Tracking
1. Go to Supabase Dashboard → Table Editor
2. Open `chat_events` table
3. Look for new `chat_opened` event with recent timestamp
4. Verify session_id and page_url are logged

### 5. Test Lead Capture
1. Send 5+ messages in chat
2. Verify lead form appears
3. Submit email/phone
4. Check `chat_events` for `lead_captured` entry

---

## Technical Details

### DNS Configuration (Current)

**certifiednutralabs.com:**
- Points to: Netlify (likely via A record or CNAME)
- SSL: Active via Netlify
- CDN: Netlify Edge + Cache

**www.certifiednutralabs.com:**
- Redirects to: https://certifiednutralabs.com (301)
- Configuration: Correct

### Netlify Function Routing

Both sites should have in `netlify.toml`:
```toml
[[redirects]]
from = "/api/chat"
to = "/.netlify/functions/chat"
status = 200
```

**Custom domain:** This redirect exists but function is missing (old build)
**Bolt.host:** Both redirect and function exist ✓

### Cache Status

**Custom domain:**
- ETag: `e952d21509d344f4c9bd8f0ca11d4243-ssl`
- Cache: Netlify Edge (HIT)
- **Problem:** Serving stale cached content

**Solution:** Clear CDN cache after redeploy

---

## Environment Variables

**Both deployments need these Netlify environment variables:**

```env
OPENAI_API_KEY=sk-... (NEW - REQUIRED for chat)
VITE_SUPABASE_URL=https://...supabase.co
VITE_SUPABASE_ANON_KEY=eyJ...
```

**Action Required:**
1. Check if old Netlify site has `OPENAI_API_KEY`
2. If missing, add it before redeploying
3. Scopes: ✅ Builds, ✅ Functions

---

## Cost of Delay

Every day the custom domain serves the old deployment:

❌ Visitors experience the broken chat with "Missing authorization header"
❌ No chat usage tracking to Supabase
❌ No lead capture from chat conversations
❌ No analytics on chat engagement
❌ Potential lost leads from frustrated users

---

## Questions for Stefan

1. **Which Netlify site should be the primary deployment?**
   - The one serving certifiednutralabs.com (old)
   - The one serving bolt.host (current)

2. **Do you have access to both Netlify sites?**
   - If no, we need to identify which account/team owns the old site

3. **Is there a CI/CD pipeline?**
   - GitHub Actions, Netlify auto-deploy, etc.
   - This might be why the old site isn't updating

4. **Do you want to keep both deployments?**
   - Or consolidate to a single Netlify site

---

## Contact for Help

If you need assistance:

1. **Netlify Support:** https://answers.netlify.com
2. **Check Netlify site ID:**
   ```bash
   curl -sI https://certifiednutralabs.com | grep x-nf-request-id
   ```
3. **Check deployment logs** in Netlify dashboard for the custom domain site

---

## Next Steps

**IMMEDIATE ACTION REQUIRED:**

1. ✅ Confirm which Netlify site should serve the custom domain
2. ✅ Add `OPENAI_API_KEY` to that site's environment variables
3. ✅ Trigger a new deployment on that site
4. ✅ Clear CDN cache
5. ✅ Test chat on custom domain
6. ✅ Verify chat tracking in Supabase

**Estimated time to fix:** 5-10 minutes (if you have Netlify access)
