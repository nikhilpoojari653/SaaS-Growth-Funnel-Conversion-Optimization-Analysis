---Activation Rate
SELECT
    COUNT(DISTINCT CASE WHEN event_type='activation' THEN user_id END) * 1.0 /
    COUNT(DISTINCT CASE WHEN event_type='signup' THEN user_id END) AS activation_rate
FROM funnel_events;

---TTFV
SELECT
    u.user_id,
    MIN(a.activation_date) - u.signup_date AS ttfv_days
FROM users u
JOIN activation_events a ON u.user_id = a.user_id
GROUP BY u.user_id;

---Trial → Paid Conversion
SELECT
    COUNT(DISTINCT p.user_id) * 1.0 / COUNT(DISTINCT t.user_id) AS trial_to_paid_conversion
FROM (SELECT DISTINCT user_id FROM funnel_events WHERE event_type='trial_start') t
LEFT JOIN (SELECT DISTINCT user_id FROM funnel_events WHERE event_type='paid') p
ON t.user_id = p.user_id;

---Revenue Impact
SELECT
    COUNT(DISTINCT s.user_id) AS current_paid_users,
    AVG(s.mrr) AS avg_mrr,
    COUNT(DISTINCT s.user_id) * AVG(s.mrr) AS current_mrr,
    (COUNT(DISTINCT s.user_id) * 1.05) * AVG(s.mrr) AS projected_mrr_if_activation_improves
FROM subscriptions s;

---Funnel Counts
WITH funnel AS (
    SELECT
        event_type,
        COUNT(DISTINCT user_id) AS users
    FROM funnel_events
    GROUP BY event_type
)
SELECT *
FROM funnel
ORDER BY 
    CASE event_type
        WHEN 'visit' THEN 1
        WHEN 'signup' THEN 2
        WHEN 'activation' THEN 3
        WHEN 'trial_start' THEN 4
        WHEN 'paid' THEN 5
    END;

---Channel Performance & CAC Proxy
WITH paid_users AS (
    SELECT DISTINCT user_id
    FROM funnel_events
    WHERE event_type = 'paid'
)
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT p.user_id) AS paid_users,
    c.monthly_spend / COUNT(DISTINCT p.user_id) AS cac_proxy
FROM users u
LEFT JOIN paid_users p ON u.user_id = p.user_id
JOIN channel_costs c ON u.acquisition_channel = c.channel
GROUP BY u.acquisition_channel, c.monthly_spend;

















