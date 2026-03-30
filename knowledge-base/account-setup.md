# Account Setup Guide

## Creating Your Account

1. Go to app.company.com/signup
2. Enter your email and choose a password (or sign up with Google/GitHub)
3. Verify your email address via the confirmation link
4. Complete your profile (name, company, use case)

## Inviting Team Members

**Admins only:**
1. Go to **Settings → Team**
2. Click **Invite Member**
3. Enter their email address and select a role:
   - **Admin** — full access, can manage billing and team
   - **Editor** — can create and edit content, cannot manage billing
   - **Viewer** — read-only access

Invitations expire after 7 days. You can resend from Settings → Team.

## Single Sign-On (SSO) Setup

We support SAML 2.0 SSO with most identity providers (Okta, Azure AD, Google Workspace, etc.).

**Requirements:** SSO is available on Business and Enterprise plans only.

**Setup steps:**
1. Go to **Settings → Security → SSO**
2. Download our Service Provider metadata XML
3. Configure in your identity provider using that metadata
4. Enter your IdP's SSO URL and certificate in our settings
5. Test with one user before enabling org-wide

Detailed setup guides for each IdP are in our documentation at docs.company.com/sso.

## Resetting Your Password

If you're locked out:
1. Go to app.company.com/login
2. Click **Forgot Password**
3. Enter your email — you'll receive a reset link within 2 minutes
4. If you use SSO, you must reset your password through your identity provider

**Note:** If you signed up with Google or GitHub, you cannot set a separate password. Use that OAuth provider to log in.

## Two-Factor Authentication (2FA)

We strongly recommend enabling 2FA:
1. Go to **Settings → Security → Two-Factor Authentication**
2. Choose your method: Authenticator app (recommended) or SMS
3. Follow the setup instructions

**Enterprise accounts:** Admins can enforce 2FA for all team members from **Settings → Security → Require 2FA**.

## API Keys

To access our API:
1. Go to **Settings → API**
2. Click **Create API Key**
3. Name your key (e.g. "Production Server")
4. Copy the key — it won't be shown again

Rotate keys regularly and never commit them to version control.
