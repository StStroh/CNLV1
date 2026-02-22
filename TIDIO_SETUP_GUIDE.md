# Tidio Live Chat Setup Guide
**Certified Nutra Labs**

---

## What is Tidio?

Tidio is a free live chat widget that allows you to chat with website visitors in real-time. When someone starts a chat on your website, you'll get an instant notification on your phone (via the Tidio mobile app) and can respond immediately — just like WhatsApp, but for your business website.

**Benefits:**
- Capture leads 24/7 (even when you're offline)
- Answer customer questions instantly
- See what page visitors are viewing
- Build trust with immediate responses
- Professional branded chat interface

---

## Setup Instructions

### STEP 1: Create Your Free Tidio Account

1. Go to: **https://www.tidio.com**
2. Click **"Get started free"**
3. Sign up with: **sales@certifiednutralabs.com**
4. Choose: **"Live Chat"** as your primary use case
5. Company name: **Certified Nutra Labs**

---

### STEP 2: Get Your Unique Tidio Public Key

1. After signup, log in to your Tidio dashboard
2. Go to **Settings** → **General** → scroll to **"Public Key"**
3. Your key will look like: `abc123def456`
4. Copy this key — you'll need it for Step 4

---

### STEP 3: Download the Tidio Mobile App

**iOS (iPhone/iPad):**
- Open App Store
- Search: **"Tidio Live Chat"**
- Download and install
- Log in with **sales@certifiednutralabs.com**

**Android:**
- Open Google Play Store
- Search: **"Tidio Live Chat"**
- Download and install
- Log in with **sales@certifiednutralabs.com**

**IMPORTANT:** Enable push notifications! This is how you'll get alerted instantly when someone starts a chat.

---

### STEP 4: Add Tidio Code to Your Website

After getting your public key from Step 2:

1. Open each of these files:
   - `index.html` (main site)
   - `public/thank-you.html`
   - `public/404.html`
   - `public/quote/index.html`
   - `public/quote/thanks/index.html`

2. Find this commented line in each file:
   ```html
   <!-- <script src="//code.tidio.co/YOUR_TIDIO_PUBLIC_KEY.js" async></script> -->
   ```

3. Replace `YOUR_TIDIO_PUBLIC_KEY` with your actual key and uncomment:
   ```html
   <script src="//code.tidio.co/abc123def456.js" async></script>
   ```

4. Save all files and redeploy to Netlify

---

### STEP 5: Customize Your Chat Widget

Log in to your Tidio dashboard and customize:

**Appearance Settings** (Channels → Live Chat → Appearance):
- **Widget Color:** Purple (#7c3aed) to match your brand
- **Widget Position:** Bottom Right
- **Online Badge:** "We're online - Chat with us!"

**Greeting Message** (shows after 5 seconds):
```
Hi! 👋 Welcome to Certified Nutra Labs.

Looking for NSF Sport certified contract manufacturing?
Ask us anything — we respond within minutes during business hours.
```

**Away Message** (when you're offline):
```
We're currently offline. Leave your message and email and we'll respond within 1 business day.

Or call us directly: (786) 370-5250
```

**Business Hours:**
- Monday–Friday: 8:00 AM – 6:00 PM EST
- Saturday: 9:00 AM – 2:00 PM EST
- Sunday: Closed

---

## Optional: Set Up Automatic Chat Triggers

These automatically engage visitors based on their behavior:

### Trigger 1: NSF Sport Page Visitor
- **Condition:** Visitor is on NSF Sport page for 30+ seconds
- **Message:**
  ```
  Are you looking for an NSF Sport certified manufacturer for your brand?
  We'd love to help. What type of product are you developing? 💊
  ```

### Trigger 2: Amazon Page Visitor
- **Condition:** Visitor is on Amazon COA page for 20+ seconds
- **Message:**
  ```
  Need help getting your supplements Amazon-compliant?
  Our NSF certified facility makes that process simple.
  What's your product? 📦
  ```

### Trigger 3: Contact Page Visitor
- **Condition:** Visitor opens contact page
- **Message:**
  ```
  Hi! Ready to get a quote? You can fill out the form or just chat
  with us here right now — whatever's easier for you! 😊
  ```

---

## Tidio Free Plan Includes:

✓ Unlimited chat conversations
✓ Mobile app (iOS + Android)
✓ 1 operator (you)
✓ Basic chatbot for FAQs
✓ Visitor tracking (see what page they're on)
✓ Email capture for offline messages
✓ Integration with email

---

## Alternative Option: WhatsApp Button

If you prefer a simpler setup using WhatsApp instead of Tidio, you can add a floating WhatsApp button by uncommenting the code already in your footer or adding this to your site:

```html
<a href="https://wa.me/17863705250?text=Hi%20Certified%20Nutra%20Labs%2C%20I%27m%20interested%20in%20contract%20manufacturing."
   target="_blank"
   style="
     position:fixed;
     bottom:24px;
     right:24px;
     background:#25D366;
     color:white;
     width:56px;
     height:56px;
     border-radius:50%;
     display:flex;
     align-items:center;
     justify-content:center;
     font-size:28px;
     box-shadow:0 4px 16px rgba(0,0,0,0.25);
     z-index:9999;
   "
>
  💬
</a>
```

---

## Recommendation

**Use Tidio if you want:**
- Professional branded chat interface
- Automatic trigger messages on specific pages
- Visitor analytics and tracking
- CRM features as you grow
- Lead capture when offline

**Use WhatsApp if you want:**
- Simplest setup (5 minutes)
- Customers already familiar with WhatsApp
- All conversations in one app you already use
- No new accounts needed

**For certifiednutralabs.com targeting B2B clients, Tidio is recommended** — it looks more professional and captures leads even when you're offline.

---

## Support

- **Tidio Help Center:** https://help.tidio.com
- **Tidio Support Email:** support@tidio.com
- **Tidio Status:** https://status.tidio.com

---

## Questions?

If you need help with setup, call: **(786) 370-5250**
Or email: **sales@certifiednutralabs.com**
