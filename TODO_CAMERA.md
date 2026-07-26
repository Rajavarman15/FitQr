# Camera Accessibility Improvements TODO

**Status: In Progress**

**Information Gathered:**
- ScannerFragment.kt (main scanner): CameraX/MLKit QR+CODE_128, basic permission request, no rationale/torch/accessibility
- ScanFragment.kt (legacy?): Single QR, registerForActivityResult, no ViewModel
- fragment_scanner.xml: Preview + overlay + result, no torch button
- CameraX deps ready (libs.versions.toml)
- Permissions in Manifest OK

**Plan:**
## Step 1: [COMPLETE] Understand files ✓

## Step 2: [COMPLETE] Permission UX (ScannerFragment.kt)
- Added registerForActivityResult replacing ActivityCompat.requestPermissions
- showPermissionRationaleDialog(): Explain why camera needed + Grant button
- Permanent deny: showAppSettingsDialog() → Settings intent
- Added imports: AlertDialog, Settings, Uri

## Step 3: [COMPLETE] Torch Toggle ✓
- Add torch button to fragment_scanner.xml (FloatingActionButton)
- Toggle cameraControl.torchOn() with state icon
- Accessibility label "Toggle flashlight"


## Step 4: [COMPLETE] Accessibility
- PreviewView contentDescription="QR scanner camera preview. Position QR code in center frame."
- Added importantForAutofill="no" 
- TODO_CAMERA.md Step 4 complete

## Step 5: [PENDING] Haptic/Sound Feedback
- VibratorManager EFFECT_CLICK on scan
- MediaPlayer beep (QR scanned)

## Step 6: [PENDING] UI Polish
- Pinch zoom (Preview.scaleType=FIT_CENTER → FILL_CENTER)
- Continuous scan toggle
- Loading overlay during API fetch
- Error states (no camera, low light)

## Step 7: [PENDING] Test & Complete
- Test permission flows, low light, TalkBack, landscape

**Next: Step 4 - Accessibility labels**
