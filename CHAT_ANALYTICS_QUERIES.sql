-- Chat Analytics Queries for Supabase
-- Copy and paste these into Supabase SQL Editor to view chat data

-- ============================================
-- LEAD QUERIES
-- ============================================

-- 1. All Captured Leads (Most Recent First)
SELECT
  session_id,
  message::json->>'email' as email,
  message::json->>'phone' as phone,
  page_url,
  created_at
FROM chat_events
WHERE event_type = 'lead_captured'
ORDER BY created_at DESC;


-- 2. Leads from Last 7 Days
SELECT
  session_id,
  message::json->>'email' as email,
  message::json->>'phone' as phone,
  page_url,
  created_at
FROM chat_events
WHERE event_type = 'lead_captured'
  AND created_at >= NOW() - INTERVAL '7 days'
ORDER BY created_at DESC;


-- 3. Lead Count by Day
SELECT
  DATE(created_at) as date,
  COUNT(*) as leads_captured
FROM chat_events
WHERE event_type = 'lead_captured'
GROUP BY DATE(created_at)
ORDER BY date DESC;


-- ============================================
-- CONVERSATION QUERIES
-- ============================================

-- 4. Full Conversation for a Specific Lead
-- Replace 'PASTE_SESSION_ID_HERE' with actual session_id
SELECT
  cm.role,
  cm.content,
  cm.created_at
FROM chat_messages cm
WHERE cm.session_id = 'PASTE_SESSION_ID_HERE'
ORDER BY cm.created_at ASC;


-- 5. All Conversations with Lead Contact Info
SELECT
  ce.session_id,
  ce.message::json->>'email' as email,
  cm.role,
  cm.content,
  cm.created_at
FROM chat_events ce
JOIN chat_messages cm ON ce.session_id = cm.session_id
WHERE ce.event_type = 'lead_captured'
ORDER BY ce.created_at DESC, cm.created_at ASC;


-- ============================================
-- USAGE ANALYTICS
-- ============================================

-- 6. Chat Sessions by Event Type (Overview)
SELECT
  event_type,
  COUNT(*) as event_count
FROM chat_events
GROUP BY event_type
ORDER BY event_count DESC;


-- 7. Daily Chat Activity
SELECT
  DATE(created_at) as date,
  COUNT(DISTINCT session_id) as unique_sessions,
  COUNT(*) as total_events
FROM chat_events
GROUP BY DATE(created_at)
ORDER BY date DESC;


-- 8. Chat Opens vs Lead Captures (Conversion Rate)
SELECT
  (SELECT COUNT(DISTINCT session_id) FROM chat_events WHERE event_type = 'chat_opened') as total_chats_opened,
  (SELECT COUNT(*) FROM chat_events WHERE event_type = 'lead_captured') as total_leads,
  ROUND(
    (SELECT COUNT(*)::numeric FROM chat_events WHERE event_type = 'lead_captured') /
    NULLIF((SELECT COUNT(DISTINCT session_id)::numeric FROM chat_events WHERE event_type = 'chat_opened'), 0) * 100,
    2
  ) as conversion_rate_percent;


-- 9. Most Active Pages (Where Chat Opens)
SELECT
  page_url,
  COUNT(*) as chat_opens
FROM chat_events
WHERE event_type = 'chat_opened'
GROUP BY page_url
ORDER BY chat_opens DESC
LIMIT 10;


-- 10. Average Messages Per Session
SELECT
  AVG(message_count) as avg_messages_per_session
FROM (
  SELECT
    session_id,
    COUNT(*) as message_count
  FROM chat_messages
  GROUP BY session_id
) as session_stats;


-- 11. Sessions with Most Messages (High Engagement)
SELECT
  cm.session_id,
  COUNT(*) as message_count,
  MIN(cm.created_at) as first_message,
  MAX(cm.created_at) as last_message,
  ce.message::json->>'email' as email
FROM chat_messages cm
LEFT JOIN chat_events ce ON cm.session_id = ce.session_id AND ce.event_type = 'lead_captured'
GROUP BY cm.session_id, ce.message
ORDER BY message_count DESC
LIMIT 20;


-- ============================================
-- TIME-BASED ANALYTICS
-- ============================================

-- 12. Peak Chat Hours
SELECT
  EXTRACT(HOUR FROM created_at) as hour_of_day,
  COUNT(*) as chat_opens
FROM chat_events
WHERE event_type = 'chat_opened'
GROUP BY EXTRACT(HOUR FROM created_at)
ORDER BY hour_of_day;


-- 13. This Week's Activity
SELECT
  event_type,
  COUNT(*) as count
FROM chat_events
WHERE created_at >= DATE_TRUNC('week', NOW())
GROUP BY event_type
ORDER BY count DESC;


-- ============================================
-- LEAD QUALITY METRICS
-- ============================================

-- 14. Leads with Phone Numbers (Higher Quality)
SELECT
  session_id,
  message::json->>'email' as email,
  message::json->>'phone' as phone,
  created_at
FROM chat_events
WHERE event_type = 'lead_captured'
  AND message::json->>'phone' IS NOT NULL
  AND message::json->>'phone' != ''
ORDER BY created_at DESC;


-- 15. Average Time to Lead Capture
SELECT
  AVG(
    EXTRACT(EPOCH FROM (lead_time - chat_open_time))
  ) / 60 as avg_minutes_to_lead_capture
FROM (
  SELECT
    ce_open.session_id,
    ce_open.created_at as chat_open_time,
    ce_lead.created_at as lead_time
  FROM chat_events ce_open
  JOIN chat_events ce_lead ON ce_open.session_id = ce_lead.session_id
  WHERE ce_open.event_type = 'chat_opened'
    AND ce_lead.event_type = 'lead_captured'
) as lead_timing;


-- ============================================
-- EXPORT QUERIES
-- ============================================

-- 16. Export All Leads (CSV-ready)
SELECT
  ce.session_id,
  ce.message::json->>'email' as email,
  ce.message::json->>'phone' as phone,
  ce.page_url,
  ce.created_at::date as date,
  ce.created_at::time as time,
  (SELECT COUNT(*) FROM chat_messages WHERE session_id = ce.session_id) as total_messages
FROM chat_events ce
WHERE ce.event_type = 'lead_captured'
ORDER BY ce.created_at DESC;


-- 17. Export Recent Conversations (Last 24 Hours)
SELECT
  ce.session_id,
  ce.message::json->>'email' as email,
  cm.role,
  cm.content,
  cm.created_at
FROM chat_events ce
JOIN chat_messages cm ON ce.session_id = cm.session_id
WHERE ce.event_type = 'lead_captured'
  AND ce.created_at >= NOW() - INTERVAL '24 hours'
ORDER BY ce.created_at DESC, cm.created_at ASC;
