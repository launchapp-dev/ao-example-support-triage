---
ticket_id: ticket-005
from: diana.ross@bigretail.com
subject: "API returning 429 errors constantly — we upgraded to Business plan and still getting rate limited"
received_at: 2026-03-30T10:30:00Z
account_type: business
---

Hello,

We upgraded from Pro to Business plan two weeks ago specifically because we needed higher API rate limits. Your documentation says Business plan gets 5,000 requests/minute, but we're still hitting 429 errors.

Looking at our API logs, it seems like we're still being limited at 1,000 requests/minute (the Pro plan limit). It appears our plan upgrade didn't update our API rate limit tier.

We're building a data pipeline that processes customer orders in real-time and the rate limiting is causing significant delays and errors in production.

Can you check if our account is correctly provisioned for Business plan API limits?

Account: bigretail.com
API Key: biz_test_... (I can provide the full key if needed)

Diana Ross
Platform Engineering, Big Retail Inc.
