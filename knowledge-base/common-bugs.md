# Known Issues & Troubleshooting

## Login Issues

### "Invalid credentials" despite correct password
**Cause:** Account may be using a different auth method (Google/GitHub OAuth).
**Fix:**
1. Try "Sign in with Google" or "Sign in with GitHub" on the login page
2. If you're still locked out, use "Forgot Password" to set a password
3. Check for email typos — our system is case-insensitive but check for spaces

### SSO redirect loop
**Cause:** Usually a misconfigured ACS URL in the identity provider.
**Fix:** Ensure the ACS URL in your IdP matches exactly: `https://app.company.com/auth/saml/callback`
No trailing slash. Contact support if the issue persists after verifying.

### Session expires immediately
**Cause:** Browser clock out of sync causes JWT validation failures.
**Fix:** Sync your system clock. On macOS: System Preferences → Date & Time → Set Automatically.

---

## Data & Sync Issues

### Data not syncing across devices
**Cause:** Usually a caching issue or temporary connectivity problem.
**Fix:**
1. Hard refresh the page (Ctrl+Shift+R or Cmd+Shift+R)
2. Log out and log back in
3. Check your internet connection
4. If on a corporate network, check if the app domain is allowlisted

### Export shows fewer records than expected
**Cause:** Active filters are applied to the view before export.
**Fix:** Clear all filters before exporting. Click the filter icon → **Clear All Filters** → then export.

### Real-time updates not appearing
**Cause:** WebSocket connection dropped (often due to network proxies or firewalls).
**Fix:** Disable proxy/VPN temporarily to test. If it works, add our domain to the proxy allowlist.

---

## Performance Issues

### App is slow to load
**Steps to diagnose:**
1. Check status.company.com for any ongoing incidents
2. Try a different browser (we recommend Chrome or Firefox latest)
3. Clear browser cache: Settings → Privacy → Clear Browsing Data
4. Disable browser extensions one by one to identify conflicts

### Large exports timing out
**Cause:** Exports over ~50,000 records can timeout on slower connections.
**Fix:** Use date range filters to export in batches. We're working on async bulk export (in progress).

---

## API Issues

### 401 Unauthorized despite valid API key
**Cause 1:** Key may have been rotated or deleted.
**Fix:** Regenerate the key in Settings → API and update your application.

**Cause 2:** Key is being passed incorrectly.
**Fix:** Ensure the Authorization header is: `Authorization: Bearer YOUR_API_KEY` (not `Token` or `Basic`).

### 429 Rate Limit errors
**Limits:**
- Free plan: 100 requests/minute
- Pro plan: 1,000 requests/minute
- Business plan: 5,000 requests/minute

**Fix:** Implement exponential backoff in your API client. The `Retry-After` header tells you when to retry.

### Webhook deliveries failing
**Cause:** Our webhook delivery requires your endpoint to return 2xx within 10 seconds.
**Fix:**
1. Verify your endpoint is publicly accessible
2. Respond with 200 immediately, then process the payload asynchronously
3. Check webhook delivery logs in Settings → Webhooks → Delivery History

---

## Known Limitations (not bugs)

- **File uploads:** Max 100MB per file. For larger files, use our S3-compatible storage integration.
- **CSV imports:** Max 100,000 rows per file. Split larger files into batches.
- **SSO:** Available on Business and Enterprise plans only.
- **API rate limits:** Cannot be raised on self-serve plans. Contact sales for custom limits.
