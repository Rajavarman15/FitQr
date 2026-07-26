# FITQR Backend Summary (For Professor)

## Backend: FastAPI (Python) + SQLite (SQLAlchemy ORM)

## Database Tables:

### 1. fittings (20 columns)
- **Purpose:** Railway track components
- **Key columns:** id, qr_code, fitting_type (ERC/Pad/Liner/Sleeper), status, track_section, zone, km_marker, rail_gauge, current_wear_percentage, current_corrosion_level, age_months
- **Code:** `backend/models.py` lines 14-48

### 2. inspections (15 columns)
- **Purpose:** Inspection records
- **Key columns:** id, fitting_id, inspection_date, inspector_name, wear_percentage (0-100), corrosion_level (0-100), defect_type, status (PASS/FAIL)
- **Code:** `backend/models.py` lines 51-82

### 3. alerts (17 columns)
- **Purpose:** Risk warnings & maintenance notifications
- **Key columns:** id, fitting_id, alert_type, risk_level (LOW/MEDIUM/HIGH/CRITICAL), is_resolved, confidence_score, predicted_failure_date
- **Code:** `backend/models.py` lines 85-117

### 4. system_metrics (12 columns)
- **Purpose:** Dashboard analytics
- **Key columns:** total_fittings, active_fittings, critical_alerts, health_score, average_wear, sync_rate
- **Code:** `backend/models.py` lines 120-140

## App Integration:
- Android uses Retrofit (`app/.../FitQRApiService.kt`) → HTTP calls → FastAPI endpoints (`/fittings`, `/inspections`, `/alerts`)
