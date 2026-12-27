# Phase 2 — real Telegram (NOT in sample v1)

Sample v1 has **no Telegram connection at all**. Phase 2 adds it,
only after Edwin approves and the sample runs on his iPhone.

## Library
- **TDLibKit** (Swiftgram) via Swift Package Manager:
  `https://github.com/Swiftgram/TDLibKit` — official TDLib wrapped
  for Swift. Binary is ~300 MB; it is declared (commented out) in
  `project.yml` and deliberately **not fetched** in v1.
- Credentials: Edwin types his own `api_id` / `api_hash` inside the
  app (already saved to Keychain by the v1 onboarding). They never
  go in chat or source code. Use a **secondary Telegram account**.

## Wiring map (UI already built in v1)
| v1 UI step | TDLib call |
|---|---|
| api_id / api_hash | `setTdlibParameters` |
| phone number | `setAuthenticationPhoneNumber` |
| OTP code | `checkAuthenticationCode` |
| 2FA password (add field) | `checkAuthenticationPassword` |

## Drive engine
1. Create/find one private channel named `TeleVault` on the account.
2. Upload: `ChunkPlanner` splits >1.9 GB into parts; each part is a
   document message; message IDs are written into `PartRef`s.
3. Manifest: `DriveManifest` JSON stored (a) in the App Group
   container `group.com.edwin.televault` for the File Provider
   extension, (b) as a pinned file message in the channel so a new
   phone can rebuild the index.
4. Download: fetch part messages, join in order, verify size
   (SHA-256 per part optional).
5. Rename/move/delete: manifest-only for rename/move; delete also
   deletes the part messages.
6. Files app: register `NSFileProviderDomain` after login; the
   extension skeleton in `FileProvider/` reads the App Group
   manifest. **Must be tested on Edwin's iPhone, especially if the
   app is re-signed via SideStore** — the in-app file manager is
   the guaranteed surface.

## Risks to keep in front of Edwin
- Heavy storage use can limit/ban the Telegram account. Secondary
  account + test files first; never the only copy of client work.
- "1 PB" is not promised by Telegram.
- iOS background upload limits: large uploads need the app open /
  background URLSession-style handling via TDLib; test with a big
  file before trusting it.
