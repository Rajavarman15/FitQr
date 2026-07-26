# Fix Scanner to Scan Screenshotted QR Codes - COMPLETED

## Problem
Scanner doesn't scan QR codes that are:
1. Generated in the app
2. Displayed on screen
3. Screenshotted using the device

## Root Cause
- Heavy image preprocessing was designed for low-contrast laser-engraved QR codes
- Strict validation that rejected simple "FIT-XXX" format
- QRData model couldn't handle simple format

## Solution Applied

### 1. ScannerFragment.kt - SIMPLE DIRECT SCANNING
- Replaced heavy preprocessing with simple direct ML Kit scanning
- ML Kit handles image processing internally
- Removed complex ImageAnalysis analyzer
- Added inline simple processing in startCamera()

### 2. ScannerViewModel.kt - FLEXIBLE VALIDATION
- Added extractFittingIdFlexible() - accepts more formats:
  - FIT-001 (digits)
  - FIT-XXX (alphanumeric)
  - FITQR:FIT-XXX:TYPE:TRACK
  - JSON format with id/qr fields
- Bypasses strict QRValidator for direct simple scanning

### 3. QRData.kt - SIMPLE FORMAT PARSING
- Added parseSimple() - converts "FIT-XXX" to QRData
- Shows as "Unknown" type/track until fitting found in DB

## What Changed

### Before:
- Heavy preprocessing (grayscale, contrast, sharpening)
- Strict validation requiring exact FIT-\d{1,4}
- QRData only handled JSON format

### After:
- Simple direct ML Kit scanning
- Flexible format detection
- Simple format shows as "Unknown" fitting until DB lookup

## Test
1. Generate QR code in app (Settings > Add Fitting)
2. Screenshot the QR code
3. Open scanner and try to scan the screenshot
