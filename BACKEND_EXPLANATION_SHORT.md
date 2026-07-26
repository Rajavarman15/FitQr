# FITQR Backend & Database - Short Version with Full Details

## 1. BACKEND TECHNOLOGY

**Framework:** FastAPI (Python)  
**Database:** SQLite via SQLAlchemy ORM  
**Location:** `backend/main.py`

---

## 2. DATABASE TABLES

### Table 1: `fittings` (20 columns)
**Source:** `backend/models.py` lines 14-48

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key |
| 2 | qr_code | String | Unique QR identifier |
| 3 | fitting_type | String | ERC, Pad, Liner, Sleeper |
| 4 | status | String | ACTIVE/INACTIVE/DAMAGED/REPLACED |
| 5 | track_section | String | Railway section (e.g., Delhi-Agra) |
| 6 | zone | String | Railway zone (e.g., Northern Zone) |
| 7 | km_marker | Float | Kilometer marker |
| 8 | rail_gauge | String | BG/MG/NG |
| 9 | rail_specification | String | Rail type specification |
| 10 | installation_date | DateTime | Installation date |
| 11 | last_inspected_date | DateTime | Last inspection date |
| 12 | inspection_frequency_days | Integer | Days between inspections (default: 180) |
| 13 | warranty_period_months | Integer | Warranty in months (default: 36) |
| 14 | material_specification | String | Material type |
| 15 | condition_rating | Integer | Condition 0-100 (default: 100) |
| 16 | current_wear_percentage | Float | Current wear 0-100 |
| 17 | current_corrosion_level | Float | Current corrosion 0-100 |
| 18 | age_months | Integer | Age in months |
| 19 | created_at | DateTime | Record creation time |
| 20 | is_active | Boolean | Active status |

---

### Table 2: `inspections` (15 columns)
**Source:** `backend/models.py` lines 51-82

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key |
| 2 | fitting_id | Integer | Foreign Key → fittings.id |
| 3 | inspection_date | DateTime | Inspection date |
| 4 | inspection_type | String | Manufacturing/Pre-dispatch/In-service |
| 5 | inspector_name | String | Inspector's name |
| 6 | inspector_id | String | Inspector's ID |
| 7 | status | String | PASS/FAIL/CONDITIONAL_PASS |
| 8 | wear_percentage | Float | Wear level 0-100 |
| 9 | corrosion_level | Float | Corrosion level 0-100 |
| 10 | defect_type | String | CRACK/WEAR/CORROSION |
| 11 | defect_severity | String | LOW/MEDIUM/HIGH/CRITICAL |
| 12 | measurement_data | Text | JSON with detailed measurements |
| 13 | remarks | Text | Additional notes |
| 14 | created_at | DateTime | Creation time |
| 15 | updated_at | DateTime | Update time |

---

### Table 3: `alerts` (17 columns)
**Source:** `backend/models.py` lines 85-117

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | id | Integer | Primary Key |
| 2 | fitting_id | Integer | Foreign Key → fittings.id |
| 3 | alert_type | String | WEAR_HIGH, CORROSION_MEDIUM, etc. |
| 4 | risk_level | String | LOW/MEDIUM/HIGH/CRITICAL |
| 5 | title | String | Alert title |
| 6 | description | Text | Alert details |
| 7 | wear_percentage | Float | Wear at time of alert |
| 8 | corrosion_level | Float | Corrosion at time of alert |
| 9 | estimated_repair_cost | Float | Repair cost estimate |
| 10 | recommended_action | String | Recommended fix |
| 11 | is_resolved | Boolean | Resolved status |
| 12 | resolve_date | DateTime | Resolution date |
| 13 | is_notified | Boolean | Notification sent |
| 14 | notification_date | DateTime | Notification date |
| 15 | predicted_failure_date | DateTime | ML predicted failure |
| 16 | confidence_score | Float | ML confidence 0.0-1.0 |
| 17 | created_at | DateTime | Creation time |

---

### Table 4: `system_metrics` (12 columns)
**Source:** `backend/models.py` lines 120-140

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

## 3. HOW IT WORKS

**App → Backend Communication:**
- **File:** `app/src/main/java/com/example/fitqr/data/api/FitQRApiService.kt`
- Uses **Retrofit** (Kotlin) to make HTTP requests

**Backend API Endpoints (from `backend/main.py`):**

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/fittings` | GET | Get all fittings |
| `/fittings/qr/{qr_code}` | GET | Get by QR code |
| `/fittings` | POST | Create new fitting |
| `/inspections` | GET | Get all inspections |
| `/inspections` | POST | Create inspection |
| `/alerts` | GET | Get all alerts |
| `/alerts/unresolved` | GET | Get active alerts |
| `/predict/risk` | POST | ML risk prediction |
| `/dashboard/stats` | GET | Dashboard statistics |

**Data Flow:**
```
Android App (Retrofit) → FastAPI Backend → SQLAlchemy ORM → SQLite Database
```

---

## 4. KEY CODE REFERENCES

| Component | File | Lines |
|-----------|------|-------|
| Fitting Model | `backend/models.py` | 14-48 |
| Inspection Model | `backend/models.py` | 51-82 |
| Alert Model | `backend/models.py` | 85-117 |
| SystemMetrics Model | `backend/models.py` | 120-140 |
| API Endpoints | `backend/main.py` | 1-500 |
| Database Setup | `backend/database.py` | 1-30 |
| App API Service | `app/.../FitQRApiService.kt` | 1-60 |

---

## 5. SUMMARY

- **Backend:** FastAPI (Python) with SQLite
- **Tables:** 4 tables (fittings, inspections, alerts, system_metrics)
- **Total Columns:** 64 columns across all tables
- **App Integration:** Retrofit HTTP calls to FastAPI endpoints
