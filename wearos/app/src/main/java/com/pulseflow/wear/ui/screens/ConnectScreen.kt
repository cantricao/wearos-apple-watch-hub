package com.pulseflow.wear.ui.screens

import android.Manifest
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.Card
import androidx.wear.compose.material3.CardDefaults
import androidx.wear.compose.material3.FilledTonalButton
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.model.AuthSessionState
import com.pulseflow.wear.model.BleSensorState
import com.pulseflow.wear.model.SyncStatus
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun ConnectScreen(
    syncStatus: SyncStatus,
    authState: AuthSessionState,
    bleState: BleSensorState,
    supportsWatchFacePush: Boolean,
    onSyncNow: () -> Unit,
    onRefreshNodes: () -> Unit,
    onToggleBleScan: () -> Unit,
    onSignIn: () -> Unit,
    onSignOut: () -> Unit
) {
    val listState = rememberTransformingLazyColumnState()
    val btPermissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestMultiplePermissions()
    ) { _ ->
        onToggleBleScan()
    }

    ScreenScaffold(
        scrollState = listState,
        timeText = { TimeText() }
    ) {
        TransformingLazyColumn(
            state = listState,
            contentPadding = PaddingValues(horizontal = 12.dp, vertical = 28.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier.fillMaxSize()
        ) {
            item {
                ListHeader {
                    Text(
                        text = "Phone & Sensors",
                        style = MaterialTheme.typography.titleSmall,
                        color = PulseColors.Hydration
                    )
                }
            }

            item {
                Card(
                    onClick = onRefreshNodes,
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PulseColors.Surface)
                ) {
                    Column {
                        Text(
                            text = if (syncStatus.isPhoneConnected) "DataLayer Connected" else "Standalone",
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.SemiBold,
                            color = PulseColors.OnSurface
                        )
                        Text(
                            text = syncStatus.statusMessage,
                            style = MaterialTheme.typography.bodySmall,
                            color = PulseColors.OnSurfaceMuted
                        )
                    }
                }
            }

            item {
                Button(
                    onClick = onSyncNow,
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = PulseColors.Hydration,
                        contentColor = PulseColors.Background
                    )
                ) {
                    Text(text = "Sync Snapshot", fontWeight = FontWeight.SemiBold)
                }
            }

            item {
                Card(
                    onClick = {},
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PulseColors.Surface)
                ) {
                    Column {
                        Text(
                            text = bleState.connectedDeviceName ?: "BLE Heart Sensor",
                            style = MaterialTheme.typography.titleSmall,
                            color = PulseColors.OnSurface
                        )
                        Text(
                            text = bleState.statusMessage,
                            style = MaterialTheme.typography.bodySmall,
                            color = PulseColors.OnSurfaceMuted
                        )
                    }
                }
            }

            item {
                FilledTonalButton(
                    onClick = {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !bleState.isScanning) {
                            btPermissionLauncher.launch(
                                arrayOf(
                                    Manifest.permission.BLUETOOTH_SCAN,
                                    Manifest.permission.BLUETOOTH_CONNECT
                                )
                            )
                        } else {
                            onToggleBleScan()
                        }
                    },
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.filledTonalButtonColors(containerColor = PulseColors.SurfaceVariant)
                ) {
                    Text(
                        text = if (bleState.isScanning) "Stop BLE Scan" else "Scan BLE (0x180D)",
                        color = PulseColors.OnSurface
                    )
                }
            }

            item {
                Card(
                    onClick = {},
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PulseColors.Surface)
                ) {
                    Column {
                        Text(
                            text = if (authState.isSignedIn) "OAuth Connected" else "OAuth 2.0 PKCE",
                            style = MaterialTheme.typography.titleSmall,
                            color = PulseColors.OnSurface
                        )
                        Text(
                            text = authState.accountLabel ?: authState.statusMessage,
                            style = MaterialTheme.typography.bodySmall,
                            color = PulseColors.OnSurfaceMuted
                        )
                    }
                }
            }

            item {
                FilledTonalButton(
                    onClick = { if (authState.isSignedIn) onSignOut() else onSignIn() },
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.filledTonalButtonColors(containerColor = PulseColors.SurfaceVariant)
                ) {
                    Text(
                        text = if (authState.isSignedIn) "Sign Out" else "Sign In via Phone",
                        color = PulseColors.OnSurface
                    )
                }
            }

            item {
                Card(
                    onClick = {},
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PulseColors.Surface)
                ) {
                    Column {
                        Text(
                            text = "Background & WFF",
                            style = MaterialTheme.typography.titleSmall,
                            color = PulseColors.OnSurface
                        )
                        Text(
                            text = if (supportsWatchFacePush) {
                                "WorkManager 60m (dirty) · Push OK"
                            } else {
                                "WorkManager 60m (dirty) · API 36+"
                            },
                            style = MaterialTheme.typography.bodySmall,
                            color = PulseColors.OnSurfaceMuted
                        )
                    }
                }
            }
        }
    }
}
