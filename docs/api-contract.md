# API contract

NikoWirra has no backend of its own. Every request goes straight to the
existing WIRRA Next.js API at `https://wirra.co.ke`, shared with the
website. This file tracks every endpoint the app actually calls; keep it in
sync by hand as features are added (see the WIRRA repo's own
`src/app/api/**` for the source of truth).

## Auth

All of these are plain JSON POST endpoints added in the WIRRA repo
specifically for native clients (the website keeps using its own httpOnly
cookie session; these are additive, not a replacement for it).

- `POST /api/auth/mobile/login`
  Body: `{ email, password }`
  200: `{ accessToken, refreshToken, expiresIn, user }`
  403: `{ error, requiresVerification: true, userId }` if unverified

- `POST /api/auth/mobile/refresh`
  Body: `{ refreshToken }`
  200: `{ accessToken, refreshToken, expiresIn }` (refresh token is rotated — the old one is now invalid)
  401 if expired/revoked — the app must send the user back to login

- `POST /api/auth/mobile/logout`
  Body: `{ refreshToken }`
  200: `{ ok: true }` (revokes the refresh token)

- `POST /api/auth/mobile/google`
  Body: `{ idToken, role? }` (`idToken` from the platform Google Sign-In SDK; `role` only matters for brand-new accounts, defaults to `CUSTOMER`)
  200: `{ accessToken, refreshToken, expiresIn, user, requiresProfileCompletion }`

- `POST /api/auth/mobile/verify`
  Body: `{ userId, emailCode?, phoneCode? }`
  200: `{ accessToken, refreshToken, expiresIn, user }` (issues tokens directly — no password needed, since the app only has `userId` + codes from the register step)

- `POST /api/auth/register` (plain web endpoint, reused as-is — registration always goes through verification before any token is issued)
  Body: `{ name, email, phone, password, role, accountKind, companyName?, county? }`
  200: `{ requiresVerification: true, userId, email, phone, devEmailCode? }` (`devEmailCode` only appears outside production)

- `POST /api/auth/resend-code`, `POST /api/auth/forgot-password`, `POST /api/auth/reset-password` — same shapes as the website's forms; see `src/lib/validators.ts`.

Every other existing WIRRA API route accepts the same `accessToken` as an
`Authorization: Bearer <accessToken>` header — no other route needed any
change to support this (see `getSession()` in the WIRRA repo's
`src/lib/auth.ts`).

## Access token lifetime

Access tokens expire after `expiresIn` seconds (15 minutes). Call
`/api/auth/mobile/refresh` before then using the refresh token; store both
tokens with `flutter_secure_storage`, never in plain preferences.

## Phase 3 — core feature parity

All of these are existing WIRRA routes, called with the bearer access token
above; none of them needed any backend change.

- `GET /api/categories` → `{ categories: [{ id, name, specializations }] }`

### Customer

- `POST /api/requests` — create a service request.
  Body: `{ categoryId, description, county, town?, latitude?, longitude?, photoUrls?, budgetAmount?, budgetMethod? }`
- `GET /api/requests` — the customer's own requests, each with `quotations[]` and `booking`.
- `GET /api/quotations/pending-popups` — up to 5 unseen `PENDING` quotations (each call marks them seen); poll every 5s, matching the website's `QuotationPopupAlert`.
- `POST /api/quotations/:id/accept`, `POST /api/quotations/:id/decline`

### Professional

- `GET /api/professionals/me/online`, `POST /api/professionals/me/online` — `{ isOnline }`
- `GET /api/requests/nearby` — open/quoted requests in the professional's own category+county, each with a server-computed `distanceKm` when both sides have coordinates.
- `POST /api/requests/:id/decline` — dismiss a nearby request (`RequestDismissal`, never shown again).
- `POST /api/requests/:id/quotations` — submit a quote. Body: `{ amount, pricingMethod, estimatedCompletion?, message? }`
- `GET /api/hiring-requests/invitations` — invitations sent to this professional.
- `POST /api/hiring-requests/recipients/:recipientId/respond` — Body: `{ action: "ACCEPT" | "DECLINE" }`

### Messaging (both roles)

- `GET /api/messages` — thread list: `{ threads: [{ recipientId, jobTitle, otherParty, lastMessage, lastMessageAt, unread }] }`
- `GET /api/hiring-requests/recipients/:recipientId/messages` — `{ jobTitle, messages: [...] }` (also marks the other party's messages read)
- `POST /api/hiring-requests/recipients/:recipientId/messages` — Body: `{ body }`. Poll the GET every 8s while a conversation is open, matching the website.

### Uploads

- `POST /api/upload` — `multipart/form-data`, field name `file`, 8MB max, `image/jpeg|png|webp|gif` or `application/pdf`. Returns `{ url }`; pass `url` straight into `photoUrls` on `POST /api/requests`.

## Phase 4 — push notifications (Android only)

- `POST /api/notifications/device-token` — Body: `{ token, platform }` (`platform` is always `"android"` from this app; Windows has no FCM support, so it never calls this). Upserts by token, so re-registering on every app launch is correct and expected.
- `DELETE /api/notifications/device-token` — Body: `{ token }`. Called on logout so the signed-out device stops getting pushed to.

Every existing `notify()` call on the backend now also attempts a push to all of the user's registered devices — no per-feature wiring needed on either side. A push failure, or `FIREBASE_SERVICE_ACCOUNT_KEY` not being set at all, never affects the in-app notification itself.

## Phase 5 — real M-Pesa (Daraja sandbox) wallet funding

- `POST /api/mpesa/stk-push` — Body: `{ purpose: "WALLET_TOPUP", amount, phone }` (phone accepts `07xx…`, `+254…`, or `254…`). Starts a real Daraja STK push to the given phone. Response: `{ checkoutRequestId, amount, customerMessage }`. The wallet is **not** credited yet at this point — only once Safaricom's callback confirms payment.
- `GET /api/mpesa/status?checkoutRequestId=...` — Poll this (every ~2s is what the website does) until `status` leaves `"PENDING"`. Response: `{ status: "PENDING" | "SUCCESS" | "FAILED", resultDesc, mpesaReceiptNumber, amount }`. On `"SUCCESS"`, `GET /api/wallet` will already reflect the new balance.
- There is no app-side "subscription" purpose — that's web/dashboard-only for now.

This app has no production M-Pesa shortcode yet; all testing so far is against Safaricom's sandbox (shortcode `174379`), which auto-completes STK pushes without a real phone PIN prompt when using Safaricom's published sandbox test MSISDN.
