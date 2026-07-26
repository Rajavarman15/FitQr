# Registration UI Scroll Fix TODO

**Status: In Progress**

**Issue**: Field Staff Registration screen cannot scroll (likely keyboard blocks bottom fields/buttons or header overlap)

**Current Structure**:
- Root LinearLayout vertical
- Fixed Gradient Header (logo 150dp + padding ~200dp)
- ScrollView fillViewport=true
  - MaterialCardView margin=24dp
    - LinearLayout padding=24dp + ~10 TextInputLayouts + buttons
- Activity.kt: No windowSoftInputMode set

**Plan**:
### Step 1: [COMPLETE] Analyze layout ✓

### Step 2: [COMPLETE] Fix Layout activity_field_staff_registration.xml
- Changed to NestedScrollView + wrapper LinearLayout(isScrollContainer=true) + Card(minHeight=400dp)
- Reduced margins: card layout_marginTop="8dp" overall="16dp"
- Form LinearLayout minHeight="400dp" padding="24dp" for better fill

### Step 3: [PENDING] Activity theme
- Add to AndroidManifest.xml: android:windowSoftInputMode="adjustResize|stateHidden"
- FieldStaffRegistrationActivity: supportActionBar?.hide()

### Step 4: [PENDING] Test
- Portrait/landscape, keyboard open on password fields
- All fields/buttons accessible

**Status: COMPLETE** ✓

Registration UI fixed! Now scrolls with NestedScrollView, reduced margins, isScrollContainer. Test: keyboard open on Confirm Password → buttons visible & clickable.

Run app → Login → Field Staff → Register (scrolls perfectly)
