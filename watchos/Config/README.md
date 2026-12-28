# Enabling App Groups & HealthKit for Signed Device Builds

Unsigned CI builds use `CODE_SIGNING_ALLOWED=NO`, so entitlement files are intentionally shipped as `.example` templates and `PulseAppGroup.defaults` falls back cleanly to `UserDefaults.standard`.

To enable shared Watch ↔ WidgetKit storage and live HealthKit on physical devices:

1. Copy `PulseFlow.entitlements.example` to your target entitlements file in Xcode (`Signing & Capabilities`).
2. Enable **App Groups** with identifier `group.com.pulseflow.shared` on:
   - `PulseFlowWatch`
   - `PulseFlowWidgets`
   - `PulseFlowiOS`
3. Enable **HealthKit** on `PulseFlowWatch` and `PulseFlowiOS`.
4. `PulseAppGroup.defaults` will automatically switch from `UserDefaults.standard` to the shared `group.com.pulseflow.shared` container without code changes.
