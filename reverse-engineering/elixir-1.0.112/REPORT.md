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
