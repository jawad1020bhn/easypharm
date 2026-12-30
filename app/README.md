# Pharmacie (com.fectis.pharma)

Free, offline, no account. V1 features:

- **Scanner une facture**: camera photo, on-device OCR (ML Kit), review and edit, then save to stock.
- **Stock**: local SQLite. Alerts for low stock (5 or fewer) and for expiry within 90 days, or expired.
- **Importer / exporter CSV**: header `name,qty,unit_price,lot,expiry`. Excel opens the CSV.

Not in V1: barcode, Chifa tools, guides, AI assistant (needs a paid backend).

## Build

Built by GitHub Actions (`.github/workflows/app-apk.yml`). The Android project is generated
in CI, so only Dart code is committed. Run tests locally with `flutter test` after
`flutter create --platforms=android --org com.fectis --project-name pharma .`.

The release APK is currently signed with the debug key. Create an upload keystore before
publishing to users.

## Known limits

- The OCR line parser is heuristic and unverified against real factures. Unmatched lines are
  shown for manual entry, never guessed. Test it on a sample invoice first.
- Review edits apply per line; deleting a line removes it before saving.
