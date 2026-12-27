# TeleVault — iPhone Sample v1

Ninte own build, bro. Reel-ile Tele2Drive (Telegram = Windows drive)
pole, ithu **iPhone version**: Telegram private channel oru drive
aayi, app-inu ullil file manager, pinne Files app-il location
(Phase 2).

> **Honest status:** Sample v1 aanu. UI + core logic ready.
> **Telegram login/upload ithuvare illa** (Phase 2, TDLib).
> iOS compile Muse VM-il verify cheyyan pattiyilla — avide iOS SDK
> illa (Xcode.xip pending). Core logic Linux-il unit test pass aanu
> (14 tests). Ninte Mac-il first build aanu real check.

## Ippol work cheyyunnathu (v1)

- Onboarding: api_id / api_hash form (Keychain-il save aavum,
  phone-inu purathu pokilla), phone + OTP screens — **UI mathram,
  network call onnum illa**
- Files tab: demo folders/files, search, storage card, new folder,
  delete, document picker vazhi file upload queue-il idam
- Transfers tab: queue, progress bar, pause/retry UI
- Settings: warnings, API keys remove, setup veendum kaanikkam
- Core (`TeleVaultCore`): drive index (add/rename/move/delete/
  search), 1.9 GB chunk planner, manifest JSON, transfer queue —
  **14 unit tests pass** (Linux Swift 6.4.4)
- File Provider extension skeleton (Files app location, Phase 2)

## Phase 2-il varunnathu (approval kazhinju mathram)

Real Telegram login (TDLibKit, ~300 MB), private channel create,
upload/download parts, manifest sync, Files app-il TeleVault
location. Details: `Docs/PHASE2-TDLIB.md`.

## Mac illathe set cheyyan (ippol Mac kayyil illa enkil)

Randu karyangal separate aanu: **app build**-um **SideStore
first-time setup**-um.

### A. App build — own Mac venda ✅
GitHub-inte cloud Mac build cheyyum (`.github/workflows/build-ipa.yml`
ready aanu):
1. Code GitHub repo-il iduka (public/private — thazhe nokkuka).
2. Repo → **Actions** tab → "Build unsigned IPA (SideStore)" →
   **Run workflow**.
3. Build kazhinjaal **TeleVault-unsigned-ipa** artifact download
   cheyyuka. iPhone Safari-il download cheythaal Files app-il
   varum (zip aanenkil unzip cheythu `.ipa` edukuka).
4. SideStore open cheythu **My Apps → +** → IPA select cheyyuka.
   SideStore ninte free Apple ID vechu sign cheythu install cheyyum.

Workflow-il **secrets onnum illa, Apple ID-um illa** — IPA unsigned
aanu, signing phone-il thanne nadakkum.

**Repo public or private? Edwin decide cheyyanam, repo undakkunnathinu
munne:**
- **Public repo:** macOS build minutes **free + unlimited**.
  Pakshe code ellarkkum kaanam. Code-il secrets onnum illa
  (api_id/api_hash app-inu ullil mathram), athu kond public safe
  aanu — pakshe ninte app idea/code public aavum.
- **Private repo:** code private, pakshe free minutes limited aanu,
  macOS minutes **10x count** cheyyum (oru 10-min build = 100 min).
  Month-il kurachu builds mathram free aayi pattum.

### B. SideStore first-time setup — ANY computer orikkal venam ⚠️
Ithu phone-only aayi cheyyan **pattilla** (current iOS-il).
SideStore-inu pairing file undakkan oru computer + cable orikkal
venam — **Windows / Linux / Mac ethu aayaalum mathi**, own Mac
thanneyavanam ennu illa. Friend-inte / shop-ile computer aayaalum
mathi, pakshe:
- **Spare (second) Apple ID** use cheyyuka, main ID borrowed
  computer-il type cheyyaruthu.
- Setup kazhinjaal aa computer-il ninnu **log out** cheyyuka.
- iloader install cheythu, iPhone cable connect cheythu Trust
  koduthu, **Install SideStore (Stable)** — SideStore 0.7.0+
  aayirikkanam (pazhaya version-il Apple sign-in work aavilla).
- Phone-il: Settings → General → VPN & Device Management → Trust.
  Developer Mode on cheyyuka (Settings → Privacy & Security).
- Local VPN: **LocalDevVPN ippo App Store-il illa** — pakaram free
  **WireGuard** app. SideStore → Settings → User Customizations →
  Export WireGuard Config → WireGuard-il import + on → SideStore-il
  **EMProxy (WireGuard) Server** on cheyyuka.

### C. Athinu shesham — ellam phone-only ✅
Refresh, puthiya IPA install, update — ellam iPhone-il thanne
(Wi-Fi + WireGuard on aakki Refresh All). Computer veendum
vendathu: iOS update/reset kazhinju pairing file expire aayaal,
allenkil SideStore thanne expire aavan vittal mathram.

## Mac-il build cheyyan (MacBook Air M5 + iPhone 16)

1. Mac-il **Xcode** install cheyyuka (App Store, free). First open
   cheythu components install cheyyan viduka.
2. **XcodeGen** install: Terminal-il `brew install xcodegen`
   (Homebrew illenkil https://brew.sh nokkuka).
3. Ee zip unzip cheythu folder-il Terminal open cheyyuka:
   ```
   cd televault-iphone
   xcodegen generate
   open TeleVault.xcodeproj
   ```
4. Xcode-il **TeleVault** target select cheyyuka →
   *Signing & Capabilities* → *Team*: ninte **Personal Team**
   (Apple ID login cheythaal mathi, paid venda).
   **TeleVaultFileProvider** target-inum same team select cheyyuka.
5. Bundle ID `com.edwin.televault` error kaanichaal, randu
   target-ilum cheriya change cheyyuka (eg. `com.edwin.televault2`
   + `.fileprovider`). App Group error vannal entitlements
   randilum + extension Info.plist-ilum same puthiya group name
   iduka.
6. iPhone USB/Wi-Fi connect cheyyuka, phone-il **Trust** kodukkuka,
   Xcode top-il ninte iPhone select cheythu **Run (▶)**.
7. Phone-il app open aavumbol "Untrusted Developer" vannal:
   Settings → General → VPN & Device Management → ninte Apple ID
   → Trust.

Error vannal screenshot ayakkuka — fix cheyyam. **api_id/api_hash
chat-il ayakkaruthu**, app-inu ullil mathram type cheyyuka
(Phase 2 muthal aanu athu use aavunnathu, ippol demo mathram).

## ⚠️ 7-day expiry — permanent solution options

Free Apple ID signing **7 days** kazhinjaal app open aavilla.
Max **3 apps** (SideStore-um count cheyyum). Randu vazhi:

### Option A — Free: SideStore auto-refresh
- One-time computer setup (iloader vazhi SideStore install —
  Windows/Linux/Mac ethu aayaalum mathi), pinne phone-il thanne
  re-sign/refresh cheyyam — computer veendum venda.
- Refresh nadakkunnathu Wi-Fi + local VPN (WireGuard; LocalDevVPN
  App Store-il ninnu poyi) vazhi;
  Shortcuts automation vechu daily auto-refresh set cheyyam.
- **Background refresh guarantee illa** — iOS automation miss
  aayaal app expire aavum, manual refresh cheyyendi varum.
- Expire aayaalum **files safe aanu**: files Telegram channel-il
  aanu, app data-um phone-il thanne. **App delete cheyyaruthu** —
  refresh cheythaal ellam thirichu varum.
- **File Provider (Files app) extension SideStore re-signing-il
  work cheyyumo ennu ninte iPhone-il test cheyyanam.** Guarantee
  ulla surface app-inu ullile file manager aanu; Files app bonus.

### Option B — Paid: Apple Developer Program (₹8,700/year, India)
- Signing **1 year** validity — 7-day problem illa.
- TestFlight: each build **90 days**, friends-inum ayakkam.
- App Store: permanent, pakshe **review risk** und — Telegram-ine
  storage aayi use cheyyunna app Apple reject cheyyan chance und.
  Personal use-inu ad-hoc/dev signing thanne mathi.

### ❌ Enterprise certificate services — venda
Cheap "lifetime signing" services enterprise certificate aanu
use cheyyunnathu. Certificate revoke aayaal app pokum, security
risk-um und. **Telegram login ulla app ninte own signing-il
mathram** — vere aarum sign cheyyaruthu.

**Suggestion:** Sample test free route (Xcode direct / SideStore).
App daily use aavum ennu urappaayaal paid Developer edukkam.

## ⚠️ Telegram warnings

- **Secondary account + test files mathram** first. Heavy storage
  use account limit/ban vare pokam.
- **"1 PB free" guarantee alla.** Telegram total limit paranjittilla
  ennu mathram; eppol venelum change cheyyam.
- Wedding client files-inte **only copy** ivide idaruthu.
- 2 GB-inu mukalil file 1.9 GB parts aayi split aavum (core ready).

## Project structure

```
televault-iphone/
  App/                 SwiftUI app (iOS 17+)
  FileProvider/        Files app extension skeleton (Phase 2)
  Packages/TeleVaultCore/   Pure-Swift core + tests
  Docs/PHASE2-TDLIB.md Phase 2 plan
  project.yml          XcodeGen spec
```

Core tests veendum odikkan (Mac-ilum pattum):
```
cd Packages/TeleVaultCore && swift test
```
