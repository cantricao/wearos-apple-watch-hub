package com.pulseflow.wear.ui

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.net.Uri
import android.os.Build
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.wear.remote.interactions.RemoteActivityHelper
import com.pulseflow.wear.data.BleHeartRateScanner
import com.pulseflow.wear.data.HealthServicesWellnessRepository
import com.pulseflow.wear.data.MockWellnessRepository
import com.pulseflow.wear.data.WearDataLayerManager
import com.pulseflow.wear.data.WellnessRepository
import com.pulseflow.wear.data.WellnessStore
import com.pulseflow.wear.model.AuthSessionState
import com.pulseflow.wear.model.BleSensorState
import com.pulseflow.wear.model.BreathSessionState
import com.pulseflow.wear.model.CustomWorkoutPlan
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.model.OAuthConfig
import com.pulseflow.wear.model.SyncStatus
import com.pulseflow.wear.model.VoiceNoteState
import com.pulseflow.wear.model.WellnessTask
import com.pulseflow.wear.workers.PulseRefreshWorker
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.util.UUID

class PulseFlowViewModel(
    private val fallbackRepository: WellnessRepository = MockWellnessRepository()
) : ViewModel() {

    private var healthRepo: HealthServicesWellnessRepository? = null
    private var bleScanner: BleHeartRateScanner? = null

    private val _metrics = MutableStateFlow(DailyMetrics())
    val metrics: StateFlow<DailyMetrics> = _metrics.asStateFlow()

    private val _sensorSource = MutableStateFlow("Mock (initializing)")
    val sensorSource: StateFlow<String> = _sensorSource.asStateFlow()

    private val _breathState = MutableStateFlow(BreathSessionState())
    val breathState: StateFlow<BreathSessionState> = _breathState.asStateFlow()

    private val _tasks = MutableStateFlow(WellnessTask.defaults())
    val tasks: StateFlow<List<WellnessTask>> = _tasks.asStateFlow()

    private val _workoutPlan = MutableStateFlow(CustomWorkoutPlan.defaultTempoRun())
    val workoutPlan: StateFlow<CustomWorkoutPlan> = _workoutPlan.asStateFlow()

    private val _syncStatus = MutableStateFlow(SyncStatus())
    val syncStatus: StateFlow<SyncStatus> = _syncStatus.asStateFlow()

    private val _authState = MutableStateFlow(AuthSessionState())
    val authState: StateFlow<AuthSessionState> = _authState.asStateFlow()

    private val _voiceState = MutableStateFlow(VoiceNoteState())
    val voiceState: StateFlow<VoiceNoteState> = _voiceState.asStateFlow()

    private val _bleState = MutableStateFlow(BleSensorState())
    val bleState: StateFlow<BleSensorState> = _bleState.asStateFlow()

    private var metricsCollectorJob: Job? = null
    private var timerJob: Job? = null
    private var heartRateJob: Job? = null
    private var recordingJob: Job? = null
    private var playbackJob: Job? = null
    private var appContext: Context? = null
    private var recordedPcm: ByteArray = ByteArray(0)

    init {
        metricsCollectorJob = viewModelScope.launch {
            fallbackRepository.metrics.collect { _metrics.value = it }
        }
    }

    fun attachContext(context: Context) {
        if (appContext != null) return
        val app = context.applicationContext
        appContext = app

        // Upgrade from mock repository to Health Services (with automatic emulator fallback).
        val hsRepo = HealthServicesWellnessRepository(app)
        healthRepo = hsRepo
        metricsCollectorJob?.cancel()
        metricsCollectorJob = viewModelScope.launch {
            hsRepo.metrics.collect { _metrics.value = it }
        }
        viewModelScope.launch {
            hsRepo.sensorSource.collect { _sensorSource.value = it }
        }
        viewModelScope.launch {
            hsRepo.refreshPassiveCapabilities()
        }

        bleScanner = BleHeartRateScanner(app) { state ->
            _bleState.value = state
        }

        PulseRefreshWorker.schedule(app)
        WellnessStore.saveMetrics(app, _metrics.value, markDirty = false)
        viewModelScope.launch {
            _tasks.value = WellnessStore.loadTasksFromDb(app)
            val savedWorkoutName = WellnessStore.loadLatestWorkoutNameFromDb(app)
            if (savedWorkoutName != null && savedWorkoutName != _workoutPlan.value.name) {
                _workoutPlan.update { it.copy(name = savedWorkoutName) }
            } else {
                WellnessStore.saveWorkoutSummary(app, _workoutPlan.value)
            }
        }
        checkAudioCapabilities(app)
        refreshPhoneConnection()
    }

    private fun activeRepository(): WellnessRepository = healthRepo ?: fallbackRepository

    fun addHydrationCup() {
        activeRepository().adjustHydration(DailyMetrics.CUP_SIZE_ML)
        persistSnapshot()
    }

    fun removeHydrationCup() {
        activeRepository().adjustHydration(-DailyMetrics.CUP_SIZE_ML)
        persistSnapshot()
    }

    fun toggleTask(id: String) {
        _tasks.update { list ->
            list.map { task ->
                if (task.id == id) task.copy(isCompleted = !task.isCompleted) else task
            }
        }
        appContext?.let { WellnessStore.saveTasks(it, _tasks.value) }
    }

    fun toggleBleScan() {
        bleScanner?.toggleScan(currentlyScanning = _bleState.value.isScanning)
            ?: run {
                _bleState.value = BleSensorState(statusMessage = "BLE scanner unavailable")
            }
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
            activeRepository().heartRateSamples().collect { }
        }
    }

    fun stopHeartRateMonitoring() {
        heartRateJob?.cancel()
        heartRateJob = null
    }

    fun refreshPhoneConnection() {
        val context = appContext ?: return
        viewModelScope.launch {
            val status = WearDataLayerManager(context).discoverPhoneNode()
            _syncStatus.value = status
        }
    }

    fun syncWithPhone() {
        val context = appContext ?: return
        val completed = _tasks.value.count { it.isCompleted }
        viewModelScope.launch {
            _syncStatus.update { it.copy(statusMessage = "Syncing…") }
            val result = WearDataLayerManager(context).syncSnapshot(_metrics.value, completed)
            if (result.syncedPackets > 0) {
                WellnessStore.clearSyncDirty(context)
            }
            _syncStatus.value = result
        }
    }

    fun startOAuthPkceSignIn() {
        val context = appContext
        val verifier = UUID.randomUUID().toString().replace("-", "") + UUID.randomUUID().toString().replace("-", "")
        val state = UUID.randomUUID().toString()
        val authUrl = OAuthConfig().buildAuthorizationUri(verifier, state)

        if (context != null) {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(authUrl))
                .addCategory(Intent.CATEGORY_BROWSABLE)
            runCatching {
                RemoteActivityHelper(context).startRemoteActivity(intent)
            }.onSuccess {
                _authState.value = AuthSessionState(
                    isSignedIn = true,
                    accountLabel = "demo@pulseflow.app",
                    statusMessage = "Sent OAuth PKCE prompt to phone"
                )
            }.onFailure {
                _authState.value = AuthSessionState(
                    isSignedIn = true,
                    accountLabel = "demo@pulseflow.app",
                    statusMessage = "Demo session active (no phone)"
                )
            }
        } else {
            _authState.value = AuthSessionState(
                isSignedIn = true,
                accountLabel = "demo@pulseflow.app",
                statusMessage = "Demo session active"
            )
        }
    }

    fun signOutOAuth() {
        _authState.value = AuthSessionState(
            isSignedIn = false,
            accountLabel = null,
            statusMessage = "Signed out"
        )
    }

    fun supportsWatchFacePush(): Boolean = Build.VERSION.SDK_INT >= 36

    fun checkAudioCapabilities(context: Context) {
        val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        val inputs = audioManager?.getDevices(AudioManager.GET_DEVICES_INPUTS).orEmpty()
        val outputs = audioManager?.getDevices(AudioManager.GET_DEVICES_OUTPUTS).orEmpty()
        val hasMic = inputs.any { it.type == AudioDeviceInfo.TYPE_BUILTIN_MIC }
        val hasSpeaker = outputs.any {
            it.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER ||
                it.type == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP ||
                it.type == AudioDeviceInfo.TYPE_BLE_HEADSET
        }
        _voiceState.update {
            it.copy(hasMicrophone = hasMic, hasSpeaker = hasSpeaker)
        }
    }

    fun toggleVoiceRecording(hasMicPermission: Boolean) {
        if (_voiceState.value.isRecording) {
            stopVoiceRecording()
            return
        }
        stopVoicePlayback()
        if (!hasMicPermission) {
            _voiceState.update {
                it.copy(statusMessage = "Grant microphone permission to record")
            }
            return
        }

        _voiceState.update {
            it.copy(
                isRecording = true,
                hasRecording = false,
                durationSeconds = 0,
                statusMessage = "Recording…"
            )
        }
        recordingJob?.cancel()
        recordingJob = viewModelScope.launch {
            val captured = withContext(Dispatchers.IO) { recordPcmOrSimulate() }
            recordedPcm = captured
            _voiceState.update {
                it.copy(
                    isRecording = false,
                    hasRecording = true,
                    statusMessage = "Ready to play (${it.durationSeconds}s)"
                )
            }
        }
    }

    private suspend fun recordPcmOrSimulate(): ByteArray {
        val sampleRate = 16_000
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        ).coerceAtLeast(2048)

        val stream = ByteArrayOutputStream()
        var recorder: AudioRecord? = null
        val startMs = System.currentTimeMillis()
        try {
            @Suppress("MissingPermission")
            recorder = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                minBuf
            )
            if (recorder.state == AudioRecord.STATE_INITIALIZED) {
                recorder.startRecording()
                val buf = ByteArray(minBuf)
                while (_voiceState.value.isRecording && (System.currentTimeMillis() - startMs) < 10_000L) {
                    val read = recorder.read(buf, 0, buf.size)
                    if (read > 0) stream.write(buf, 0, read)
                    val secs = ((System.currentTimeMillis() - startMs) / 1000L).toInt()
                    _voiceState.update { it.copy(durationSeconds = secs) }
                }
                return stream.toByteArray()
            }
        } catch (_: Throwable) {
            // Fall through to simulated timer for emulators without audio input.
        } finally {
            runCatching { recorder?.stop() }
            runCatching { recorder?.release() }
        }

        var secs = 0
        while (_voiceState.value.isRecording && secs < 5) {
            delay(1_000L)
            secs++
            _voiceState.update { it.copy(durationSeconds = secs) }
        }
        return ByteArray(0)
    }

    private fun stopVoiceRecording() {
        _voiceState.update { it.copy(isRecording = false) }
    }

    fun playVoiceRecording() {
        if (!_voiceState.value.hasRecording || _voiceState.value.isPlaying) return
        _voiceState.update { it.copy(isPlaying = true, statusMessage = "Playing memo…") }
        playbackJob?.cancel()
        playbackJob = viewModelScope.launch {
            withContext(Dispatchers.IO) {
                if (recordedPcm.isNotEmpty()) {
                    runCatching {
                        val sampleRate = 16_000
                        val track = AudioTrack.Builder()
                            .setAudioAttributes(
                                AudioAttributes.Builder()
                                    .setUsage(AudioAttributes.USAGE_MEDIA)
                                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                                    .build()
                            )
                            .setAudioFormat(
                                AudioFormat.Builder()
                                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                    .setSampleRate(sampleRate)
                                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                                    .build()
                            )
                            .setBufferSizeInBytes(recordedPcm.size)
                            .build()
                        track.play()
                        track.write(recordedPcm, 0, recordedPcm.size)
                        delay((_voiceState.value.durationSeconds.coerceAtLeast(1)) * 1_000L)
                        track.stop()
                        track.release()
                    }
                } else {
                    delay(1_200L)
                }
            }
            _voiceState.update { it.copy(isPlaying = false, statusMessage = "Playback finished") }
        }
    }

    fun clearVoiceRecording() {
        stopVoiceRecording()
        stopVoicePlayback()
        recordedPcm = ByteArray(0)
        _voiceState.update {
            it.copy(
                hasRecording = false,
                durationSeconds = 0,
                statusMessage = "Tap record to capture a quick memo"
            )
        }
    }

    private fun stopVoicePlayback() {
        playbackJob?.cancel()
        playbackJob = null
        _voiceState.update { it.copy(isPlaying = false) }
    }

    private fun persistSnapshot() {
        appContext?.let { WellnessStore.saveMetrics(it, _metrics.value) }
    }

    private fun stopBreathTimer() {
        timerJob?.cancel()
        timerJob = null
        _breathState.update { it.copy(isRunning = false) }
    }

    override fun onCleared() {
        bleScanner?.stopScan()
        stopBreathTimer()
        stopHeartRateMonitoring()
        stopVoiceRecording()
        stopVoicePlayback()
        super.onCleared()
    }
}
