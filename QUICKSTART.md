# FitQR - Quick Start Guide

## 🚀 Getting Started

### Prerequisites
- Android Studio Flamingo or newer
- Android SDK 24+ (minimum API level)
- Java 11 or newer
- Gradle 8.0+

### Installation Steps

1. **Open the Project**
   ```
   File → Open → Select FitQR folder
   ```

2. **Sync Gradle**
   ```
   File → Sync Now
   ```

3. **Configure API Endpoints**
   Edit `app/src/main/java/com/example/fitqr/data/api/ApiClient.kt`:
   ```kotlin
   private const val BASE_URL = "https://your-api-endpoint.com/"
   ```

4. **Build the App**
   ```
   Build → Build Bundle(s) / APK(s) → Build APK(s)
   ```

5. **Run on Device/Emulator**
   ```
   Run → Run 'app' → Select device/emulator
   ```

## 📖 Usage Guide

### Feature 1: QR Code Scanning
**Path**: Home Screen → Scanner Tab
- Opens camera view
- Point at QR code on track fitting
- Automatically detects and parses QR code
- Shows fitting details from database
- Tap "Scan Again" to scan another code

**QR Code Format**:
```
fittingType|vendorLotNumber|dateOfSupply|quantity|batchNumber
```

Example:
```
ElasticRailClip|LOT-2024-001|2024-01-15|1000|BATCH-A1
```

### Feature 2: View Fittings List
**Path**: Home Screen → Fittings Tab
- See all track fittings in database
- **Filter by Status**:
  - Active: Operational fittings
  - Inactive: Out of service
- **Refresh**: Pull latest data
- **Tap Item**: View detailed information

### Feature 3: Fitting Details
**Path**: Fittings List → Tap on Item
- View complete fitting information:
  - QR Code and batch details
  - Vendor information
  - Supply date and warranty
  - Current status
- **Actions**:
  - Mark as Active/Inactive/Damaged
  - Sync to UDM portal
  - Sync to TMS portal
  - View inspection history

### Feature 4: Inspection History
**Part of**: Fitting Details Screen
- View all inspections for a fitting
- Shows inspection type, date, status
- Inspector name and remarks
- Color-coded status (Pass/Fail/Conditional)

### Feature 5: Reports
**Path**: Home Screen → Reports Tab
- Total fittings count
- Status summary (Active vs Damaged)
- Vendor performance reports
- Quality summary reports
- Warranty status tracking

## 🔧 Configuration

### API Endpoints Configuration
File: `app/src/main/java/com/example/fitqr/data/api/ApiClient.kt`

```kotlin
object ApiClient {
    private const val BASE_URL = "https://api.ireps.gov.in/"  // Change this
    
    private val retrofit: Retrofit by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .addConverterFactory(GsonConverterFactory.create())
            .build()
    }
}
```

### Database Configuration
The app creates a local SQLite database automatically:
- Database Name: `fitqr_database`
- Tables: Fittings, Inspections, Vendors
- Location: Device internal storage

### Permissions
The app requests:
- **Camera**: For QR code scanning
- **Internet**: For API calls
- **Network State**: To monitor connection

Grant permissions in device settings under:
Settings → Apps → FitQR → Permissions

## 📱 Screen Navigation

```
┌─────────────┐
│   Scanner   │ (Default Start)
└──────┬──────┘
       │
       ├──→ ┌──────────┐
       │    │ Fittings │──→ ┌────────┐
       │    │  List    │    │ Detail │
       │    └──────────┘    │ View   │
       │                    └────────┘
       │
       └──→ ┌─────────┐
            │ Reports │
            └─────────┘
```

## 🎯 Common Tasks

### Add a New Fitting to Database
1. Scan QR code (if available)
2. App auto-saves to local database
3. Can manually edit in database if needed

### Update Fitting Status
1. Go to Fittings List
2. Tap on fitting
3. Click desired status button (Active/Inactive/Damaged)
4. Status updates immediately

### Sync Fitting to Portal
1. Open fitting details
2. Click "Sync to UDM" or "Sync to TMS"
3. Wait for sync to complete
4. Success message appears

### View Inspection History
1. Open fitting details
2. Scroll to "Inspection History"
3. See all inspections with details

### Generate Reports
1. Go to Reports tab
2. See summary statistics
3. Tap report buttons for detailed analysis

## 🛠️ Development Guide

### Project Structure
```
FitQR/
├── app/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/example/fitqr/
│   │   │   │   ├── data/          (Models, DB, API)
│   │   │   │   ├── ui/            (Fragments, ViewModels)
│   │   │   │   └── util/          (Utilities)
│   │   │   ├── res/               (Layouts, colors, strings)
│   │   │   └── AndroidManifest.xml
│   │   ├── test/                  (Unit tests)
│   │   └── androidTest/           (Instrumentation tests)
│   ├── build.gradle.kts
│   └── proguard-rules.pro
├── gradle/
│   └── libs.versions.toml         (Version catalog)
├── build.gradle.kts               (Root config)
├── settings.gradle.kts
└── README.md                       (Documentation)
```

### Adding a New Feature

1. **Create Data Model**
   ```kotlin
   // app/src/main/java/com/example/fitqr/data/model/NewModel.kt
   @Entity(tableName = "new_models")
   data class NewModel(
       @PrimaryKey(autoGenerate = true) val id: Int = 0,
       // properties
   )
   ```

2. **Create DAO**
   ```kotlin
   // app/src/main/java/com/example/fitqr/data/database/NewModelDao.kt
   @Dao
   interface NewModelDao {
       @Insert
       suspend fun insert(model: NewModel)
       // other methods
   }
   ```

3. **Update Database**
   ```kotlin
   // Update FitQRDatabase.kt
   @Database(
       entities = [Fitting::class, Inspection::class, Vendor::class, NewModel::class],
       version = 1
   )
   ```

4. **Create ViewModel**
   ```kotlin
   // app/src/main/java/com/example/fitqr/ui/newfeature/NewViewModel.kt
   class NewViewModel(private val repository: FittingRepository) : ViewModel() {
       // ViewModel logic
   }
   ```

5. **Create Fragment & Layout**
   ```kotlin
   // Fragment with ViewBinding
   class NewFragment : Fragment() {
       // Fragment implementation
   }
   ```

6. **Update Navigation**
   ```xml
   <!-- mobile_navigation.xml -->
   <fragment android:id="@+id/nav_new" ... />
   ```

## 🐛 Troubleshooting

### Build Errors
```
Error: Unresolved reference 'libs'
```
**Solution**: Sync Gradle files
```
File → Sync Now
```

### Camera Permission Denied
```
Make sure to grant camera permission when app first starts
Settings → Apps → FitQR → Permissions → Camera → Allow
```

### QR Code Not Scanning
- Ensure good lighting
- Hold camera steady
- QR code should be clear and not damaged
- Try moving closer/farther from code

### API Connection Errors
- Check internet connection
- Verify API endpoint in ApiClient.kt
- Check if API server is running
- Look at logcat for detailed errors

### Database Errors
- Clear app cache: Settings → Apps → FitQR → Storage → Clear Cache
- Reinstall app to reset database

## 📚 Additional Resources

### Documentation Files
- [IMPLEMENTATION.md](./IMPLEMENTATION.md) - Detailed implementation overview
- [README.md](./README.md) - Project overview and architecture

### Learning Resources
- [Android Developers Guide](https://developer.android.com/)
- [Room Database](https://developer.android.com/training/data-storage/room)
- [Retrofit](https://square.github.io/retrofit/)
- [ML Kit Barcode Scanning](https://developers.google.com/ml-kit/vision/barcode-scanning)
- [CameraX](https://developer.android.com/training/camerax)

## 📝 Code Examples

### Scanning QR Code
```kotlin
viewModel.onQRCodeScanned(qrContent)
```

### Accessing Fitting Details
```kotlin
val fitting = viewModel.fittingData.value
textStatus.text = fitting?.status
```

### Updating Status
```kotlin
viewModel.updateFittingStatus("ACTIVE")
```

### Syncing to Portal
```kotlin
viewModel.syncToUDM()  // or syncToTMS()
```

## 🎓 Testing the App

### Manual Testing Checklist
- [ ] Camera opens and shows preview
- [ ] QR code scanning works
- [ ] Fitting details display correctly
- [ ] Can update fitting status
- [ ] Can filter fittings list
- [ ] Reports show correct counts
- [ ] Can sync to portals (with mock API)
- [ ] Inspection history displays
- [ ] No crashes on rapid actions

### Test Data
Generate test QR codes with content:
```
ElasticRailClip|LOT-2024-001|2024-01-15|1000|BATCH-A1
RailPad|LOT-2024-002|2024-01-20|500|BATCH-B1
Liner|LOT-2024-003|2024-02-01|750|BATCH-C1
```

## 🤝 Contributing

When making changes:
1. Follow existing code style
2. Add comments for complex logic
3. Update relevant documentation
4. Test thoroughly before committing

## 📞 Support

For issues and questions:
- Check the documentation files
- Review the code comments
- Check Android Studio's logcat for errors
- Verify all dependencies are synced

---

**Ready to scan and track!** 🚂✨
