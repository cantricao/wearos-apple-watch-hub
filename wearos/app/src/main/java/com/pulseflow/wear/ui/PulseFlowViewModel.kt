package com.pulseflow.wear.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.pulseflow.wear.data.MockWellnessRepository
import com.pulseflow.wear.data.WellnessRepository
import com.pulseflow.wear.model.BreathSessionState
import com.pulseflow.wear.model.DailyMetrics
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class PulseFlowViewModel(
    private val repository: WellnessRepository = MockWellnessRepository()
) : ViewModel() {

    val metrics: StateFlow<DailyMetrics> = repository.metrics.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5_000L),
        initialValue = DailyMetrics()
    )

    private val _breathState = MutableStateFlow(BreathSessionState())
    val breathState: StateFlow<BreathSessionState> = _breathState.asStateFlow()

    private var timerJob: Job? = null
    private var heartRateJob: Job? = null

    fun addHydrationCup() {
        repository.adjustHydration(DailyMetrics.CUP_SIZE_ML)
    }

    fun removeHydrationCup() {
        repository.adjustHydration(-DailyMetrics.CUP_SIZE_ML)
    }

    fun selectBreathDuration(minutes: Int) {
        stopBreathTimer()
        _breathState.value = BreathSessionState(durationMinutes = minutes)
    }

    fun toggleBreathTimer() {
        val current = _breathState.value
        if (current.isRunning) {
            stopBreathTimer()
            return
        }
        val starting = if (current.isCompleted) {
            current.copy(elapsedSeconds = 0, isRunning = true)
        } else {
            current.copy(isRunning = true)
        }
        _breathState.value = starting
        timerJob?.cancel()
        timerJob = viewModelScope.launch {
            while (_breathState.value.isRunning) {
                delay(1_000L)
                _breathState.update { it.tick() }
            }
        }
    }

    fun resetBreathTimer() {
        stopBreathTimer()
        _breathState.update { BreathSessionState(durationMinutes = it.durationMinutes) }
    }

    fun startHeartRateMonitoring() {
        if (heartRateJob?.isActive == true) return
        heartRateJob = viewModelScope.launch {
            repository.heartRateSamples().collect { }
        }
    }

    fun stopHeartRateMonitoring() {
        heartRateJob?.cancel()
        heartRateJob = null
    }

    private fun stopBreathTimer() {
        timerJob?.cancel()
        timerJob = null
        _breathState.update { it.copy(isRunning = false) }
    }

    override fun onCleared() {
        stopBreathTimer()
        stopHeartRateMonitoring()
        super.onCleared()
    }
}
