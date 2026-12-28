package com.pulseflow.wear

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import com.pulseflow.wear.ui.PulseFlowWearApp
import com.pulseflow.wear.ui.theme.PulseFlowTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen()
        super.onCreate(savedInstanceState)
        setContent {
            PulseFlowTheme {
                PulseFlowWearApp()
            }
        }
    }
}
