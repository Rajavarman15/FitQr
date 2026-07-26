# MongoDB Migration Plan for FitQR Backend

## Information Gathered:
**Current Stack**: SQLAlchemy + SQLite/MySQL
- `database.py`: SQL engine/session, get_db()
- `models.py`: SQLAlchemy ORM models (Fitting, Inspection, Alert, User, QRUpdate, SystemMetrics)
- `crud.py`: SQL CRUD classes (FittingCRUD, UserCRUD etc.)
- `main.py`: Depends(get_db), startup init_db()
- `utils.py`: SQL-dependent auth deps (get_current_user)
- `requirements.txt`: SQL deps (sqlalchemy, PyMySQL)

**Entities to Migrate** (from models.py):
1. **fittings** (main)
2. **inspections** 
3. **alerts** 
4. **users** (auth)
5. **qr_updates** (field staff)
6. **system_metrics** (dashboard)

## Plan:
### Phase 1: Setup & Core
1. **requirements.txt**: Add pymongo, dnspython; remove SQLAlchemy/PyMySQL
2. **database.py**: MongoClient, get_mongo_db() → return client['fitqr']
3. **models.py**: Remove SQLAlchemy, keep Pydantic BaseModels for ref

### Phase 2: User/Auth (Priority - registration works)
4. **UserCRUD** (crud.py): pymongo insert/find/update for users collection
5. **utils.py**: Update get_current_user/get_db → get_mongo_db
6. **main.py**: Depends(get_mongo_db), remove SQL init

### Phase 3: Core Entities
7. **FittingCRUD, InspectionCRUD, AlertCRUD, QRUpdateCRUD**: pymongo equivalents (find_one/filter/insert_one etc.)
8. **AnalyticsCRUD**: Mongo aggregation pipelines for stats

### Phase 4: Test & Complete
9. Update setup.bat/sh for Mongo (docker/local)
10. Test all endpoints, registration unique validation

**Dependent Files**:
- backend/requirements.txt
- backend/database.py 
- backend/crud.py
- backend/utils.py
- backend/main.py
- backend/models.py (minimize)
- backend/setup.bat (add Mongo)

**Followup**:
- Install MongoDB (docker/local)
- pip install -r requirements.txt
- Test registration (duplicate employee_id → 400)

Confirm plan before Phase 1 edits?
