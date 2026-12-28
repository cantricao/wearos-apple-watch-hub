package com.pulseflow.wear.data

import com.pulseflow.wear.model.DailyMetrics
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.update
import kotlin.math.sin

interface WellnessRepository {
    val metrics: Flow<DailyMetrics>
    fun adjustHydration(deltaMl: Int)
    fun heartRateSamples(): Flow<Int>
}

/**
 * In-memory sample repository so the app works immediately in an emulator
 * without requiring physical sensors. Replace with Wear OS Health Services
 * (MeasureClient / PassiveMonitoringClient) for production devices.
 */
class MockWellnessRepository : WellnessRepository {
    private val _metrics = MutableStateFlow(DailyMetrics())
    override val metrics: Flow<DailyMetrics> = _metrics.asStateFlow()

    override fun adjustHydration(deltaMl: Int) {
        _metrics.update { it.adjustHydration(deltaMl) }
    }

    override fun heartRateSamples(): Flow<Int> = flow {
        var step = 0
        while (true) {
            val wave = (sin(step * 0.65) * 9.0).toInt()
            val sample = (72 + wave).coerceIn(58, 92)
            _metrics.update { it.recordHeartRate(sample) }
            emit(sample)
            step++
            delay(2000L)
        }
    }
}
