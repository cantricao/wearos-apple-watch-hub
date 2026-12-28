import SwiftUI

struct ConnectView: View {
    @ObservedObject var viewModel: PulseFlowViewModel

    var body: some View {
        List {
            Section("Battery") {
                Toggle(isOn: $viewModel.oledTrueBlack) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("OLED True Black")
                            .font(.footnote.weight(.semibold))
                        Text("Turns off background pixels")
                            .font(.caption2)
                            .foregroundStyle(PulseTheme.textMuted)
                    }
                }
                .tint(PulseTheme.steps)
            }

            Section("WatchConnectivity") {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.syncStatus.isPhoneReachable ? "iPhone Reachable" : "Standalone")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(PulseTheme.textPrimary)
                    Text(viewModel.syncStatus.statusMessage)
                        .font(.caption2)
                        .foregroundStyle(PulseTheme.textMuted)
                }

                Button("Sync Snapshot") {
                    viewModel.syncWithPhone()
                }
                .buttonStyle(.borderedProminent)
                .tint(PulseTheme.hydration)
                .foregroundStyle(.black)
            }

            Section("OAuth 2.0 PKCE") {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.authState.isSignedIn ? "OAuth Connected" : "Not signed in")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(PulseTheme.textPrimary)
                    Text(viewModel.authState.accountLabel ?? viewModel.authState.statusMessage)
                        .font(.caption2)
                        .foregroundStyle(PulseTheme.textMuted)
                }

                Button(viewModel.authState.isSignedIn ? "Sign Out" : "Sign In via Phone") {
                    if viewModel.authState.isSignedIn {
                        viewModel.signOutOAuth()
                    } else {
                        viewModel.startOAuthPkceSignIn()
                    }
                }
                .buttonStyle(.bordered)
            }

            Section("BLE Heart Sensor") {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.bleState.connectedDeviceName ?? "No external sensor")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(PulseTheme.textPrimary)
                    Text(viewModel.bleState.statusMessage)
                        .font(.caption2)
                        .foregroundStyle(PulseTheme.textMuted)
                }

                Button(viewModel.bleState.isScanning ? "Stop Scan" : "Scan BLE (20s)") {
                    viewModel.toggleBleScan()
                }
                .buttonStyle(.bordered)
            }
        }
        .navigationTitle("Connect")
        .pulseContainerBackground(tint: PulseTheme.hydration, oledTrueBlack: viewModel.oledTrueBlack)
    }
}
