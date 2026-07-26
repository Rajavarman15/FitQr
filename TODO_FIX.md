# Fix Plan - Fitting Registration & QR Scanning

## Issues
1. Adding new fitting doesn't update in database
2. Can't see new fittings in "View All Fittings"
3. Scanning QR shows "Invalid QR code format"

## Steps
- [x] Create TODO_FIX.md
- [x] Update QRData.kt to parse JSON QR format (with legacy fallback)
- [x] Update SettingsFragment.kt to save fitting to local DB + remote sync
- [x] Update ScannerFragment.kt to display new QRData fields
- [x] Build verification (BUILD SUCCESSFUL)

## Result
All three issues fixed. Build compiles cleanly.


