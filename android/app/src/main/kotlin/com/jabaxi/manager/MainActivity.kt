package com.jabaxi.manager

import android.os.Build
import android.os.Bundle
import com.google.android.gms.common.moduleinstall.ModuleInstall
import com.google.android.gms.common.moduleinstall.ModuleInstallRequest
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.time.Duration
import java.time.Instant

class MainActivity : FlutterActivity() {
    // Android 12+ drops the animated splash at the app's first frame: let its second play out
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { view ->
                val end = view.iconAnimationStart?.plus(view.iconAnimationDuration ?: Duration.ZERO)
                val left = end?.let { Duration.between(Instant.now(), it).toMillis() } ?: 0L
                view.postDelayed({ view.remove() }, left.coerceAtLeast(0L))
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The scanner of Google's services, for a product's barcode (ScanBarcodeButton): it asks for no camera
        // permission and reads the bars on the phone
        val products = GmsBarcodeScannerOptions.Builder()
            .setBarcodeFormats(Barcode.FORMAT_EAN_13, Barcode.FORMAT_EAN_8, Barcode.FORMAT_UPC_A)
            .build()
        val scanner = GmsBarcodeScanning.getClient(this, products)
        // Asked for at each start, the phone fetches it once: only Google Play installs it with the app, and
        // without it the first scan just fails
        ModuleInstall.getClient(this).installModules(ModuleInstallRequest.newBuilder().addApi(scanner).build())
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "delivery/barcode")
            .setMethodCallHandler { call, result ->
                if (call.method != "scan") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                scanner.startScan()
                    .addOnSuccessListener { result.success(it.rawValue) }
                    .addOnCanceledListener { result.success(null) }
                    .addOnFailureListener { result.error("unavailable", it.message, null) }
            }
    }
}
