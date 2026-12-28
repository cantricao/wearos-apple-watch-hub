package com.pulseflow.wear.data

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import androidx.health.services.client.HealthServices
import androidx.health.services.client.MeasureCallback
import androidx.health.services.client.data.Availability
import androidx.health.services.client.data.DataPointContainer
import androidx.health.services.client.data.DataType
import androidx.health.services.client.data.DeltaDataType
import androidx.health.services.client.data.SampleDataPoint
import com.pulseflow.wear.model.DailyMetrics
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.guava.await
import kotlinx.coroutines.isActive
import kotlin.math.sin

/**
 * Production-ready Wear OS Health Services repository using MeasureClient (live HR)
 * and PassiveMonitoringClient capabilities check (daily steps/calories).
 * Automatically falls back to simulated readings on emulators or when BODY_SENSORS
 * permission / hardware sensors are unavailable.
 */
class HealthServicesWellnessRepository(
    private val context: Context
) : WellnessRepository {

    private val _metrics = MutableStateFlow(WellnessStore.loadMetrics(context))
    override val metrics: Flow<DailyMetrics> = _metrics.asStateFlow()

    private val _sensorSource = MutableStateFlow("Checking sensors…")
    val sensorSource = _sensorSource.asStateFlow()

    override fun adjustHydration(deltaMl: Int) {
        _metrics.update { it.adjustHydration(deltaMl) }
        WellnessStore.saveMetrics(context, _metrics.value)
    }

    suspend fun refreshPassiveCapabilities() {
        runCatching {
            val client = HealthServices.getClient(context)
            val caps = client.passiveMonitoringClient.getCapabilitiesAsync().await()
            val hasSteps = DataType.STEPS_DAILY in caps.supportedDataTypesPassiveMonitoring
            val hasCals = DataType.CALORIES_DAILY in caps.supportedDataTypesPassiveMonitoring
            _sensorSource.value = when {
                hasSteps && hasCals -> "Health Services ready"
                else -> "Mock (no passive sensors)"
            }
        }.onFailure {
            _sensorSource.value = "Mock (emulator fallback)"
        }
    }

    override fun heartRateSamples(): Flow<Int> = callbackFlow {
        val hasPermission = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.BODY_SENSORS
        ) == PackageManager.PERMISSION_GRANTED

        var usingRealSensor = false
        var measureCallback: MeasureCallback? = null

        if (hasPermission) {
            runCatching {
                val measureClient = HealthServices.getClient(context).measureClient
                val caps = measureClient.getCapabilitiesAsync().await()
                if (DataType.HEART_RATE_BPM in caps.supportedDataTypesMeasure) {
                    val callback = object : MeasureCallback {
                        override fun onAvailabilityChanged(
                            dataType: DeltaDataType<*, *>,
                            availability: Availability
                        ) = Unit

                        override fun onDataReceived(data: DataPointContainer) {
                            val hrPoints: List<SampleDataPoint<Double>> =
                                data.getData(DataType.HEART_RATE_BPM)
                            hrPoints.lastOrNull()?.let { point ->
                                val bpm = point.value.toInt()
                                if (bpm in 30..240) {
                                    _metrics.update { it.recordHeartRate(bpm) }
                                    trySend(bpm)
                                }
                            }
                        }
                    }
                    measureClient.registerMeasureCallback(DataType.HEART_RATE_BPM, callback)
                    measureCallback = callback
                    usingRealSensor = true
                    _sensorSource.value = "Health Services (Live)"
                }
            }
        }

        if (!usingRealSensor) {
            _sensorSource.value = if (hasPermission) {
                "Simulated HR (no hardware sensor)"
            } else {
                "Simulated HR (grant BODY_SENSORS)"
            }
            var step = 0
            while (currentCoroutineContext().isActive) {
                val wave = (sin(step * 0.65) * 9.0).toInt()
                val sample = (72 + wave).coerceIn(58, 92)
                _metrics.update { it.recordHeartRate(sample) }
                trySend(sample)
                step++
                delay(2_000L)
            }
        }

        awaitClose {
            val cb = measureCallback
            if (cb != null) {
                runCatching {
                    HealthServices.getClient(context).measureClient
                        .unregisterMeasureCallbackAsync(DataType.HEART_RATE_BPM, cb)
                }
            }
        }
    }
}
