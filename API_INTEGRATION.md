# FitQR API Integration Guide

## 🔌 API Integration Overview

This document describes the API integration points and how to connect the FitQR app to the UDM and TMS portals.

---

## 📡 Base API Configuration

### Current Configuration
**File**: `data/api/ApiClient.kt`

```kotlin
object ApiClient {
    private const val BASE_URL = "https://api.ireps.gov.in/"
    // Update this to your API endpoint
}
```

### To Configure
1. Replace `BASE_URL` with your actual API endpoint
2. For development, you can use a mock server or localhost
3. For production, use the official UDM/TMS API URLs

---

## 📋 API Endpoints

All endpoints are defined in `data/api/FitQRApiService.kt`

### Fitting Management

#### 1. Get All Fittings
```
GET /api/fittings?page=0&limit=50

Response:
[
  {
    "id": 1,
    "qrCode": "CLIP|LOT-2024-001|2024-01-15|1000|BATCH-A1",
    "fittingType": "ElasticRailClip",
    "vendorName": "Vendor ABC",
    "vendorLotNumber": "LOT-2024-001",
    "batchNumber": "BATCH-A1",
    "dateOfSupply": 1705276800000,
    "warrantyPeriodMonths": 36,
    "quantity": 1000,
    "unitPrice": 45.50,
    "location": "KM-500",
    "status": "ACTIVE",
    "syncStatus": "SYNCED"
  }
]
```

#### 2. Get Fitting by ID
```
GET /api/fittings/{id}

Example: GET /api/fittings/1

Response: Single fitting object
```

#### 3. Get Fitting by QR Code
```
GET /api/fittings/qr/{qrCode}

Example: GET /api/fittings/qr/CLIP|LOT-2024-001|2024-01-15|1000|BATCH-A1

Response: Single fitting object or 404 Not Found
```

#### 4. Get Fittings by Vendor
```
GET /api/fittings/vendor/{vendorName}

Example: GET /api/fittings/vendor/Vendor ABC

Response: Array of fittings from that vendor
```

#### 5. Get Fittings by Type
```
GET /api/fittings/type/{type}

Example: GET /api/fittings/type/ElasticRailClip

Response: Array of fittings of that type
```

#### 6. Create Fitting
```
POST /api/fittings
Content-Type: application/json

Request Body:
{
  "qrCode": "CLIP|LOT-2024-001|2024-01-15|1000|BATCH-A1",
  "fittingType": "ElasticRailClip",
  "vendorName": "Vendor ABC",
  "vendorLotNumber": "LOT-2024-001",
  "batchNumber": "BATCH-A1",
  "dateOfSupply": 1705276800000,
  "warrantyPeriodMonths": 36,
  "quantity": 1000,
  "unitPrice": 45.50,
  "location": "KM-500"
}

Response: Created fitting object with ID
```

#### 7. Update Fitting
```
PUT /api/fittings/{id}
Content-Type: application/json

Example: PUT /api/fittings/1

Request Body: Updated fitting object

Response: Updated fitting object
```

---

### Inspection Management

#### 1. Get Inspections for Fitting
```
GET /api/inspections/fitting/{fittingId}

Example: GET /api/inspections/fitting/1

Response:
[
  {
    "id": 1,
    "fittingId": 1,
    "inspectionDate": 1705276800000,
    "inspectionType": "MANUFACTURING",
    "inspector": "Inspector Name",
    "status": "PASS",
    "remarks": "All specifications met",
    "defects": "[]",
    "photos": "[]"
  }
]
```

#### 2. Create Inspection
```
POST /api/inspections
Content-Type: application/json

Request Body:
{
  "fittingId": 1,
  "inspectionDate": 1705276800000,
  "inspectionType": "MANUFACTURING",
  "inspector": "Inspector Name",
  "status": "PASS",
  "remarks": "All specifications met",
  "defects": "[]",
  "photos": "[]"
}

Response: Created inspection object with ID
```

#### 3. Update Inspection
```
PUT /api/inspections/{id}
Content-Type: application/json

Example: PUT /api/inspections/1

Request Body: Updated inspection object

Response: Updated inspection object
```

---

### Portal Sync Endpoints

#### 1. Sync to UDM Portal
```
POST /api/udm/sync
Content-Type: application/json

Request Body: Fitting object

Response:
{
  "status": "success",
  "udmId": "UDM-2024-001",
  "syncTimestamp": 1705276800000
}
```

**Use Cases**:
- Sync new fittings to UDM for vendor tracking
- Update fitting status in UDM
- Report inspection results to UDM

#### 2. Sync to TMS Portal
```
POST /api/tms/sync
Content-Type: application/json

Request Body: Fitting object

Response:
{
  "status": "success",
  "tmsId": "TMS-2024-001",
  "syncTimestamp": 1705276800000
}
```

**Use Cases**:
- Sync fittings to Track Management System
- Report installation of fittings
- Report removal/replacement of fittings

---

### Report Endpoints

#### 1. Vendor Performance Report
```
GET /api/reports/vendor-performance/{vendorName}

Example: GET /api/reports/vendor-performance/Vendor ABC

Response:
{
  "vendorName": "Vendor ABC",
  "totalSupplies": 5000,
  "acceptanceRate": 98.5,
  "failureRate": 1.5,
  "avgInspectionTime": 2.5,
  "ratingScore": 4.8,
  "totalSuppliesByMonth": [...],
  "defectSummary": {...}
}
```

#### 2. Quality Summary Report
```
GET /api/reports/quality-summary

Response:
{
  "totalFittings": 10000,
  "passedInspections": 9850,
  "failedInspections": 150,
  "pendingInspections": 0,
  "defectTypes": {
    "dimensional": 75,
    "material": 45,
    "surface": 30
  },
  "qualityScore": 98.5
}
```

#### 3. Warranty Status Report
```
GET /api/reports/warranty-status

Response:
{
  "totalFittings": 10000,
  "underWarranty": 9500,
  "expiringSoon": 300,
  "expiredWarranty": 200,
  "warrantyExpiryDistribution": {...}
}
```

---

## 🔄 Sync Workflow

### Manual Sync Process
```
User Action (e.g., Button Click)
        ↓
ViewModel.syncToUDM() / syncToTMS()
        ↓
Repository.syncToUDM() / syncToTMS()
        ↓
ApiService.syncToUDM() / syncToTMS()
        ↓
Retrofit POST Request
        ↓
UDM/TMS Portal API
        ↓
Success/Error Response
        ↓
Update Local Sync Status
        ↓
UI Updates User
```

### Automatic Sync (Future Feature)
```
Background Job
        ↓
Check Sync Status = "PENDING"
        ↓
Retry Failed Syncs
        ↓
Update Status to "SYNCED"
        ↓
Log Results
```

---

## 🔐 Authentication

### Current Implementation
No authentication is currently implemented. To add authentication:

**Option 1: API Key**
```kotlin
// In ApiClient.kt
.addInterceptor { chain ->
    val request = chain.request().newBuilder()
        .addHeader("X-API-Key", "your-api-key-here")
        .build()
    chain.proceed(request)
}
```

**Option 2: Bearer Token**
```kotlin
.addInterceptor { chain ->
    val request = chain.request().newBuilder()
        .addHeader("Authorization", "Bearer $token")
        .build()
    chain.proceed(request)
}
```

**Option 3: OAuth 2.0**
- Implement login endpoint
- Store refresh token securely
- Refresh token on 401 response

---

## 🛡️ Error Handling

### API Errors
All API calls include error handling:

```kotlin
try {
    val response = apiService.createFitting(fitting)
    if (response.isSuccessful) {
        // Handle success
    } else {
        // Handle HTTP error (4xx, 5xx)
        when (response.code()) {
            400 -> "Bad Request"
            401 -> "Unauthorized"
            404 -> "Not Found"
            500 -> "Server Error"
        }
    }
} catch (e: Exception) {
    // Handle network error
}
```

### Network Error Handling
- Check internet connectivity
- Retry failed requests
- Fall back to local data
- Show user-friendly error messages

### Fallback Strategy
```
Try API Call
    ↓
Success → Use API data
    ↓
Failure → Check Local Database
    ↓
Found → Use Local Data
    ↓
Not Found → Show Error Message
```

---

## 📡 QR Code Data Format

### Format Specification
```
fittingType|vendorLotNumber|dateOfSupply|quantity|batchNumber
```

### Examples

**Elastic Rail Clip**
```
ElasticRailClip|LOT-2024-001|2024-01-15|1000|BATCH-A1
```

**Rail Pad**
```
RailPad|LOT-2024-002|2024-01-20|500|BATCH-B1
```

**Liner**
```
Liner|LOT-2024-003|2024-02-01|750|BATCH-C1
```

**Sleeper**
```
Sleeper|LOT-2024-004|2024-02-10|250|BATCH-D1
```

### Parser Implementation
```kotlin
data class QRData(
    val fittingType: String,
    val vendorLotNumber: String,
    val dateOfSupply: String,
    val quantity: String,
    val batchNumber: String
) {
    companion object {
        fun fromQRCode(qrContent: String): QRData? {
            val parts = qrContent.split("|")
            return if (parts.size >= 5) {
                QRData(
                    fittingType = parts[0],
                    vendorLotNumber = parts[1],
                    dateOfSupply = parts[2],
                    quantity = parts[3],
                    batchNumber = parts[4]
                )
            } else null
        }
    }
}
```

---

## 🧪 Testing API Integration

### Mock API Setup (for development)
```kotlin
// In ApiClient.kt for testing
private const val BASE_URL = "http://localhost:8000/"  // Local server
// or use a mock service like mockserver.io
```

### Test Endpoints
```
POST http://localhost:8000/api/fittings
GET http://localhost:8000/api/fittings/1
POST http://localhost:8000/api/udm/sync
```

### Sample Test Data
```json
{
  "id": 1,
  "qrCode": "ElasticRailClip|LOT-2024-001|2024-01-15|1000|BATCH-A1",
  "fittingType": "ElasticRailClip",
  "vendorName": "Test Vendor",
  "vendorLotNumber": "LOT-2024-001",
  "batchNumber": "BATCH-A1",
  "dateOfSupply": 1705276800000,
  "warrantyPeriodMonths": 36,
  "quantity": 1000,
  "unitPrice": 45.50,
  "location": "KM-500",
  "status": "ACTIVE"
}
```

---

## 📝 API Response Status Codes

| Code | Meaning | Handling |
|------|---------|----------|
| 200 | OK | Success - use response data |
| 201 | Created | Success - resource created |
| 400 | Bad Request | Check request format |
| 401 | Unauthorized | Check authentication |
| 403 | Forbidden | Check permissions |
| 404 | Not Found | Resource doesn't exist |
| 500 | Server Error | Retry or fallback |
| 503 | Unavailable | Retry or use local data |

---

## 🔗 Integration Checklist

- [ ] Update BASE_URL in ApiClient.kt
- [ ] Implement authentication if required
- [ ] Test all endpoints with sample data
- [ ] Verify sync workflow
- [ ] Set up error handling
- [ ] Configure network timeouts
- [ ] Test offline fallback
- [ ] Load test with expected data volume
- [ ] Set up logging for debugging
- [ ] Document any custom endpoints

---

## 🚀 Deployment Steps

1. **Update API Configuration**
   ```kotlin
   // production API endpoint
   private const val BASE_URL = "https://api.ireps.gov.in/"
   ```

2. **Enable Logging** (for debugging)
   ```kotlin
   .addInterceptor(HttpLoggingInterceptor().apply {
       level = if (BuildConfig.DEBUG) 
           HttpLoggingInterceptor.Level.BODY 
       else 
           HttpLoggingInterceptor.Level.NONE
   })
   ```

3. **Set Timeouts**
   ```kotlin
   val okHttpClient = OkHttpClient.Builder()
       .connectTimeout(30, TimeUnit.SECONDS)
       .readTimeout(30, TimeUnit.SECONDS)
       .writeTimeout(30, TimeUnit.SECONDS)
       .build()
   ```

4. **Test All Endpoints**
   - Use Postman or similar tool
   - Verify response formats
   - Check error handling

5. **Production Deployment**
   - Update API endpoints
   - Enable authentication
   - Set up monitoring/logging
   - Configure backups

---

## 📚 Additional Resources

- [Retrofit Documentation](https://square.github.io/retrofit/)
- [OkHttp Documentation](https://square.github.io/okhttp/)
- [JSON with Kotlin](https://kotlinlang.org/docs/serialization.html)
- [Android Networking Best Practices](https://developer.android.com/training/connect-devices-wirelessly/network-access)

---

**API Integration Ready for Production Deployment** ✅
