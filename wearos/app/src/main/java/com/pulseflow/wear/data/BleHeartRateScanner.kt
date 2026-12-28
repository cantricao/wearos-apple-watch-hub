package com.pulseflow.wear.data

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothManager
import android.bluetooth.le.BluetoothLeScanner
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import androidx.core.content.ContextCompat
import com.pulseflow.wear.model.BleSensorState
import java.util.UUID

/**
 * Battery-conscious BLE Heart Rate Service scanner (UUID 0x180D) giving Wear OS
 * full parity with watchOS BluetoothSensorManager. Uses LOW_POWER scan mode and
 * stops automatically after 20 seconds so the radio never drains the watch battery.
 */
class BleHeartRateScanner(
    private val context: Context,
    private val onStateChange: (BleSensorState) -> Unit
) {
    companion object {
        val HEART_RATE_SERVICE_UUID: UUID =
            UUID.fromString("0000180D-0000-1000-8000-00805F9B34FB")
        const val SCAN_TIMEOUT_MS = 20_000L
    }

    private var scanner: BluetoothLeScanner? = null
    private var scanCallback: ScanCallback? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var timeoutRunnable: Runnable? = null

    fun hasRequiredPermissions(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ContextCompat.checkSelfPermission(context, Manifest.permission.BLUETOOTH_SCAN) ==
                PackageManager.PERMISSION_GRANTED &&
                ContextCompat.checkSelfPermission(context, Manifest.permission.BLUETOOTH_CONNECT) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    @SuppressLint("MissingPermission")
    fun toggleScan(currentlyScanning: Boolean) {
        if (currentlyScanning) {
            stopScan()
            onStateChange(BleSensorState(isScanning = false, statusMessage = "BLE scan stopped"))
            return
        }

        if (!hasRequiredPermissions()) {
            onStateChange(
                BleSensorState(isScanning = false, statusMessage = "Grant Bluetooth permissions")
            )
            return
        }

        val bluetoothManager =
            context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
        val adapter = bluetoothManager?.adapter
        val leScanner = adapter?.bluetoothLeScanner
        if (adapter == null || !adapter.isEnabled || leScanner == null) {
            onStateChange(
                BleSensorState(isScanning = false, statusMessage = "Bluetooth unavailable (Emulator)")
            )
            return
        }

        val filter = ScanFilter.Builder()
            .setServiceUuid(ParcelUuid(HEART_RATE_SERVICE_UUID))
            .build()
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_POWER)
            .build()

        val callback = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                val deviceName = result.device?.name ?: "BLE Heart Sensor"
                stopScan()
                onStateChange(
                    BleSensorState(
                        isScanning = false,
                        connectedDeviceName = deviceName,
                        statusMessage = "Found $deviceName"
                    )
                )
            }

            override fun onScanFailed(errorCode: Int) {
                stopScan()
                onStateChange(
                    BleSensorState(
                        isScanning = false,
                        statusMessage = "BLE scan failed (code $errorCode)"
                    )
                )
            }
        }

        scanner = leScanner
        scanCallback = callback
        runCatching {
            leScanner.startScan(listOf(filter), settings, callback)
            val timeout = Runnable {
                if (scanCallback != null) {
                    stopScan()
                    onStateChange(
                        BleSensorState(
                            isScanning = false,
                            statusMessage = "BLE scan timed out (20s)"
                        )
                    )
                }
            }
            timeoutRunnable = timeout
            mainHandler.postDelayed(timeout, SCAN_TIMEOUT_MS)
            onStateChange(
                BleSensorState(
                    isScanning = true,
                    statusMessage = "Scanning HR sensors (low power, 20s)…"
                )
            )
        }.onFailure {
            stopScan()
            onStateChange(
                BleSensorState(isScanning = false, statusMessage = "BLE scan unavailable")
            )
        }
    }

    @SuppressLint("MissingPermission")
    fun stopScan() {
        timeoutRunnable?.let { mainHandler.removeCallbacks(it) }
        timeoutRunnable = null
        val cb = scanCallback ?: return
        runCatching { scanner?.stopScan(cb) }
        scanCallback = null
    }
}
