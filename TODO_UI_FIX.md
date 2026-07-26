# UI Unresponsiveness Fix - TODO

## Root Causes Found
1. **Room DB File Collision**: `AppDatabase` and `FitQRDatabase` both use `"fitqr_database"` filename
2. **Main Thread Network I/O**: `AdminFragment` uses raw `CoroutineScope(Dispatchers.Main)` for API calls
3. **Camera Executor Killed Permanently**: `ScanFragment` calls `cameraExecutor.shutdown()` after every scan
4. **ViewModels Recreated on View Rebuild**: Fragments manually construct ViewModels in `onViewCreated()`
5. **Missing Navigation Destination**: `adminFragment` not defined in `mobile_navigation.xml`

## Steps
- [x] 1. Rename `AppDatabase` SQLite file to `"fitqr_scan_database"`
- [x] 2. Refactor `AdminFragment` to observe `AdminViewModel` instead of raw coroutine
- [x] 3. Fix `ScanFragment` camera executor lifecycle and DB dispatcher
- [x] 4. Fix `ScannerFragment` camera executor shutdown logic (was already correct)
- [x] 5. Create shared `FittingViewModelFactory`
- [x] 6. Refactor `DashboardFragment` to use `by viewModels()` with factory
- [x] 7. Refactor `FittingsFragment` to use `by viewModels()` with factory
- [x] 8. Refactor `DetailFragment` to use `by viewModels()` with factory
- [x] 9. Add `adminFragment` to `mobile_navigation.xml`
- [x] 10. Clean build and verify

