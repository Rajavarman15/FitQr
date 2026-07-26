# FITQR Application - Backend & Database Explanation

## 1. BACKEND TECHNOLOGY

**Framework:** FastAPI (Python)

**Location:** `backend/main.py` (lines 1-30)

```python
"""FITQR Backend - FastAPI application
Railway track fitting monitoring system with ML-based risk prediction.
"""

from fastapi import FastAPI, Depends, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from datetime import datetime
from typing import List

import models
import schemas
import database
import crud
from ml_model import get_predictor, predict_fitting_failure
from risk_calculator import assess_risk, RiskCalculator
```

**Key Components:**
- **Framework:** FastAPI (Python web framework)
- **Database:** SQLite (via SQLAlchemy ORM)
- **API Style:** RESTful API with JSON responses

---

## 2. DATABASE TABLES & STRUCTURE

Your backend uses **SQLAlchemy ORM** with **4 main tables**.

---

### TABLE 1: `fittings`

**Definition in `backend/models.py` (lines 14-48):**

```
python
class Fitting(Base):
    __tablename__ = "fittings"

    id = Column(Integer, primary_key=True, index=True)
    qr_code = Column(String(100), unique=True, index=True, nullable=False)
    fitting_type = Column(String(50), nullable=False)  # ERC, Pad, Liner, Sleeper
    status = Column(String(20), default="ACTIVE")  # ACTIVE, INACTIVE, DAMAGED, REPLACED
    track_section = Column(String(100))  # e.g., "Delhi-Agra"
    zone = Column(String(50))  # e.g., "Northern Zone"
    km_marker = Column(Float)  # Kilometer marker on track
    rail_gauge = Column(String(10))  # BG, MG, NG
    rail_specification = Column(String(100))
    installation_date = Column(DateTime, default=datetime.utcnow)
    last_inspected_date = Column(DateTime)
    inspection_frequency_days = Column(Integer, default=180)
    warranty_period_months = Column(Integer, default=36)
    material_specification = Column(String(100))
    condition_rating = Column(Integer, default=100)  # 0-100
    current_wear_percentage = Column(Float, default=0)
    current_corrosion_level = Column(Float, default=0)
    age_months = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    is_active = Column(Boolean, default=True, index=True)
```

**Columns (20 total):**

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key (Auto-increment) |
| 2 | qr_code | String | Unique QR identifier |
| 3 | fitting_type | String | ERC, Pad, Liner, Sleeper |
| 4 | status | String | ACTIVE/INACTIVE/DAMAGED |
| 5 | track_section | String | Railway section name |
| 6 | zone | String | Railway zone |
| 7 | km_marker | Float | Kilometer marker |
| 8 | rail_gauge | String | BG/MG/NG |
| 9 | rail_specification | String | Rail type |
| 10 | installation_date | DateTime | When installed |
| 11 | last_inspected_date | DateTime | Last inspection |
| 12 | inspection_frequency_days | Integer | Days between inspections |
| 13 | warranty_period_months | Integer | Warranty in months |
| 14 | material_specification | String | Material type |
| 15 | condition_rating | Integer | 0-100 condition |
| 16 | current_wear_percentage | Float | Wear level 0-100 |
| 17 | current_corrosion_level | Float | Corrosion level 0-100 |
| 18 | age_months | Integer | Age in months |
| 19 | created_at | DateTime | Record creation time |
| 20 | is_active | Boolean | Active status |

---

### TABLE 2: `inspections`

**Definition in `backend/models.py` (lines 51-82):**

```
python
class Inspection(Base):
    __tablename__ = "inspections"

    id = Column(Integer, primary_key=True, index=True)
    fitting_id = Column(Integer, ForeignKey("fittings.id"), index=True, nullable=False)
    inspection_date = Column(DateTime, default=datetime.utcnow, index=True)
    inspection_type = Column(String(50))  # Manufacturing, Pre-dispatch, In-service
    inspector_name = Column(String(100))
    inspector_id = Column(String(50))
    status = Column(String(20))  # PASS, FAIL, CONDITIONAL_PASS
    wear_percentage = Column(Float, nullable=False)
    corrosion_level = Column(Float, nullable=False)
    defect_type = Column(String(100))  # CRACK, WEAR, CORROSION
    defect_severity = Column(String(20))  # LOW, MEDIUM, HIGH, CRITICAL
    measurement_data = Column(Text)  # JSON with detailed measurements
    remarks = Column(Text)
    recommended_action = Column(String(200))
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
```

**Columns (15 total):**

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key |
| 2 | fitting_id | Integer | Foreign Key → fittings.id |
| 3 | inspection_date | DateTime | When inspected |
| 4 | inspection_type | String | Type of inspection |
| 5 | inspector_name | String | Inspector's name |
| 6 | inspector_id | String | Inspector's ID |
| 7 | status | String | PASS/FAIL/CONDITIONAL_PASS |
| 8 | wear_percentage | Float | Wear 0-100 |
| 9 | corrosion_level | Float | Corrosion 0-100 |
| 10 | defect_type | String | Type of defect |
| 11 | defect_severity | String | Severity level |
| 12 | measurement_data | Text | JSON measurements |
| 13 | remarks | Text | Additional notes |
| 14 | created_at | DateTime | Creation time |
| 15 | updated_at | DateTime | Update time |

---

### TABLE 3: `alerts`

**Definition in `backend/models.py` (lines 85-117):**

```
python
class Alert(Base):
    __tablename__ = "alerts"

    id = Column(Integer, primary_key=True, index=True)
    fitting_id = Column(Integer, ForeignKey("fittings.id"), index=True, nullable=False)
    alert_type = Column(String(50), nullable=False)  # WEAR_HIGH, CORROSION_MEDIUM
    risk_level = Column(String(20), nullable=False, index=True)  # LOW, MEDIUM, HIGH, CRITICAL
    title = Column(String(200), nullable=False)
    description = Column(Text)
    wear_percentage = Column(Float)
    corrosion_level = Column(Float)
    estimated_repair_cost = Column(Float)
    recommended_action = Column(String(200))
    is_resolved = Column(Boolean, default=False, index=True)
    resolve_date = Column(DateTime)
    is_notified = Column(Boolean, default=False)
    notification_date = Column(DateTime)
    predicted_failure_date = Column(DateTime)
    confidence_score = Column(Float)  # 0.0-1.0
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
```

**Columns (17 total):**

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key |
| 2 | fitting_id | Integer | Foreign Key → fittings.id |
| 3 | alert_type | String | Type of alert |
| 4 | risk_level | String | LOW/MEDIUM/HIGH/CRITICAL |
| 5 | title | String | Alert title |
| 6 | description | Text | Alert details |
| 7 | wear_percentage | Float | At time of alert |
| 8 | corrosion_level | Float | At time of alert |
| 9 | estimated_repair_cost | Float | Repair cost estimate |
| 10 | recommended_action | String | What to do |
| 11 | is_resolved | Boolean | Resolved status |
| 12 | resolve_date | DateTime | When resolved |
| 13 | is_notified | Boolean | Notification sent |
| 14 | notification_date | DateTime | When notified |
| 15 | predicted_failure_date | DateTime | ML predicted failure |
| 16 | confidence_score | Float | ML confidence 0-1 |
| 17 | created_at | DateTime | Creation time |

---

### TABLE 4: `system_metrics`

**Definition in `backend/models.py` (lines 120-140):**

```
python
class SystemMetrics(Base):
    __tablename__ = "system_metrics"

    id = Column(Integer, primary_key=True, index=True)
    total_fittings = Column(Integer, default=0)
    active_fittings = Column(Integer, default=0)
    critical_alerts = Column(Integer, default=0)
    high_alerts = Column(Integer, default=0)
    medium_alerts = Column(Integer, default=0)
    average_wear = Column(Float, default=0)
    average_corrosion = Column(Float, default=0)
    sync_rate = Column(Float, default=100)
    health_score = Column(Integer, default=100)
    last_sync = Column(DateTime)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
```

**Columns (12 total):**

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key |
| 2 | total_fittings | Integer | Total fittings count |
| 3 | active_fittings | Integer | Active fittings count |
| 4 | critical_alerts | Integer | Critical alerts count |
| 5 | high_alerts | Integer | High alerts count |
| 6 | medium_alerts | Integer | Medium alerts count |
| 7 | average_wear | Float | Average wear percentage |
| 8 | average_corrosion | Float | Average corrosion level |
| 9 | sync_rate | Float | Data sync rate |
| 10 | health_score | Integer | System health 0-100 |
| 11 | last_sync | DateTime | Last sync time |
| 12 | created_at | DateTime | Creation time |

---

## 3. HOW THE APP USES THE BACKEND

**App API Service:** `app/src/main/java/com/example/fitqr/data/api/FitQRApiService.kt`

The Android app uses **Retrofit** to communicate with the backend:

```
kotlin
interface FitQRApiService {

    // Fitting endpoints
    @GET("api/fittings/{id}")
    suspend fun getFitting(@Path("id") id: Int): Response<Fitting>

    @GET("api/fittings")
    suspend fun getAllFittings(
        @Query("page") page: Int = 0,
        @Query("limit") limit: Int = 50
    ): Response<List<Fitting>>

    @GET("api/fittings/qr/{qrCode}")
    suspend fun getFittingByQRCode(@Path("qrCode") qrCode: String): Response<Fitting>

    @POST("api/inspections")
    suspend fun createInspection(@Body inspection: Inspection): Response<Inspection>

    // UDM Integration
    @POST("api/udm/sync")
    suspend fun syncToUDM(@Body fitting: Fitting): Response<Map<String, String>>

    // TMS Integration
    @POST("api/tms/sync")
    suspend fun syncToTMS(@Body fitting: Fitting): Response<Map<String, String>>
}
```

---

## 4. HOW IT WORKS - FLOW DIAGRAM

```
┌─────────────────────────────────────────────────────────────────┐
│                        ANDROID APP                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Scanner    │  │  Inspection  │  │  Dashboard   │          │
│  │  Fragment    │  │   Fragment   │  │   Fragment   │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
│         │                 │                 │                   │
│         └─────────────────┼─────────────────┘                   │
│                           ▼                                     │
│              ┌────────────────────────┐                         │
│              │   FitQRApiService      │  (Retrofit)            │
│              │   (Kotlin Interface)   │                        │
│              └───────────┬────────────┘                         │
└──────────────────────────┼──────────────────────────────────────┘
                           │ HTTP JSON
                           ▼
┌──────────────────────────┼──────────────────────────────────────┐
│                     FASTAPI BACKEND                             │
│              ┌──────────┴────────────┐                          │
│              │   main.py             │                          │
│              │   (API Endpoints)     │                          │
│              └──────────┬────────────┘                          │
│                         │                                        │
│         ┌───────────────┼───────────────┐                       │
│         ▼               ▼               ▼                       │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐                │
│  │  fittings  │  │inspections │  │   alerts   │                │
│  │   CRUD     │  │   CRUD     │  │   CRUD     │                │
│  └─────┬──────┘  └─────┬──────┘  └─────┬──────┘                │
│        │               │               │                        │
│        └───────────────┼───────────────┘                        │
│                        ▼                                        │
│              ┌────────────────────┐                             │
│              │  SQLite Database  │                             │
│              │  (SQLAlchemy ORM) │                             │
│              └────────────────────┘                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## 5. KEY API ENDPOINTS

**From `backend/main.py`:**

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/fittings` | GET | Get all fittings |
| `/fittings/qr/{qr_code}` | GET | Get fitting by QR |
| `/fittings` | POST | Create new fitting |
| `/inspections` | GET | Get all inspections |
| `/inspections` | POST | Create inspection |
| `/alerts` | GET | Get all alerts |
| `/alerts/unresolved` | GET | Get active alerts |
| `/predict/risk` | POST | ML risk prediction |
| `/dashboard/stats` | GET | Dashboard statistics |

---

## 6. DATABASE INITIALIZATION

**Location:** `backend/database.py`

```
python
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

SQLALCHEMY_DATABASE_URL = "sqlite:///./fitqr.db"

engine = create_engine(
    SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False}
)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def init_db():
    """Initialize database tables"""
    Base.metadata.create_all(bind=engine)
```

---

## 7. SUMMARY

**Backend:** FastAPI (Python) with SQLite database  
**ORM:** SQLAlchemy  
**API Communication:** RESTful JSON over HTTP  

**4 Database Tables:**
1. **fittings** - Railway track components (20 columns)
2. **inspections** - Inspection records (15 columns)  
3. **alerts** - Risk alerts (17 columns)
4. **system_metrics** - Analytics (12 columns)

**App Integration:** The Android app uses Retrofit to make HTTP calls to the FastAPI backend, which then interacts with the SQLite database through SQLAlchemy ORM.
