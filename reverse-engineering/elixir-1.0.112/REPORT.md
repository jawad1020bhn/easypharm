# Elixir 1.0.112 (com.elixir.pharmacie) — reverse engineering report

Artifacts analysed (not committed; kept in `.tools/`):
- `Elixir-1.0.112-split-apks (2).zip` (.001 + .002) → `base.apk`, `split_config.arm64_v8a.apk`, `split_config.en/es/xxhdpi.apk`
- `base.apk` SHA-256 `d7335404fb0232ae47567863d9bcdc43169cf01e0fc336c55785fbef1cd34b1e`
- `libapp.so` (arm64, 17.2 MB, Dart AOT snapshot) SHA-256 `03f14739912b14811a9d021b3fc015e413ddec4712fe1f3b81807908a79299b9`

## App
- Package `com.elixir.pharmacie`, version 1.0.112 (build 122), min SDK 24, target SDK 36.
- Flutter app. Only Java class of its own: `com.elixir.scan.MainActivity`.
- Signed v2 + v3 (no v1 signature).
- Dart source: 434 `package:elixir/...` files (`main.dart` plus modules: redesign 132, features 109, chifa 89, core 40, services 24, shared 15, l10n 7, tutorials 7, utils 6, data 4). Full list: `app_dart_files.txt`.

## Feature modules (from `features/`)
adhesion, ai-assistant, auth, checkout, chifa, elixir-hub, feature-requests, inventaire-dashboard, invoice, invoice-save, invoice-scan, menu, notifications, onboarding, password-recovery, payment, pharmacy-setup, report-problem, staff-management, stock, sync-agent, telegram.

## Backend endpoints referenced by the app
Host pattern: `*.elixir-dz.com`
- `api-retail.elixir-dz.com` — Supabase backend (`.env`: `SUPABASE_URL`); public audio/guide media under `/storage/v1/object/public/app-media/`; `/rest/v1/`-style RPC calls.
- `domain-service.elixir-dz.com` — `/api/pharmacie/membres`, `/xpert/validate`
- `facture-service.elixir-dz.com` — `/api/v1/bonus`, `/api/v2/invoices/{upload,tasks}`, WebSocket `wss://…/api/v2/invoices/ws`
- `llm-service.elixir-dz.com` — `/chat`, `/transcribe`, `/usage` (AI assistant)
- `service-payment.elixir-dz.com` — `/api/payment`, `/api/payment/create-checkout`
- `controlino.elixir-dz.com` — `/api/leads`, `/api/meta/registration-context`, `/api/notifications/receipt`, `/api/updates/mobile/checker` (in-app update check)
- `notify.elixir-dz.com`, `elixir-dz.com/download`
- Third parties: WhatsApp (`wa.me`), Telegram (`t.me`), Facebook page, Google Play listing, YouTube thumbnails.

## Security notes
1. `assets/flutter_assets/.env` ships a Supabase **anon** key inside the APK. Anon keys are designed to be public, so the real protection is Row Level Security on the database. Verify RLS on every table the anon role can reach.
2. No other hard-coded secrets (API keys, tokens, passwords) were found by pattern scan of `libapp.so` strings.
3. Permissions include `RECORD_AUDIO`, `CAMERA`, `READ_PHONE_STATE`, storage, and ad-ID permissions; confirm each is needed.
4. Pairip license-check wrapper is present in `base.apk`.

## Limits of this analysis
- Full Dart pseudo-code decompilation was not possible in this sandbox. The tool (blutter) must compile the Dart VM from source, which pulls dependencies from hosts that are blocked here (`chromium.googlesource.com`, `storage.googleapis.com`).
- Results above come from the snapshot's embedded strings and symbol names (86,235 strings in `libapp.so`), which is solid for structure, endpoints and features, but not for control flow or business logic.
- To go further: run blutter on a machine with unrestricted network access (`python3 blutter.py <apk-lib>/arm64-v8a out`) and point the analysis at its `asm/` output.

---

## Full decompilation (blutter, Dart 3.9.2) — results

Built blutter from source in this sandbox (Dart 3.9.2 VM from `github.com/dart-lang/sdk` tag `3.9.2`, ICU 72 headers, capstone 5.0.7, clang 22 via `ziglang`). It ran cleanly on `libapp.so`:

- Dart version **3.9.2**, snapshot hash `97ff04a728735e6b6b098bdf983faaba` (matches REA's independent read).
- Output: 2,012 assembly/pseudo-code files, `objs.txt` (object pool, 92k lines), `pp.txt` (pool summary), `blutter_frida.js` (hooking template), `ida_script/` (IDA struct import).
- The app's own code: **9,468 functions across 425 files** under `package:elixir/`.

Committed artifacts in this folder:
- `app_functions.csv`: every recovered app function (file, class, signature).
- `app_endpoints.json`: every backend URL and the functions that reference it.

The full blutter output (about 209 MB) is kept out of Git in `.tools/out/`.

### Backend call map (endpoint → app function)
| Endpoint | Used by |
|---|---|
| `service-payment…/api/payment`, `/create-checkout` | `features/payment/data/payment_service.dart` (`checkStatus`, `createCheckout`) |
| `facture-service…/api/v2/invoices/upload`, `/tasks`, WebSocket `/ws` | `core/constants/constants.dart` (upload, task status, progress tracking) |
| `facture-service…/api/v1/bonus` | `core/network/bonus_api.dart` |
| `llm-service…/chat`, `/transcribe`, `/usage` | `features/ai-assistant/data/` (`ai_sse_client`, `ai_api`) |
| `domain-service…/api/pharmacie/membres` | `redesign/screens/members/members_api.dart` |
| `domain-service…/xpert/validate` | `services/xpert_service.dart` (XPERT link/QR validation) |
| `controlino…/api/updates/mobile/checker` | `core/services/app_update_service.dart` (in-app update check) |
| `controlino…/api/meta/registration-context` | `features/auth/…/auth_controllerr.dart` |
| `controlino…/api/notifications/receipt` | `services/notification_receipts.dart` |
| `controlino…/api/leads` | `features/sync-agent/…/sync_agent_page.dart` (human help request) |
| `api-retail…/storage/v1/object/public/app-media/guides` | `core/services/medias_guides.dart` |

### Supabase tables and realtime
Table and RPC names found in the object pool: `chifa_patients`, `chifa_dossiers`, `chifa_montants`, `chifa_actions`, `join_requests`, `elixir_alerts_v2`, `agent_bindings`, `pending_software`, `track_events`/`p_events`, `pharmacy_id`, `own_pharmacy_active`. The app subscribes to `postgres_changes` (realtime) and uses `access_token` / `refresh_token` auth flows.

### Major features and their code
- **Auth (245 functions):** `AuthController`, `loadCurrentUser`, `_checkPharmacyGate`, `_fetchAndCacheAdmin`, `profileCompleteOnServer`, subscription period calculation.
- **Payment (31):** `PaymentController.startCheckout`, `createCheckout`, `checkStatus`, `verifyPayment`, deep-link success/failure handlers.
- **Invoices (457):** `SavedInvoicesController`, `insertInvoice`, `deleteInvoiceById`, duplicate-invoice checks, price history (`lastPurchaseFor`, `priceFor`), upload and progress tracking via the invoice service.
- **Stock (45):** `fetchStock`, `fetchMedications` (paged), low-stock logic (`estBas`, `_seuilBas`), expiry tracking (`joursRestants`).
- **Chifa tools (130):** patient and dossier models, role and centre formatting, service counts.
- **AI assistant (356):** SSE chat client, transcription, monthly usage, offline queue (`usage_queue_v1`, `_enqueue`, `flush`).
- **Sync agent (99):** software pairing and activation (`agent_bindings`, `pending_software`), agent sync reporting.
- **Local storage:** SQLite (`sqlite_error`), SharedPreferences, `notif_receipt_queue`, `tutoriels_progress_v1`.
- **Notifications:** FCM token handling, receipts, alerts (`elixir_alerts_v2`).

### Security notes from the decompiled code
1. Hard-coded Supabase anon key in `.env` (as before). Confirm RLS on every table listed above, especially `chifa_*`, `join_requests`, and `agent_bindings`, since the app talks to them directly.
2. The app stores an offline queue (`usage_queue_v1`, `notif_receipt_queue`) in local storage. Check that these don't keep access tokens or personal data in plaintext.
3. Payment verification happens client-side through deep-link callbacks (`onDeepLinkSuccess`). The server should validate payment status before granting access. Check this on the backend.
4. Pairing and `join_requests` flows let a user request access to a pharmacy. Confirm the server enforces ownership checks.

### Limits
- blutter output is assembly with Dart calls annotated, not clean Dart source. The function names, signatures, endpoints, and object-pool strings are reliable. Control flow inside functions needs reading the assembly or a manual rewrite.
- Some names are obfuscated or stripped in the Dart snapshot; those show up as `_`, `[closure]`, or anonymous entries.
