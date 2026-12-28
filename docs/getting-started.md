# Getting Started

## Prerequisites

### For Wear OS (`wearos/`)
- **Android Studio** (recent release with Wear OS emulator support)
- **JDK 17+** (JDK 17 or 21 recommended)
- **Android SDK Platform 35** & **Build-Tools 35.0.0**
- Optional: Wear OS Large Round / Small Round AVD (API 30+)

### For Apple Watch (`watchos/`)
- **macOS** with **Xcode 15+** and the **watchOS 10+ SDK / Simulator**
- **[XcodeGen](https://github.com/yonaskolb/XcodeGen)** (`brew install xcodegen`)
- Swift 5.9+ toolchain (also works on Linux to test `PulseFlowCore` via `swift test`)

---

## Running Wear OS

From the command line:

```bash
cd wearos
./gradlew testDebugUnitTest assembleDebug
```

The debug APK is generated at `wearos/app/build/outputs/apk/debug/app-debug.apk`.

To install on a running emulator or connected watch:

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

### Android Studio
1. Select **Open** and choose the `wearos/` folder.
2. Wait for Gradle sync to finish.
3. Select a Wear OS emulator and click **Run**.

---

## Running watchOS

### Unit Tests (`PulseFlowCore`)

```bash
cd watchos
swift test
```

### Building & Launching in Xcode (macOS)

```bash
cd watchos
xcodegen generate
open PulseFlowWatch.xcodeproj
```

1. Select the `PulseFlowWatch` scheme.
2. Choose an Apple Watch simulator (e.g. **Apple Watch Series 10** or **Ultra**).
3. Press **Cmd + R** to build and run.

> **App Icon**: `project.yml` intentionally omits `ASSETCATALOG_COMPILER_APPICON_NAME` so fresh clones build cleanly without placeholder PNG warnings. Add an `Assets.xcassets/AppIcon.appiconset` and reference it in `project.yml` before App Store submission.

---

## Swapping in Real Health Sensors

- **Wear OS**: Implement `WellnessRepository` using [Health Services on Wear OS](https://developer.android.com/health-and-fitness/guides/health-services) (`MeasureClient` for active heart rate and `PassiveMonitoringClient` for daily steps/calories). Add the `BODY_SENSORS` runtime permission flow.
- **watchOS**: Implement `WellnessRepository` using [HealthKit](https://developer.apple.com/documentation/healthkit) (`HKHealthStore`, `HKLiveWorkoutBuilder`, and `HKAnchoredObjectQuery`), add `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` to `Info.plist`, and enable the HealthKit capability in Xcode.
