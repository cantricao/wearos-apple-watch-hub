package com.pulseflow.wear.ui.screens

import android.Manifest
import android.content.pm.PackageManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.FilledTonalButton
import androidx.wear.compose.material3.Icon
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.R
import com.pulseflow.wear.model.VoiceNoteState
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun VoiceNoteScreen(
    state: VoiceNoteState,
    onToggleRecord: (Boolean) -> Unit,
    onPlay: () -> Unit,
    onClear: () -> Unit
) {
    val context = LocalContext.current
    var hasMicPermission by remember {
        mutableStateOf(
            ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) ==
                PackageManager.PERMISSION_GRANTED
        )
    }

    val permissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { granted ->
        hasMicPermission = granted
        onToggleRecord(granted)
    }

    ScreenScaffold(timeText = { TimeText() }) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 16.dp, vertical = 24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_mic),
                contentDescription = "Voice Note",
                tint = if (state.isRecording) PulseColors.HeartRate else PulseColors.Steps,
                modifier = Modifier.size(28.dp)
            )
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = if (state.isRecording) "${state.durationSeconds}s" else "Voice Note",
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = PulseColors.OnSurface
            )
            Text(
                text = state.statusMessage,
                style = MaterialTheme.typography.labelSmall,
                color = PulseColors.OnSurfaceMuted,
                textAlign = TextAlign.Center
            )
            Spacer(modifier = Modifier.height(10.dp))

            Button(
                onClick = {
                    if (state.isRecording || hasMicPermission) {
                        onToggleRecord(hasMicPermission)
                    } else {
                        permissionLauncher.launch(Manifest.permission.RECORD_AUDIO)
                    }
                },
                colors = ButtonDefaults.buttonColors(
                    containerColor = if (state.isRecording) PulseColors.HeartRate else PulseColors.Steps,
                    contentColor = PulseColors.Background
                )
            ) {
                Text(
                    text = if (state.isRecording) "Stop" else "Record",
                    fontWeight = FontWeight.SemiBold
                )
            }

            if (state.hasRecording && !state.isRecording) {
                Spacer(modifier = Modifier.height(6.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    FilledTonalButton(
                        onClick = onPlay,
                        colors = ButtonDefaults.filledTonalButtonColors(containerColor = PulseColors.SurfaceVariant)
                    ) {
                        Text(text = if (state.isPlaying) "…" else "Play", color = PulseColors.OnSurface)
                    }
                    FilledTonalButton(
                        onClick = onClear,
                        colors = ButtonDefaults.filledTonalButtonColors(containerColor = PulseColors.SurfaceVariant)
                    ) {
                        Text(text = "Clear", color = PulseColors.OnSurfaceMuted)
                    }
                }
            }
        }
    }
}
