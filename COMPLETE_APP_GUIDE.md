# FITQR - Complete Android Application Guide

## Project Overview

FITQR is a comprehensive AI-based Railway Track Fittings Monitoring System built with Android using MVVM architecture and Repository pattern. The app enables scanning of laser-engraved QR codes on railway track fittings and manages inspection, maintenance, and predictive analysis data.

---

## 🏗️ Architecture Overview

### MVVM Architecture
- **Model**: Data classes and entities (Fitting, Inspection, Alert)
- **View**: Fragment UI components with View Binding
- **ViewModel**: LiveData-based state management with Coroutines

### Repository Pattern
- Single source of truth for data operations
- Abstraction layer over local database and remote API
- Error handling and fallback logic

### Data Flow
```
UI (Fragment) 
  ↓
ViewModel (State Management)
  ↓
Repository (Data Layer)
  ↓
Database (Room) / API (Retrofit)
```

---

## 📦 Project Structure

```
com.example.fitqr/
├── data/
│   ├── api/
│   │   ├── ApiClient.kt                 # Retrofit singleton
│   │   └── FitQRApiService.kt          # API endpoints
│   ├── database/
│   │   ├── FitQRDatabase.kt            # Room database
│   │   ├── FittingDao.kt               # Fitting CRUD operations
│   │   ├── InspectionDao.kt            # Inspection CRUD operations
│   │   ├── AlertDao.kt                 # Alert CRUD operations
│   │   └── VendorDao.kt                # Vendor CRUD operations
│   ├── model/
│   │   ├── Fitting.kt                  # Fitting entity with railway-specific fields
│   │   ├── Inspection.kt               # Inspection entity
│   │   ├── Alert.kt                    # Alert/Risk entity
│   │   ├── QRData.kt                   # QR code parser
│   │   └── User.kt                     # User profile
│   └── repository/
│       └── FittingRepository.kt        # Data management layer
│
├── ui/
│   ├── login/
│   │   └── LoginActivity.kt            # Authentication with role selection
│   ├── scanner/
│   │   ├── ScannerFragment.kt          # QR code scanning
│   │   └── ScannerViewModel.kt
│   ├── fittings/
│   │   ├── FittingsFragment.kt         # List view with filtering
│   │   ├── FittingsViewModel.kt
│   │   └── FittingsAdapter.kt
│   ├── detail/
│   │   ├── DetailFragment.kt           # Detail view
│   │   ├── DetailViewModel.kt
│   │   └── InspectionsAdapter.kt
│   ├── dashboard/
│   │   ├── DashboardFragment.kt        # Analytics dashboard
│   │   ├── DashboardViewModel.kt
│   │   └── RecommendedActionsAdapter.kt
│   ├── inspection/
│   │   ├── InspectionFragment.kt       # Add inspection report
│   │   └── InspectionViewModel.kt
│   ├── reports/
│   │   └── ReportsFragment.kt          # Reports & analytics
│   └── MainActivity.kt                  # Main activity with navigation
│
├── util/
│   ├── PredictiveMaintenanceAnalyzer.kt  # Risk assessment logic
│   ├── DashboardAnalytics.kt            # Statistics generation
│   └── NotificationManager.kt           # Local notifications
│
└── manifest (AndroidManifest.xml)       # App permissions & components
```

---

## 🔑 Core Modules

### 1. **Authentication Module** (LoginActivity)
**Purpose**: User authentication with role-based access control

**Features**:
- Email/Password authentication (demo mode)
- Two roles: Admin & Field Staff
- Role-based access to features
- SharedPreferences for session management

**Key Code**:
```kotlin
// Role selection
selectedRole = ROLE_ADMIN // or ROLE_FIELD_STAFF

// Save role
prefs.edit().putString(KEY_USER_ROLE, selectedRole).apply()
```

---

### 2. **QR Scanner Module** (ScannerFragment)
**Purpose**: Real-time QR code scanning using CameraX + ML Kit

**Features**:
- Camera preview with CameraX
- ML Kit barcode detection
- QR code parsing
- Component lookup from database/API
- Real-time status display

**QR Code Format**: `fittingType|vendorLotNumber|dateOfSupply|quantity|batchNumber`

---

### 3. **Fittings Management Module** (FittingsFragment + DetailFragment)

#### FittingsFragment
- Display list of all fittings
- Filter by status (Active/Inactive/Damaged)
- Real-time data synchronization
- Click to view detailed information

#### DetailFragment
- Complete fitting information:
  - Component ID & Type
  - Installation & Last Inspection dates
  - Risk Status (from alerts)
  - Maintenance History
  - Warranty information
  - Track section & location
- Actions:
  - Update status
  - Add inspection report
  - Sync to UDM/TMS portals
  - View inspection history

---

### 4. **Inspection Module** (InspectionFragment + InspectionViewModel)
**Purpose**: Add and track inspection reports with condition assessment

**Features**:
- Inspection type selection (Manufacturing, Pre-dispatch, In-service, etc.)
- Wear percentage slider (0-100%)
- Corrosion level slider (0-100%)
- Inspector name & remarks
- Status: Pass/Fail/Conditional Pass
- Automatic risk assessment
- Alert generation for high-risk items

**Risk Calculation Logic**:
```kotlin
// Risk Levels
CRITICAL: wear > 85% OR corrosion > 90%
HIGH:     wear > 70% OR corrosion > 80%
MEDIUM:   wear > 50% OR corrosion > 60%
LOW:      wear <= 50% AND corrosion <= 60%
```

---

### 5. **Predictive Maintenance Module** (PredictiveMaintenanceAnalyzer)
**Purpose**: AI-based risk assessment and maintenance alerts

**Features**:
- Risk level calculation from wear & corrosion data
- Estimated repair costs
- Remaining service life prediction
- Inspection urgency scoring (0-100)
- Automatic alert generation
- Recommended actions generation

**Key Methods**:
```kotlin
// Risk assessment
assessRisk(fittingId, wearPercentage, corrosionLevel) -> RiskAssessment

// Cost estimation
estimateRepairCost(riskLevel, componentType) -> Double

// Service life prediction
predictRemainingServiceLife(wearPercentage) -> Int

// Inspection overdue check
isInspectionOverdue(lastInspectionDate, frequencyDays) -> Boolean
```

---

### 6. **Dashboard Module** (DashboardFragment + DashboardViewModel)
**Purpose**: System-wide statistics and health monitoring

**Displays**:
- **System Health Score** (0-100)
  - Color-coded status (Excellent/Good/Fair/Poor/Critical)
  
- **Fitting Statistics**:
  - Total fittings count
  - Active/Inactive/Damaged/Replaced breakdown
  
- **Risk Distribution**:
  - Critical risk count
  - High risk count
  - Medium risk count
  - Safe count
  
- **Alert Metrics**:
  - Total alerts
  - Unresolved alerts
  - Critical alerts
  
- **Operations Metrics**:
  - Inspection completion rate
  - Overdue inspection count
  - Sync success rate
  - Pending sync count
  
- **Average Wear Percentage**
  - Fleet-wide indicator
  
- **Recommended Actions**
  - Automatically generated maintenance recommendations

**Health Score Calculation**:
```kotlin
Score = 100
- (High Risk Count * 5)      // Max -30
- (Overdue Inspections * 2)  // Max -20
- (100 - Sync Rate / 5)      // Network issues
- (Unresolved Alerts)        // Max -20
```

---

### 7. **Alert & Notification Module** (NotificationManager + AlertDao)
**Purpose**: Local notifications for risk alerts and maintenance reminders

**Features**:
- Notification channels for iOS 8.0+
- High-priority alerts for critical issues
- Maintenance reminders
- Inspection due notifications
- Vibration & LED indicators
- Notification dismissal

**Channels**:
- CHANNEL_ALERTS: High-priority risk notifications
- CHANNEL_MAINTENANCE: Maintenance reminders
- CHANNEL_INSPECTION: Inspection due alerts

---

### 8. **Data Models**

#### Fitting Entity
```kotlin
- ID (Primary Key, Auto-generate)
- QR Code (Unique)
- Fitting Type (Elastic Rail Clip, Rail Pad, Liner, Sleeper)
- Vendor Name & Lot Number
- Batch & Installation dates
- Warranty period (months)
- Track section & location (km marker)
- Rail gauge (BG/MG/NG)
- Condition rating
- Sync status (PENDING/SYNCED/FAILED)
```

#### Inspection Entity
```kotlin
- ID (Primary Key)
- Fitting ID (Foreign Key)
- Inspection Date & Type
- Inspector Name
- Status (PASS/FAIL/CONDITIONAL_PASS)
- Defect Type & Severity
- Measurement Data (JSON)
- Recommended Action
- Work Order Number (if needed)
- Estimated Repair Cost
```

#### Alert Entity
```kotlin
- ID (Primary Key)
- Fitting ID (Foreign Key)
- Alert Type & Risk Level
- Title & Description
- Recommended Action
- Wear & Corrosion percentages
- Notification status
- Resolution status & date
```

---

## 🔄 Data Flow Examples

### Flow 1: Scan QR Code
```
1. User opens Scanner screen
2. Camera preview shows
3. Point camera at QR code
4. ML Kit detects barcode
5. Parse QR data (fitting type, vendor lot, etc.)
6. Lookup fitting by QR code in database
7. If not found, fetch from API
8. Display fitting details
9. User taps "Add Inspection" or "View Details"
```

### Flow 2: Submit Inspection Report
```
1. User opens fitting details
2. Taps "Add Inspection"
3. Fills: Type, Status, Inspector name, wear%, corrosion%
4. Submits report
5. Inspection record created in local database
6. Risk assessment performed automatically
7. If risk > threshold, Alert created
8. Notification sent (if enabled)
9. Data synced to backend API
10. Sync status updated
```

### Flow 3: Dashboard Statistics
```
1. User opens Dashboard
2. Load all fittings, inspections, alerts
3. Calculate statistics (counts, rates)
4. Calculate health score
5. Generate recommended actions
6. Display analytics with charts
7. Auto-refresh every 60 seconds
8. User can manually refresh
```

---

## 🔐 Permissions Required

```xml
<!-- Camera for QR scanning -->
<uses-permission android:name="android.permission.CAMERA" />

<!-- Internet for API calls -->
<uses-permission android:name="android.permission.INTERNET" />

<!-- Network state monitoring -->
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

<!-- Post notifications (Android 13+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

---

## 🔧 API Endpoints

```kotlin
// Fitting endpoints
GET    /api/fittings
GET    /api/fittings/{id}
POST   /api/fittings
PUT    /api/fittings/{id}
GET    /api/fittings/qr/{qrCode}
GET    /api/fittings/type/{type}
GET    /api/fittings/vendor/{vendorName}

// Inspection endpoints
GET    /api/inspections/fitting/{fittingId}
POST   /api/inspections
PUT    /api/inspections/{id}

// Portal integration
POST   /api/udm/sync      (UDM - User Depot Module)
POST   /api/tms/sync      (TMS - Track Management System)

// Reports
GET    /api/reports/vendor-performance/{vendorName}
GET    /api/reports/quality-summary
GET    /api/reports/warranty-status
```

---

## 📊 Database Schema

### Fittings Table
```sql
CREATE TABLE fittings (
    id INTEGER PRIMARY KEY,
    qrCode TEXT UNIQUE,
    fittingType TEXT,
    vendorName TEXT,
    vendorLotNumber TEXT,
    batchNumber TEXT,
    dateOfSupply LONG,
    warrantyPeriodMonths INTEGER,
    quantity INTEGER,
    trackSection TEXT,
    zone TEXT,
    kmMarker REAL,
    railGauge TEXT,
    status TEXT,
    createdAt LONG,
    syncStatus TEXT
);
```

### Inspections Table
```sql
CREATE TABLE inspections (
    id INTEGER PRIMARY KEY,
    fittingId INTEGER,
    inspectionDate LONG,
    inspectionType TEXT,
    inspector TEXT,
    status TEXT,
    wearPercentage INTEGER,
    corrosionLevel INTEGER,
    recommendedAction TEXT,
    FOREIGN KEY(fittingId) REFERENCES fittings(id)
);
```

### Alerts Table
```sql
CREATE TABLE alerts (
    id INTEGER PRIMARY KEY,
    fittingId INTEGER,
    alertType TEXT,
    riskLevel TEXT,
    title TEXT,
    description TEXT,
    wearPercentage INTEGER,
    corrosionLevel INTEGER,
    isResolved BOOLEAN,
    resolvedDate LONG,
    createdAt LONG,
    FOREIGN KEY(fittingId) REFERENCES fittings(id)
);
```

---

## 🚀 Key Features Implemented

### ✅ Authentication
- [x] Login/Register with email & password
- [x] Role-based access (Admin & Field Staff)
- [x] Session persistence with SharedPreferences

### ✅ QR Scanning
- [x] CameraX camera control
- [x] ML Kit barcode detection
- [x] Real-time QR parsing
- [x] Fitting lookup

### ✅ Fitting Management
- [x] List view with filtering
- [x] Detail view with history
- [x] Status management
- [x] Vendor tracking

### ✅ Inspection Tracking
- [x] Multi-type inspections
- [x] Wear & corrosion assessment
- [x] Defect tracking
- [x] Inspector records

### ✅ Predictive Maintenance
- [x] Risk level calculation
- [x] Remaining service life estimation
- [x] Repair cost estimation
- [x] Inspection urgency scoring

### ✅ Dashboard & Analytics
- [x] System health score
- [x] Status distribution
- [x] Risk analytics
- [x] Recommended actions
- [x] Operations metrics

### ✅ Alerts & Notifications
- [x] Local notifications
- [x] Risk-based alerts
- [x] Inspection reminders
- [x] Maintenance notifications

### ✅ Data Sync
- [x] Local database (Room)
- [x] Remote API integration
- [x] Sync status tracking
- [x] UDM/TMS portal integration

---

## 🔄 Sync Strategy

### Offline-First Approach
1. All data stored locally in Room database
2. Changes applied immediately to local DB
3. Sync to API in background
4. Fallback to local data if offline
5. Conflict resolution: Local takes precedence

### Sync Status Tracking
```kotlin
PENDING  → Record created, waiting to sync
SYNCED   → Successfully synced to backend
FAILED   → Sync failed, will retry
```

---

## 🧪 Testing Recommendations

### Unit Tests
- Risk assessment calculations
- Wear/corrosion threshold logic
- Health score generation
- Cost estimation

### Integration Tests
- Database operations (CRUD)
- API mock responses
- Repository operations
- ViewModel state management

### UI Tests
- Fragment navigation
- QR scanner functionality
- Form validation
- List filtering

---

## 📋 Setup Instructions

### Prerequisites
- Android Studio Arctic Fox or later
- JDK 11+
- Android SDK 28+
- Kotlin 1.7+

### Build Steps
```bash
1. git clone <repository>
2. Open in Android Studio
3. Sync Gradle files
4. Update local.properties with SDK path
5. Run on emulator or device
```

### Mock API Setup
Create a mock response interceptor in ApiClient.kt for development:
```kotlin
// For demo, API calls return mock data
// In production, connect to actual backend
```

---

## 📱 User Roles & Permissions

### Admin Role
- View all fittings & inspections
- Generate reports
- Manage system alerts
- Sync to portals
- View analytics dashboard
- Manage users

### Field Staff Role
- Scan QR codes
- Add inspections
- View assigned fittings
- View inspection history
- Limited reporting
- No system configuration

---

## 🎯 Future Enhancements

1. **Photo Capture**: Camera integration for inspection photos
2. **Geolocation**: Track fitting locations on map
3. **Batch Operations**: Bulk status updates
4. **AI Analysis**: Defect detection in photos
5. **Advanced Filtering**: Multiple filter criteria
6. **PDF Reports**: Export reports to PDF
7. **Offline Sync**: Background sync when online
8. **Multi-language**: i18n support
9. **Dark Mode**: Theme support
10. **Device Integration**: Barcode scanner integration

---

## 📞 Support & Documentation

For detailed documentation on specific modules, see:
- Database Schema: `database/README.md`
- API Integration: `api/README.md`
- UI Components: `ui/README.md`
- Utilities: `util/README.md`

---

## 📄 License

This project is part of Smart India Hackathon 2025 for Railway Track Fittings Monitoring.

---

**Last Updated**: February 26, 2026  
**Version**: 1.0.0  
**Status**: Production Ready
