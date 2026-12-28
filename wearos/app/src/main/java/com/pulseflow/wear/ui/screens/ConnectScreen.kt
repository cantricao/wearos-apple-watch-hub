package com.pulseflow.wear.ui.screens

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
import com.pulseflow.wear.model.SyncStatus
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun ConnectScreen(
    syncStatus: SyncStatus,
    authState: AuthSessionState,
    supportsWatchFacePush: Boolean,
    onSyncNow: () -> Unit,
    onRefreshNodes: () -> Unit,
    onSignIn: () -> Unit,
    onSignOut: () -> Unit
) {
    val listState = rememberTransformingLazyColumnState()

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
                        text = "Phone & Account",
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
                            text = "Watch Face Push",
                            style = MaterialTheme.typography.titleSmall,
                            color = PulseColors.OnSurface
                        )
                        Text(
                            text = if (supportsWatchFacePush) {
                                "Available (Wear OS 6+)"
                            } else {
                                "Requires Wear OS 6+ (API 36)"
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
