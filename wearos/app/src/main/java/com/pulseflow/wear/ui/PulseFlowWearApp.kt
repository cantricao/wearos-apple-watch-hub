package com.pulseflow.wear.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.navigation.SwipeDismissableNavHost
import androidx.wear.compose.navigation.composable
import androidx.wear.compose.navigation.rememberSwipeDismissableNavController
import com.pulseflow.wear.ui.screens.BreathTimerScreen
import com.pulseflow.wear.ui.screens.ConnectScreen
import com.pulseflow.wear.ui.screens.DashboardScreen
import com.pulseflow.wear.ui.screens.HeartRateScreen
import com.pulseflow.wear.ui.screens.HydrationScreen
import com.pulseflow.wear.ui.screens.TasksScreen
import com.pulseflow.wear.ui.screens.VoiceNoteScreen
import com.pulseflow.wear.ui.screens.WorkoutPlanScreen

object WearRoutes {
    const val DASHBOARD = "dashboard"
    const val HYDRATION = "hydration"
    const val BREATH = "breath"
    const val HEART_RATE = "heart_rate"
    const val TASKS = "tasks"
    const val WORKOUT = "workout"
    const val VOICE_NOTE = "voice_note"
    const val CONNECT = "connect"
}

@Composable
fun PulseFlowWearApp(viewModel: PulseFlowViewModel = viewModel()) {
    val context = LocalContext.current
    LaunchedEffect(context) {
        viewModel.attachContext(context)
    }

    val navController = rememberSwipeDismissableNavController()
    val metrics by viewModel.metrics.collectAsStateWithLifecycle()
    val sensorSource by viewModel.sensorSource.collectAsStateWithLifecycle()
    val breathState by viewModel.breathState.collectAsStateWithLifecycle()
    val tasks by viewModel.tasks.collectAsStateWithLifecycle()
    val workoutPlan by viewModel.workoutPlan.collectAsStateWithLifecycle()
    val syncStatus by viewModel.syncStatus.collectAsStateWithLifecycle()
    val authState by viewModel.authState.collectAsStateWithLifecycle()
    val voiceState by viewModel.voiceState.collectAsStateWithLifecycle()
    val bleState by viewModel.bleState.collectAsStateWithLifecycle()

    AppScaffold {
        SwipeDismissableNavHost(
            navController = navController,
            startDestination = WearRoutes.DASHBOARD
        ) {
            composable(WearRoutes.DASHBOARD) {
                DashboardScreen(
                    metrics = metrics,
                    completedTasks = tasks.count { it.isCompleted },
                    totalTasks = tasks.size,
                    workoutName = workoutPlan.name,
                    syncLabel = if (syncStatus.isPhoneConnected) "Connected" else "Standalone",
                    onOpenHydration = { navController.navigate(WearRoutes.HYDRATION) },
                    onOpenBreath = { navController.navigate(WearRoutes.BREATH) },
                    onOpenHeartRate = { navController.navigate(WearRoutes.HEART_RATE) },
                    onOpenTasks = { navController.navigate(WearRoutes.TASKS) },
                    onOpenWorkout = { navController.navigate(WearRoutes.WORKOUT) },
                    onOpenVoiceNote = { navController.navigate(WearRoutes.VOICE_NOTE) },
                    onOpenConnect = { navController.navigate(WearRoutes.CONNECT) }
                )
            }
            composable(WearRoutes.HYDRATION) {
                HydrationScreen(
                    metrics = metrics,
                    onAddCup = viewModel::addHydrationCup,
                    onRemoveCup = viewModel::removeHydrationCup
                )
            }
            composable(WearRoutes.BREATH) {
                BreathTimerScreen(
                    state = breathState,
                    onToggle = viewModel::toggleBreathTimer,
                    onReset = viewModel::resetBreathTimer,
                    onSelectDuration = viewModel::selectBreathDuration
                )
            }
            composable(WearRoutes.HEART_RATE) {
                HeartRateScreen(
                    metrics = metrics,
                    sensorSource = sensorSource,
                    onStartMonitoring = viewModel::startHeartRateMonitoring,
                    onStopMonitoring = viewModel::stopHeartRateMonitoring
                )
            }
            composable(WearRoutes.TASKS) {
                TasksScreen(
                    tasks = tasks,
                    weeklyScores = metrics.weeklyTaskScores,
                    onToggleTask = viewModel::toggleTask
                )
            }
            composable(WearRoutes.WORKOUT) {
                WorkoutPlanScreen(plan = workoutPlan)
            }
            composable(WearRoutes.VOICE_NOTE) {
                VoiceNoteScreen(
                    state = voiceState,
                    onToggleRecord = viewModel::toggleVoiceRecording,
                    onPlay = viewModel::playVoiceRecording,
                    onClear = viewModel::clearVoiceRecording
                )
            }
            composable(WearRoutes.CONNECT) {
                ConnectScreen(
                    syncStatus = syncStatus,
                    authState = authState,
                    bleState = bleState,
                    supportsWatchFacePush = viewModel.supportsWatchFacePush(),
                    onSyncNow = viewModel::syncWithPhone,
                    onRefreshNodes = viewModel::refreshPhoneConnection,
                    onToggleBleScan = viewModel::toggleBleScan,
                    onSignIn = viewModel::startOAuthPkceSignIn,
                    onSignOut = viewModel::signOutOAuth
                )
            }
        }
    }
}
