# FitQR — Complete Source Code for Project Report
*Smart India Hackathon 2025 — Railway Track Fittings QR Management System*

---

## Table of Contents
1. [Android Application (Kotlin)](#1-android-application-kotlin)
2. [Backend API (Python/FastAPI)](#2-backend-api-pythonfastapi)
3. [Web Frontend (HTML/JS/CSS)](#3-web-frontend-htmljscss)
4. [Build Configuration](#4-build-configuration)

---

## 1. Android Application (Kotlin)

### 1.1 MainActivity.kt
```kotlin
package com.example.fitqr

import android.content.Intent
import android.content.SharedPreferences
import android.os.Bundle
import android.view.Menu
import android.view.MenuItem
import android.view.View
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.navigation.findNavController
import androidx.navigation.fragment.NavHostFragment
import androidx.navigation.ui.AppBarConfiguration
import androidx.navigation.ui.navigateUp
import androidx.navigation.ui.setupActionBarWithNavController
import androidx.navigation.ui.setupWithNavController
import com.example.fitqr.data.api.AuthInterceptor
import com.example.fitqr.databinding.ActivityMainBinding
import com.example.fitqr.ui.login.LoginActivity
import com.google.android.material.bottomnavigation.BottomNavigationView
import com.google.android.material.navigation.NavigationView
import com.google.android.material.snackbar.Snackbar
import com.google.firebase.auth.FirebaseAuth

class MainActivity : AppCompatActivity() {

    private lateinit var appBarConfiguration: AppBarConfiguration
    private lateinit var binding: ActivityMainBinding
    private lateinit var prefs: SharedPreferences

    companion object {
        private const val PREFS_NAME = "FitQR_Prefs"
        private const val KEY_USER_EMAIL = "user_email"
    }
            startActivity(intent)
            finish()
            return
        }

        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)
        setSupportActionBar(binding.appBarMain.toolbar)

        val navHostFragment =
            supportFragmentManager.findFragmentById(R.id.nav_host_fragment_content_main) as NavHostFragment
        val navController = navHostFragment.navController

        val navView: NavigationView? = findViewById(R.id.nav_view)
        val bottomNavView: BottomNavigationView? = findViewById(R.id.bottom_nav_view)

        appBarConfiguration = AppBarConfiguration(
            setOf(
                R.id.navigation_scan, R.id.navigation_history, R.id.navigation_profile,
                R.id.nav_settings, R.id.adminFragment, R.id.navigation_scanner,
                R.id.navigation_fittings, R.id.navigation_dashboard, R.id.navigation_reports,
                R.id.nav_transform, R.id.nav_reflow, R.id.nav_slideshow
            ),
            findViewById(R.id.drawer_layout)
        )

        setupActionBarWithNavController(navController, appBarConfiguration)
        navView?.setupWithNavController(navController)

        navView?.setNavigationItemSelectedListener { menuItem ->
            when (menuItem.itemId) {
                R.id.nav_logout -> {
                    prefs.edit().clear().apply()
                    FirebaseAuth.getInstance().signOut()
                    val intent = Intent(this, LoginActivity::class.java)
                    intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
                    startActivity(intent)
                    finish()
                    true
                }
                R.id.adminFragment -> {
                    if (AuthInterceptor.isAdmin(prefs)) {
                        findNavController(R.id.nav_host_fragment_content_main).navigate(R.id.adminFragment)
                    } else {
                        Toast.makeText(this, "Admin access required", Toast.LENGTH_SHORT).show()
                    }
                    true
                }
                else -> {
                    findNavController(R.id.nav_host_fragment_content_main).navigate(menuItem.itemId)
                    true
                }
            }
        }
        updateAdminMenuVisibility()
        bottomNavView?.setupWithNavController(navController)
    }

    private fun updateAdminMenuVisibility() {
        val navView: NavigationView? = findViewById(R.id.nav_view)
        navView?.menu?.findItem(R.id.adminFragment)?.isVisible = AuthInterceptor.isAdmin(prefs)
    }

    override fun onCreateOptionsMenu(menu: Menu): Boolean {
        val result = super.onCreateOptionsMenu(menu)
        val navView: NavigationView? = findViewById(R.id.nav_view)
        if (navView == null) menuInflater.inflate(R.menu.overflow, menu)
        return result
    }

    override fun onOptionsItemSelected(item: MenuItem): Boolean {
        when (item.itemId) {
            R.id.nav_settings -> {
                findNavController(R.id.nav_host_fragment_content_main).navigate(R.id.nav_settings)
                return true
            }
        }
        return super.onOptionsItemSelected(item)
    }

    override fun onSupportNavigateUp(): Boolean {
        val navController = findNavController(R.id.nav_host_fragment_content_main)
        return navController.navigateUp(appBarConfiguration) || super.onSupportNavigateUp()
    }
}
```

### 1.2 ScannerFragment.kt — QR Code Scanning with ML Kit
```kotlin
package com.example.fitqr.ui.scanner

import android.Manifest
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.fragment.app.Fragment
import android.app.AlertDialog
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.lifecycle.ViewModelProvider
import com.example.fitqr.data.api.ApiClient
import com.example.fitqr.data.database.FitQRDatabase
import com.example.fitqr.data.repository.FittingRepository
import com.example.fitqr.databinding.FragmentScannerBinding
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.common.InputImage
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class ScannerFragment : Fragment() {
    private var _binding: FragmentScannerBinding? = null
    private val binding get() = _binding!!

    private lateinit var viewModel: ScannerViewModel
    private lateinit var cameraExecutor: ExecutorService
    private var hasScannedCode = false

    private val requestCameraPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { isGranted ->
        if (isGranted) startCamera()
        else if (!shouldShowRequestPermissionRationale(Manifest.permission.CAMERA)) {
            showAppSettingsDialog()
        } else {
            showPermissionRationaleDialog()
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?, savedInstanceState: Bundle?
    ): View {
        _binding = FragmentScannerBinding.inflate(inflater, container, false)
        return binding.root
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)

        val context = requireContext()
        val database = FitQRDatabase.getDatabase(context)
        val repository = FittingRepository(
            database.fittingDao(), database.inspectionDao(),
            database.alertDao(), ApiClient.getApiService(context)
        )
        viewModel = ViewModelProvider(this, ScannerViewModel.Factory(repository))
            .get(ScannerViewModel::class.java)

        cameraExecutor = Executors.newSingleThreadExecutor()
        observeViewModel()

        if (ContextCompat.checkSelfPermission(requireContext(), Manifest.permission.CAMERA)
            == PackageManager.PERMISSION_GRANTED
        ) {
            startCamera()
        } else {
            showPermissionRationaleDialog()
        }

        binding.btnClear.setOnClickListener {
            viewModel.clearScanResult()
            hasScannedCode = false
            binding.previewView.visibility = View.VISIBLE
            binding.resultContainer.visibility = View.GONE
        }
    }

    private fun observeViewModel() {
        viewModel.scanResult.observe(viewLifecycleOwner) { qrData ->
            qrData?.let {
                binding.textQRContent.text = "Type: ${it.fittingType}\nLot: ${it.vendorLotNumber}"
            }
        }
        viewModel.fittingData.observe(viewLifecycleOwner) { fitting ->
            fitting?.let {
                binding.textFittingDetails.text = """
                    Fitting ID: ${it.id}
                    Type: ${it.fittingType}
                    Vendor: ${it.vendorName}
                    Status: ${it.status}
                    Location: ${it.location}
                """.trimIndent()
            }
        }
        viewModel.isLoading.observe(viewLifecycleOwner) {
            binding.progressBar.visibility = if (it) View.VISIBLE else View.GONE
        }
        viewModel.error.observe(viewLifecycleOwner) {
            it?.let { Toast.makeText(requireContext(), it, Toast.LENGTH_SHORT).show() }
        }
        viewModel.success.observe(viewLifecycleOwner) {
            if (it) {
                hasScannedCode = true
                binding.previewView.visibility = View.GONE
                binding.resultContainer.visibility = View.VISIBLE
            }
        }
    }

    private fun startCamera() {
        val cameraProviderFuture = ProcessCameraProvider.getInstance(requireContext())
        cameraProviderFuture.addListener({
            val cameraProvider = cameraProviderFuture.get()

            val preview = Preview.Builder().build().also {
                it.setSurfaceProvider(binding.previewView.surfaceProvider)
            }

            val imageAnalysis = ImageAnalysis.Builder()
                .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                .build().also {
                    it.setAnalyzer(cameraExecutor, QRCodeAnalyzer { qrContent ->
                        if (!hasScannedCode) viewModel.onQRCodeScanned(qrContent)
                    })
                }

            try {
                cameraProvider.unbindAll()
                cameraProvider.bindToLifecycle(
                    this, CameraSelector.DEFAULT_BACK_CAMERA, preview, imageAnalysis
                )
            } catch (exc: Exception) {
                Toast.makeText(requireContext(), "Error: ${exc.message}", Toast.LENGTH_SHORT).show()
            }
        }, ContextCompat.getMainExecutor(requireContext()))
    }

    private fun showPermissionRationaleDialog() {
        AlertDialog.Builder(requireContext())
            .setTitle("Camera Permission Required")
            .setMessage("FitQR needs camera access to scan QR codes on fittings.")
            .setPositiveButton("Grant Permission") { _, _ ->
                requestCameraPermission.launch(Manifest.permission.CAMERA)
            }
            .setNegativeButton("Cancel", null)
            .show()
    }

    private fun showAppSettingsDialog() {
        AlertDialog.Builder(requireContext())
            .setTitle("Camera Permission Denied")
            .setMessage("Camera permission is required. Please enable it in app settings.")
            .setPositiveButton("Open Settings") { _, _ ->
                startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.fromParts("package", requireContext().packageName, null)
                })
            }
            .setNegativeButton("Cancel", null)
            .show()
    }

    override fun onDestroyView() {
        super.onDestroyView()
        cameraExecutor.shutdown()
        _binding = null
    }
}

class QRCodeAnalyzer(private val onQRCodeScanned: (String) -> Unit) : ImageAnalysis.Analyzer {
    private val scanner = BarcodeScanning.getClient(
        BarcodeScannerOptions.Builder()
            .setBarcodeFormats(
                com.google.mlkit.vision.barcode.common.Barcode.FORMAT_QR_CODE,
                com.google.mlkit.vision.barcode.common.Barcode.FORMAT_CODE_128
            ).build()
    )

    override fun analyze(imageProxy: androidx.camera.core.ImageProxy) {
        val mediaImage = imageProxy.image
        if (mediaImage != null) {
            val image = InputImage.fromMediaImage(
                mediaImage, imageProxy.imageInfo.rotationDegrees
            )
            scanner.process(image)
                .addOnSuccessListener { barcodes ->
                    for (barcode in barcodes) {
                        barcode.rawValue?.let { onQRCodeScanned(it) }
                    }
                }
                .addOnCompleteListener { imageProxy.close() }
        } else {
            imageProxy.close()
        }
    }
}
```

### 1.3 DashboardFragment.kt — Analytics Dashboard
```kotlin
package com.example.fitqr.ui.dashboard

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Toast
import androidx.fragment.app.Fragment
import androidx.lifecycle.ViewModelProvider
import androidx.recyclerview.widget.LinearLayoutManager
import com.example.fitqr.R
import com.example.fitqr.data.api.ApiClient
import com.example.fitqr.data.database.FitQRDatabase
import com.example.fitqr.data.repository.FittingRepository
import com.example.fitqr.databinding.FragmentDashboardBinding
import com.example.fitqr.ui.slideshow.DashboardSlideAdapter
import androidx.navigation.fragment.findNavController

class DashboardFragment : Fragment() {

    private var _binding: FragmentDashboardBinding? = null
    private val binding get(
