# FITQR - Developer Reference Guide

## Code Snippets & Usage Examples

This guide provides quick reference snippets for common tasks in the FITQR application.

---

## 🔐 Authentication

### Check User Role
```kotlin
// In any activity/fragment with SharedPreferences
val prefs = context?.getSharedPreferences("FitQR_Prefs", Context.MODE_PRIVATE)
val userRole = prefs?.getString("user_role", "FIELD_STAFF")

when (userRole) {
    "ADMIN" -> {
        // Show admin features
        binding.adminButton.visibility = View.VISIBLE
    }
    "FIELD_STAFF" -> {
        // Show field staff features
        binding.scanButton.visibility = View.VISIBLE
    }
}
```

### Get Logged-In User
```kotlin
val prefs = context?.getSharedPreferences("FitQR_Prefs", Context.MODE_PRIVATE)
val userEmail = prefs?.getString("user_email", "")
val userRole = prefs?.getString("user_role", "")
```

---

## 📊 Access Alerts

### Get All Unresolved Alerts
```kotlin
viewModel.getUnresolvedAlerts().observe(viewLifecycleOwner) { alerts ->
    // alerts: List<Alert>
    alerts.forEach { alert ->
        Log.d("Alert", "${alert.title} - ${alert.riskLevel}")
    }
}
```

### Get Critical Alerts Only
```kotlin
viewModel.getCriticalAlerts().observe(viewLifecycleOwner) { alerts ->
    val criticalCount = alerts.size
    updateUI(criticalCount)
}
```

### Insert New Alert
```kotlin
viewModelScope.launch {
    val alert = Alert(
        fittingId = fittingId,
        alertType = "WEAR_HIGH",
        riskLevel = "CRITICAL",
        title = "Component Wear Critical",
        description = "Wear: 92%, Corrosion: 85%",
        recommendedAction = "IMMEDIATE_REPLACEMENT"
    )
    repository.insertAlert(alert)
}
```

---

## ⚠️ Risk Assessment

### Calculate Risk Level
```kotlin
import com.example.fitqr.util.PredictiveMaintenanceAnalyzer

val riskAssessment = PredictiveMaintenanceAnalyzer.assessRisk(
    fittingId = 1,
    wearPercentage = 75,
    corrosionLevel = 60
)

when (riskAssessment.riskLevel) {
    RiskLevel.CRITICAL -> showCriticalAlert()
    RiskLevel.HIGH -> showHighRiskWarning()
    RiskLevel.MEDIUM -> showMediumRiskNotice()
    RiskLevel.LOW -> showNormalStatus()
}
```

### Predict Service Life
```kotlin
val remainingDays = PredictiveMaintenanceAnalyzer
    .predictRemainingServiceLife(wearPercentage = 75)
// remainingDays: 14 (2 weeks)

Toast.makeText(context, 
    "Service life: $remainingDays days remaining", 
    Toast.LENGTH_SHORT).show()
```

### Check Inspection Overdue
```kotlin
val isOverdue = PredictiveMaintenanceAnalyzer.isInspectionOverdue(
    lastInspectionDate = System.currentTimeMillis() - (200 * 24 * 60 * 60 * 1000),
    inspectionFrequencyDays = 180
)

if (isOverdue) {
    // Show overdue notification
    sendInspectionDueNotification()
}
```

### Estimate Repair Cost
```kotlin
val estimatedCost = PredictiveMaintenanceAnalyzer.estimateRepairCost(
    riskLevel = RiskLevel.HIGH,
    componentType = "ELASTIC_RAIL_CLIP"
)
// estimatedCost: 180.0 (150 * 1.2)
```

---

## 📱 SendNotifications

### Send Risk Alert
```kotlin
import com.example.fitqr.util.NotificationManager

val alert = Alert(/* ... */)

NotificationManager.sendRiskAlert(
    context = this,
    alert = alert,
    notificationId = alert.id
)
```

### Send Maintenance Due Notification
```kotlin
NotificationManager.sendMaintenanceDueNotification(
    context = this,
    componentId = "FIT-001",
    maintenanceType = "Bearing Replacement",
    recommendedDate = System.currentTimeMillis() + (7 * 24 * 60 * 60 * 1000)
)
```

### Send Inspection Due Notification
```kotlin
NotificationManager.sendInspectionDueNotification(
    context = this,
    componentId = "FIT-002",
    daysOverdue = 15
)
```

### Initialize Notification Channels
```kotlin
// In Application.onCreate() or MainActivity.onCreate()
NotificationManager.createNotificationChannels(context)
```

---

## 📊 Dashboard Analytics

### Calculate Dashboard Statistics
```kotlin
import com.example.fitqr.util.DashboardAnalytics

val stats = DashboardAnalytics.calculateStats(
    fittings = fittingsList,
    alerts = alertsList,
    inspections = inspectionsList
)

Log.d("Stats", """
    Total Fittings: ${stats.totalFittings}
    Active: ${stats.activeFittings}
    High Risk: ${stats.highRiskCount}
    Sync Rate: ${stats.syncSuccessRate}%
""".trimIndent())
```

### Generate Health Score
```kotlin
val healthScore = DashboardAnalytics.generateHealthScore(stats)
val healthStatus = DashboardAnalytics.generateHealthStatus(healthScore)

// healthScore: 75
// healthStatus: "GOOD"

binding.healthScoreText.text = "$healthScore"
binding.healthStatusText.text = healthStatus
```

### Get Recommended Actions
```kotlin
val actions = DashboardAnalytics.getRecommendedActions(stats)

actions.forEach { action ->
    // "URGENT: 3 critical alerts need immediate attention"
    // "Address 5 high-risk components within 1 week"
    Log.d("Recommendation", action)
}
```

### Generate Fitting Report
```kotlin
val report = DashboardAnalytics.generateFittingReport(
    fitting = fittingData,
    alert = alertData,
    lastInspection = inspectionData
)

println("""
    Fitting: ${report.qrCode}
    Risk Level: ${report.riskLevel}
    Wear: ${report.wearPercentage}%
    Remaining Life: ${report.estimatedRemainingLife} days
    Action: ${report.maintenanceStatus}
""".trimIndent())
```

---

## 💾 Database Operations

### Insert Fitting
```kotlin
viewModelScope.launch {
    val fitting = Fitting(
        qrCode = "ERC-2024-001",
        fittingType = "ELASTIC_RAIL_CLIP",
        vendorName = "VendorXYZ",
        vendorLotNumber = "LOT-001",
        batchNumber = "BATCH-2024-01",
        dateOfSupply = System.currentTimeMillis(),
        warrantyPeriodMonths = 24,
        quantity = 100,
        unitPrice = 150.0,
        trackSection = "Delhi-Agra",
        zone = "Northern",
        kmMarker = 125.5,
        location = "km 125-126",
        railGauge = "BG"
    )
    
    val fittingId = repository.insertFitting(fitting)
    Log.d("DB", "Fitting inserted with ID: $fittingId")
}
```

### Insert Inspection
```kotlin
viewModelScope.launch {
    val inspection = Inspection(
        fittingId = 1,
        inspectionDate = System.currentTimeMillis(),
        inspectionType = "IN_SERVICE",
        inspector = "John Doe",
        status = "CONDITIONAL_PASS",
        remarks = "Minor wear observed, monitor closely",
        defectType = "WEAR",
        defectSeverity = "MEDIUM",
        measurementData = """{"gap": 2.5, "thickness": 8.0}"""
    )
    
    val inspectionId = repository.insertInspection(inspection)
    Log.d("DB", "Inspection inserted with ID: $inspectionId")
}
```

### Query Fittings by Status
```kotlin
repository.getFittingsByStatus("ACTIVE").observe(viewLifecycleOwner) { fittings ->
    // fittings: List<Fitting>
    val activeCount = fittings.size
    updateUI(activeCount)
}
```

### Get Inspection History
```kotlin
repository.getInspectionsByFitting(fittingId).observe(viewLifecycleOwner) { inspections ->
    // inspections: List<Inspection>
    inspections.forEach { inspection ->
        Log.d("History", """
            Type: ${inspection.inspectionType}
            Date: ${inspection.inspectionDate}
            Status: ${inspection.status}
        """.trimIndent())
    }
}
```

---

## 🔄 ViewModel Patterns

### MVVM with LiveData
```kotlin
class MyViewModel(private val repository: FittingRepository) : ViewModel() {
    
    private val _fittings = MutableLiveData<List<Fitting>>()
    val fittings: LiveData<List<Fitting>> = _fittings
    
    private val _isLoading = MutableLiveData<Boolean>(false)
    val isLoading: LiveData<Boolean> = _isLoading
    
    private val _error = MutableLiveData<String?>()
    val error: LiveData<String?> = _error
    
    fun loadFittings() {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val result = repository.getAllFittings().first()
                _fittings.value = result
            } catch (e: Exception) {
                _error.value = e.message
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun clearError() {
        _error.value = null
    }
}
```

### Observe in Fragment
```kotlin
viewModel.fittings.observe(viewLifecycleOwner) { fittings ->
    adapter.submitList(fittings)
}

viewModel.isLoading.observe(viewLifecycleOwner) { isLoading ->
    progressBar.visibility = if (isLoading) View.VISIBLE else View.GONE
}

viewModel.error.observe(viewLifecycleOwner) { error ->
    error?.let {
        Toast.makeText(requireContext(), it, Toast.LENGTH_SHORT).show()
        viewModel.clearError()
    }
}
```

---

## 🧭 Navigation

### Navigate with Arguments
```kotlin
// From scanner to detail
val action = ScannerFragmentDirections
    .actionScannerToDetail(fittingId = 1)
findNavController().navigate(action)

// From detail to inspection
val action = DetailFragmentDirections
    .actionDetailToInspection(fittingId = 1)
findNavController().navigate(action)
```

### Receive Arguments
```kotlin
val args: DetailFragmentArgs by navArgs()
val fittingId = args.fittingId
```

### Pop Back Stack
```kotlin
findNavController().popBackStack()
```

---

## 📷 QR Scanning

### Parse QR Data
```kotlin
val qrText = "ELASTIC_RAIL_CLIP|LOT-001|20240101|100|BATCH-2024"
val qrData = QRData.fromQRCode(qrText)

qrData?.let {
    Log.d("QR", """
        Type: ${it.fittingType}
        Lot: ${it.vendorLotNumber}
        Quantity: ${it.quantity}
    """.trimIndent())
}
```

### Lookup by QR Code
```kotlin
viewModelScope.launch {
    val fitting = repository.getFittingByQRCode(qrCode)
    if (fitting != null) {
        displayFittingDetails(fitting)
    } else {
        showNotFoundMessage()
    }
}
```

---

## 🎨 UI Patterns

### Color Coding by Risk Level
```kotlin
val color = when (riskLevel) {
    RiskLevel.CRITICAL -> Color.RED
    RiskLevel.HIGH -> Color.parseColor("#FF9800")
    RiskLevel.MEDIUM -> Color.parseColor("#FFC107")
    RiskLevel.LOW -> Color.GREEN
}
card.setBackgroundColor(color)
```

### Visibility State Management
```kotlin
// Show success state
binding.resultContainer.visibility = View.VISIBLE
binding.emptyState.visibility = View.GONE
binding.listRecyclerView.visibility = View.GONE

// Show empty state
binding.resultContainer.visibility = View.GONE
binding.emptyState.visibility = View.VISIBLE
binding.listRecyclerView.visibility = View.GONE

// Show loading
binding.progressBar.visibility = View.VISIBLE
```

### Form Validation
```kotlin
fun validateInspectionForm(): Boolean {
    val inspector = binding.editInspectorName.text.toString()
    val remarks = binding.editRemarks.text.toString()
    
    return when {
        inspector.isEmpty() -> {
            Toast.makeText(context, "Enter inspector name", Toast.LENGTH_SHORT).show()
            false
        }
        binding.wearSlider.progress < 0 -> {
            Toast.makeText(context, "Set wear percentage", Toast.LENGTH_SHORT).show()
            false
        }
        else -> true
    }
}
```

---

## 🧪 Testing Examples

### Unit Test for Risk Assessment
```kotlin
@Test
fun testRiskAssessment() {
    val assessment = PredictiveMaintenanceAnalyzer.assessRisk(
        fittingId = 1,
        wearPercentage = 75,
        corrosionLevel = 60
    )
    
    assertEquals(RiskLevel.HIGH, assessment.riskLevel)
    assertTrue(assessment.maintenanceNeeded)
}
```

### Unit Test for Health Score
```kotlin
@Test
fun testHealthScore() {
    val stats = DashboardAnalytics.DashboardStats(
        totalFittings = 100,
        highRiskCount = 10,
        overdueInspections = 2,
        unResolvedAlerts = 5
    )
    
    val score = DashboardAnalytics.generateHealthScore(stats)
    assertTrue(score in 0..100)
}
```

---

## 🔗 Common Patterns

### Repository Access Pattern
```kotlin
// In ViewModel
viewModelScope.launch {
    try {
        val data = repository.getAllFittings().first()
        _liveData.value = data
    } catch (e: Exception) {
        _error.value = e.message
    }
}
```

### Coroutine with Error Handling
```kotlin
viewModelScope.launch {
    try {
        _isLoading.value = true
        // Do work
        val result = heavyComputation()
        _result.value = result
    } catch (e: Exception) {
        _error.value = "Operation failed: ${e.message}"
    } finally {
        _isLoading.value = false
    }
}
```

### Flow to LiveData
```kotlin
val liveData = repository.getAllFittings()
    .asLiveData(viewModelScope.coroutineContext)
```

---

## 📝 Logging

### Log Different Levels
```kotlin
Log.d("TAG", "Debug message: $variable")
Log.i("TAG", "Info message")
Log.w("TAG", "Warning message")
Log.e("TAG", "Error message", exception)
```

### Conditional Logging
```kotlin
if (BuildConfig.DEBUG) {
    Log.d("TAG", "Detailed info: $detailedData")
}
```

---

## 🚀 Performance Tips

1. **Don't fetch all data at once**
   ```kotlin
   // ❌ Bad
   val allFittings = repository.getAllFittings().first()
   
   // ✅ Good
   repository.getAllFittings()
       .take(20)  // Limit results
       .observe(viewLifecycleOwner) { fittings -> }
   ```

2. **Use Flow for continuous updates**
   ```kotlin
   repository.getUnresolvedAlerts()
       .flowWithLifecycle(lifecycle, Lifecycle.State.STARTED)
       .collect { alerts -> updateUI(alerts) }
   ```

3. **Lazy load images and data**
   ```kotlin
   // Load only visible items in RecyclerView
   // Use DiffUtil for efficient updates
   ```

4. **Cancel coroutines properly**
   ```kotlin
   // Use viewModelScope - automatically cancelled
   viewModelScope.launch { }
   ```

---

## 🎓 Best Practices

1. **Always use LiveData for UI state**
2. **Use ViewBinding instead of findViewById**
3. **Keep ViewModels independent of Android classes**
4. **Use Repository for all data access**
5. **Handle errors appropriately**
6. **Validate user input before submission**
7. **Use appropriate logging levels**
8. **Test critical business logic**
9. **Document complex algorithms**
10. **Keep UI logic in Fragments/Activities only**

---

## 📚 Related Files

- Main models: `com.example.fitqr.data.model.*`
- Database: `com.example.fitqr.data.database.*`
- Repositories: `com.example.fitqr.data.repository.*`
- ViewModels: `com.example.fitqr.ui.*ViewModel`
- Utilities: `com.example.fitqr.util.*`
- Resources: `res/layout/*`, `res/values/*`

---

**Last Updated**: February 26, 2026  
**Version**: 1.0.0
