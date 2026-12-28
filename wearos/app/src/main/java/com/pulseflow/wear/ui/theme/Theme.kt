package com.pulseflow.wear.ui.theme

import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.wear.compose.material3.ColorScheme
import androidx.wear.compose.material3.MaterialTheme

object PulseColors {
    val Background = Color(0xFF000000)
    val Surface = Color(0xFF14181F)
    val SurfaceVariant = Color(0xFF1F2631)
    val Steps = Color(0xFF2DD4BF)      // Teal 400
    val Calories = Color(0xFFFB923C)   // Orange 400
    val Hydration = Color(0xFF38BDF8)  // Sky 400
    val HeartRate = Color(0xFFFB7185)  // Rose 400
    val Breath = Color(0xFFA78BFA)     // Violet 400
    val OnSurface = Color(0xFFF8FAFC)
    val OnSurfaceMuted = Color(0xFF94A3B8)
}

private val PulseColorScheme = ColorScheme(
    primary = PulseColors.Steps,
    primaryDim = Color(0xFF14B8A6),
    onPrimary = Color(0xFF042F2E),
    primaryContainer = Color(0xFF134E4A),
    onPrimaryContainer = Color(0xFFCCFBF1),
    secondary = PulseColors.Hydration,
    secondaryDim = Color(0xFF0EA5E9),
    onSecondary = Color(0xFF082F49),
    secondaryContainer = Color(0xFF0C4A6E),
    onSecondaryContainer = Color(0xFFE0F2FE),
    tertiary = PulseColors.HeartRate,
    tertiaryDim = Color(0xFFF43F5E),
    onTertiary = Color(0xFF4C0519),
    tertiaryContainer = Color(0xFF881337),
    onTertiaryContainer = Color(0xFFFFE4E6),
    background = PulseColors.Background,
    onBackground = PulseColors.OnSurface,
    surfaceContainerLow = Color(0xFF0E1217),
    surfaceContainer = PulseColors.Surface,
    surfaceContainerHigh = PulseColors.SurfaceVariant,
    onSurface = PulseColors.OnSurface,
    onSurfaceVariant = PulseColors.OnSurfaceMuted,
    outline = Color(0xFF334155),
    outlineVariant = Color(0xFF1E293B),
    error = Color(0xFFF87171),
    onError = Color(0xFF450A0A)
)

@Composable
fun PulseFlowTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = PulseColorScheme,
        content = content
    )
}
