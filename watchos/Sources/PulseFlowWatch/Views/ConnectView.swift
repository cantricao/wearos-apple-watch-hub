import SwiftUI

struct ConnectView: View {
    @ObservedObject var viewModel: PulseFlowViewModel

    var body: some View {
        List {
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

                Button(viewModel.bleState.isScanning ? "Stop Scan" : "Scan BLE (0x180D)") {
                    viewModel.toggleBleScan()
                }
                .buttonStyle(.bordered)
            }
        }
        .navigationTitle("Connect")
        .containerBackground(PulseTheme.hydration.opacity(0.18).gradient, for: .navigation)
    }
}
