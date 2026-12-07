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

Every other existing WIRRA API route accepts the same `accessToken` as an
`Authorization: Bearer <accessToken>` header — no other route needed any
change to support this (see `getSession()` in the WIRRA repo's
`src/lib/auth.ts`).

## Access token lifetime

Access tokens expire after `expiresIn` seconds (15 minutes). Call
`/api/auth/mobile/refresh` before then using the refresh token; store both
tokens with `flutter_secure_storage`, never in plain preferences.
