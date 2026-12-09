# Play Console "Data Safety" form — draft

This is a draft of the answers for Play Console's Data Safety section when
the user is ready to submit NikoWirra to Google Play. **This file is not a
submission of anything — nothing in this repo talks to Play Console.** Per
the project's critical rules, the app must not be submitted to any store
without the user's own separate, explicit go-ahead.

Privacy policy URL to use: `https://wirra.co.ke/privacy`

## Does your app collect or share any of the required user data types?

Yes.

## Data types collected

| Category | Data | Collected? | Shared? | Purpose |
|---|---|---|---|---|
| Personal info | Name | Yes | No | Account functionality |
| Personal info | Email address | Yes | No | Account functionality, communications |
| Personal info | Phone number | Yes | No | Account functionality, M-Pesa payments |
| Location | Approximate or precise location | Yes (optional, permission-gated) | No | App functionality (nearby requests/professionals) |
| Financial info | Payment info (M-Pesa transaction reference, amount) | Yes | No | App functionality (wallet/subscription) — we never collect or store the M-Pesa PIN |
| Messages | In-app messages | Yes | No | App functionality (customer/professional messaging) |
| App activity | App interactions (requests, quotations, bookings) | Yes | No | App functionality, analytics |
| Device/other IDs | Device or other IDs (FCM push token) | Yes | No | App functionality (push notifications) |
| App info and performance | Crash logs, diagnostics (Crashlytics) | Yes | No | Analytics (crash/error reporting) |

Notes for whoever fills this in on Play Console:
- "Shared" is answered No throughout because data goes only to the WIRRA
  backend (same company), not to a separate third party for their own use.
  Payment processing via Safaricom M-Pesa is a standard payment-processor
  exception in Play Console's own flow — confirm current Play Console
  guidance when filling this in, since Google's categorization of payment
  processors has changed before.
- All of the above is encrypted in transit (HTTPS only).
- Users can request account/data deletion — point this at whatever support
  contact/flow the user wants to use for deletion requests before
  submitting (Play Console requires either an in-app deletion flow or a
  documented process).

## Is all of the user data collected by your app encrypted in transit?

Yes.

## Do you provide a way for users to request that their data be deleted?

To confirm/decide before submitting — there's no in-app "delete my account"
flow today. The user should either add one, or document a support-based
deletion process (e.g., an email address) before this form is actually
submitted.
