package com.pulseflow.phone

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val oauthCallbackCode = extractOAuthCode(intent)
        val client = PhoneDataLayerClient(applicationContext)

        setContent {
            MaterialTheme(
                colorScheme = darkColorScheme(
                    primary = Color(0xFF2DD4BF),
                    secondary = Color(0xFF38BDF8),
                    tertiary = Color(0xFFFB923C),
                    background = Color(0xFF090D12),
                    surface = Color(0xFF14181F)
                )
            ) {
                PhoneCompanionApp(client = client, initialOAuthCode = oauthCallbackCode)
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    private fun extractOAuthCode(intent: Intent?): String? =
        intent?.data?.getQueryParameter("code")
}

@Composable
private fun PhoneCompanionApp(
    client: PhoneDataLayerClient,
    initialOAuthCode: String?
) {
    val scope = rememberCoroutineScope()
    var tab by remember { mutableIntStateOf(0) }
    var statusLog by remember { mutableStateOf("Ready to connect with Wear OS watch") }
    var watchNodes by remember { mutableStateOf<List<String>>(emptyList()) }
    var hydrationMl by remember { mutableFloatStateOf(1250f) }
    var workoutName by remember { mutableStateOf("Tempo Intervals") }
    var workMinutes by remember { mutableFloatStateOf(12f) }
    var recoveryMinutes by remember { mutableFloatStateOf(3f) }
    var oauthStatus by remember {
        mutableStateOf(
            if (initialOAuthCode != null) "Callback code received" else "Not signed in"
        )
    }

    Scaffold(
        bottomBar = {
            NavigationBar {
                NavigationBarItem(
                    selected = tab == 0,
                    onClick = { tab = 0 },
                    icon = { Text("Sync") },
                    label = { Text("Watch") }
                )
                NavigationBarItem(
                    selected = tab == 1,
                    onClick = { tab = 1 },
                    icon = { Text("Run") },
                    label = { Text("Workouts") }
                )
                NavigationBarItem(
                    selected = tab == 2,
                    onClick = { tab = 2 },
                    icon = { Text("Auth") },
                    label = { Text("OAuth") }
                )
            }
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(
                text = "PulseFlow Companion",
                style = MaterialTheme.typography.headlineSmall,
                fontWeight = FontWeight.Bold
            )

            when (tab) {
                0 -> {
                    Card(modifier = Modifier.fillMaxWidth()) {
                        Column(modifier = Modifier.padding(16.dp)) {
                            Text("Connected watches: ${if (watchNodes.isEmpty()) "None" else watchNodes.joinToString()}")
                            Spacer(modifier = Modifier.height(6.dp))
                            Text(statusLog, style = MaterialTheme.typography.bodySmall)
                        }
                    }
                    OutlinedButton(
                        onClick = {
                            scope.launch {
                                watchNodes = client.connectedWatchNames()
                                statusLog = "Found ${watchNodes.size} watch node(s)"
                            }
                        },
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text("Refresh Watch Nodes")
                    }
                    Text("Push Hydration Snapshot: ${hydrationMl.toInt()} ml")
                    Slider(
                        value = hydrationMl,
                        onValueChange = { hydrationMl = it },
                        valueRange = 0f..4000f
                    )
                    Button(
                        onClick = {
                            scope.launch {
                                statusLog = client.pushHydrationGoal(hydrationMl.toInt())
                            }
                        },
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text("Push to Watch")
                    }
                }

                1 -> {
                    OutlinedTextField(
                        value = workoutName,
                        onValueChange = { workoutName = it },
                        label = { Text("Workout Name") },
                        modifier = Modifier.fillMaxWidth()
                    )
                    Text("Interval Work: ${workMinutes.toInt()} min")
                    Slider(value = workMinutes, onValueChange = { workMinutes = it }, valueRange = 2f..30f)
                    Text("Recovery: ${recoveryMinutes.toInt()} min")
                    Slider(value = recoveryMinutes, onValueChange = { recoveryMinutes = it }, valueRange = 1f..10f)
                    Button(
                        onClick = {
                            scope.launch {
                                statusLog = client.pushWorkoutPlan(
                                    name = workoutName,
                                    workMinutes = workMinutes.toInt(),
                                    recoveryMinutes = recoveryMinutes.toInt()
                                )
                            }
                        },
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text("Send Workout to Watch")
                    }
                    Text(statusLog, style = MaterialTheme.typography.bodySmall)
                }

                else -> {
                    Card(modifier = Modifier.fillMaxWidth()) {
                        Column(modifier = Modifier.padding(16.dp)) {
                            Text("OAuth 2.0 PKCE Handler")
                            Spacer(modifier = Modifier.height(6.dp))
                            Text(oauthStatus, style = MaterialTheme.typography.bodySmall)
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        Button(
                            onClick = {
                                scope.launch {
                                    oauthStatus = client.sendOAuthResult("demo@pulseflow.app")
                                }
                            }
                        ) {
                            Text("Complete Demo Sign-In")
                        }
                        OutlinedButton(onClick = { oauthStatus = "Signed out" }) {
                            Text("Sign Out")
                        }
                    }
                }
            }
        }
    }
}
