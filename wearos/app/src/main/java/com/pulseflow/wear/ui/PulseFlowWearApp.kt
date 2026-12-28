package com.pulseflow.wear.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.navigation.SwipeDismissableNavHost
import androidx.wear.compose.navigation.composable
import androidx.wear.compose.navigation.rememberSwipeDismissableNavController
import com.pulseflow.wear.ui.screens.BreathTimerScreen
import com.pulseflow.wear.ui.screens.DashboardScreen
import com.pulseflow.wear.ui.screens.HeartRateScreen
import com.pulseflow.wear.ui.screens.HydrationScreen

object WearRoutes {
    const val DASHBOARD = "dashboard"
    const val HYDRATION = "hydration"
    const val BREATH = "breath"
    const val HEART_RATE = "heart_rate"
}

@Composable
fun PulseFlowWearApp(viewModel: PulseFlowViewModel = viewModel()) {
    val navController = rememberSwipeDismissableNavController()
    val metrics by viewModel.metrics.collectAsStateWithLifecycle()
    val breathState by viewModel.breathState.collectAsStateWithLifecycle()

    AppScaffold {
        SwipeDismissableNavHost(
            navController = navController,
            startDestination = WearRoutes.DASHBOARD
        ) {
            composable(WearRoutes.DASHBOARD) {
                DashboardScreen(
                    metrics = metrics,
                    onOpenHydration = { navController.navigate(WearRoutes.HYDRATION) },
                    onOpenBreath = { navController.navigate(WearRoutes.BREATH) },
                    onOpenHeartRate = { navController.navigate(WearRoutes.HEART_RATE) }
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
                    onStartMonitoring = viewModel::startHeartRateMonitoring,
                    onStopMonitoring = viewModel::stopHeartRateMonitoring
                )
            }
        }
    }
}
