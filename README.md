# FitQR - Track Fittings QR Code Management System

A comprehensive Android application for identification and tracking of track fittings using laser-based QR codes, integrated with UDM and TMS portals.

## Project Overview

FitQR is an innovative solution for managing Indian Railways track fittings (elastic rail clips, rail pads, liners, and sleepers) through QR code scanning and AI-based analysis.

## Key Features

### 1. QR Code Scanner
- Real-time QR code scanning using ML Kit
- Camera-based scanning with preview
- Support for multiple QR code formats

### 2. Fittings Management
- View all track fittings in database
- Filter by type and status
- Real-time data synchronization
- Detailed fitting information

### 3. Inspection Tracking
- Record inspection history
- Track defects and issues
- Multiple inspection types (manufacturing, pre-dispatch, in-service, warranty)
- Pass/Fail/Conditional Pass status

### 4. Portal Integration
- Sync to UDM (User Depot Module) - ireps.gov.in
- Sync to TMS (Track Management System) - irecept.gov.in
- Real-time data synchronization

### 5. Reports & Analytics
- Vendor performance reports
- Quality summary reports
- Warranty status tracking
- Inventory management

## Architecture

### Package Structure
```
com.example.fitqr/
├── data/
│   ├── model/          # Data models (Fitting, Inspection, Vendor, QRData)
│   ├── database/       # Room database & DAOs
│   ├── api/            # Retrofit API services
│   └── repository/     # Repository pattern
├── ui/
│   ├── scanner/        # QR Code scanner screen
│   ├── fittings/       # Fittings list screen
│   ├── detail/         # Detailed view screen
│   └── reports/        # Reports screen
└── util/              # Utility classes
```

### Technology Stack

**Android:**
- Kotlin
- AndroidX
- Material Design

**UI/Navigation:**
- Fragment Navigation
- View Binding
- RecyclerView
- LiveData & ViewModel (MVVM)

**Camera & Scanning:**
- CameraX for camera control
- ML Kit for QR code detection

**Database:**
- Room Database
- Kotlin Coroutines for async operations

**Networking:**
- Retrofit 2 for API calls
- Gson for JSON serialization

**Build:**
- Gradle with Kotlin DSL
- Version Catalog (libs.versions.toml)

## Data Models

### Fitting
- QR code identifier
- Fitting type (Elastic Rail Clip, Rail Pad, Liner, Sleeper)
- Vendor information
- Batch and lot numbers
- Supply and warranty details
- Location tracking
- Status management (Active, Inactive, Damaged, Replaced)

### Inspection
- Fitting reference
- Inspection type
- Inspector details
- Pass/Fail status
- Defect tracking
- Photo attachment support

### Vendor
- Registration details
- Contact information
- Certifications
- Performance rating
- Acceptance rate

## Getting Started

### Prerequisites
- Android Studio 4.2+
- Kotlin 1.9.23+
- Java 11

### Installation

1. Clone the repository
2. Open in Android Studio
3. Sync Gradle files
4. Configure API endpoints in `ApiClient.kt`
5. Build and run

## API Endpoints

The application connects to:
- UDM: `https://api.ireps.gov.in/`
- TMS: `https://api.irecept.gov.in/`

### Fitting Endpoints
- `GET /api/fittings` - List all fittings
- `GET /api/fittings/{id}` - Get fitting details
- `GET /api/fittings/qr/{qrCode}` - Get by QR code
- `POST /api/fittings` - Create fitting
- `PUT /api/fittings/{id}` - Update fitting

### Inspection Endpoints
- `GET /api/inspections/fitting/{fittingId}` - Get inspections
- `POST /api/inspections` - Create inspection
- `PUT /api/inspections/{id}` - Update inspection

### Sync Endpoints
- `POST /api/udm/sync` - Sync to UDM
- `POST /api/tms/sync` - Sync to TMS

## Database Schema

### Fittings Table
```sql
CREATE TABLE fittings (
    id INTEGER PRIMARY KEY,
    qrCode TEXT,
    fittingType TEXT,
    vendorName TEXT,
    vendorLotNumber TEXT,
    batchNumber TEXT,
    dateOfSupply INTEGER,
    warrantyPeriodMonths INTEGER,
    quantity INTEGER,
    unitPrice REAL,
    location TEXT,
    installationDate INTEGER,
    status TEXT DEFAULT 'ACTIVE',
    createdAt INTEGER,
    updatedAt INTEGER,
    syncStatus TEXT DEFAULT 'PENDING'
)
```

### Inspections Table
```sql
CREATE TABLE inspections (
    id INTEGER PRIMARY KEY,
    fittingId INTEGER,
    inspectionDate INTEGER,
    inspectionType TEXT,
    inspector TEXT,
    status TEXT,
    remarks TEXT,
    defects TEXT,
    photos TEXT,
    createdAt INTEGER,
    FOREIGN KEY (fittingId) REFERENCES fittings(id)
)
```

## Screens

### 1. Scanner Screen
- Real-time QR code camera
- Parsed QR data display
- Fitting lookup
- Quick status view

### 2. Fittings List
- All fittings with filtering
- Status-based filtering
- Type-based filtering
- Tap to view details

### 3. Fitting Details
- Complete fitting information
- Inspection history
- Status modification buttons
- Sync to portals
- Warranty information

### 4. Reports
- Total fittings count
- Active/Damaged count
- Vendor performance metrics
- Quality summary
- Warranty tracking

## Permissions Required

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

## Development Notes

- The app uses MVVM architecture with LiveData for reactive programming
- Room database provides local caching and offline support
- Retrofit handles all API communication with error handling
- Navigation component manages fragment transitions
- ML Kit's barcode scanning provides robust QR code detection

## Future Enhancements

- [ ] Photo capture for inspections
- [ ] AI-based defect analysis
- [ ] Batch operations
- [ ] Advanced analytics dashboard
- [ ] Offline-first synchronization
- [ ] User authentication and roles
- [ ] Geolocation tracking
- [ ] Export reports to PDF

## License

Developed for Smart India Hackathon 2025

## Support

For issues and queries, contact the development team.
