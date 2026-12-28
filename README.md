# Wear OS & Apple Watch Hub (`PulseFlow`)

A cross-platform smartwatch sample project featuring **identical wellness app features** built natively on **Wear OS (Kotlin + Jetpack Compose Material 3)** and **Apple Watch (Swift + SwiftUI)**.

Use this repository as a side-by-side reference for smartwatch architecture, rotary/Digital Crown interactions, OLED-black UI design, haptics, unit testing, and CI automation.

---

## Features

Both native apps implement **PulseFlow**, a lightweight standalone wellness companion:

| Screen / Capability | Wear OS (`wearos/`) | Apple Watch (`watchos/`) |
| --- | --- | --- |
| **Today Dashboard** | Concentric `Canvas` activity rings inside `TransformingLazyColumn` | Concentric `Circle.trim` activity rings + watchOS 10 `.containerBackground` |
| **Hydration Tracker** | `CircularProgressIndicator` + `onRotaryScrollEvent` (`±250 ml`) + haptics | `Circle.trim` gauge + `.digitalCrownRotation` (`±250 ml`) + VoiceOver adjustable action |
| **Daily Habits & Chart** | `CheckboxButton` list + weekly bar chart (`TasksScreen`) | Checklist + **Swift Charts** `BarMark` trend (`TasksView`) |
| **Workout Plan** | Structured interval preview (`WorkoutPlanScreen`) | Structured interval preview matching WorkoutKit concepts (`WorkoutPlanView`) |
| **Breath Timer** | Animated breathing orb (`1m` / `3m` / `5m` presets, box cycle) | Animated breathing orb (`1m` / `3m` / `5m` presets, box cycle) |
| **Heart Rate Monitor** | Pulsing heart icon + simulated live BPM stream + 7-sample sparkline | Pulsing heart icon + simulated live BPM + `CoreBluetooth` (`0x180D`) scanner |
| **Voice Note** | `AudioRecord` / `AudioTrack` memo recorder with permission & fallback (`VoiceNoteScreen`) | — (WearSpeakerSample port) |
| **Watch Face Surfaces** | Active `ComplicationDataSourceService`, ProtoLayout `TileService`, declarative `watchface-wff/` XML | Modern **WidgetKit** `WidgetBundle` (2 widgets, 4 accessory families, timeline projection) |
| **Phone Sync & Auth** | `DataLayer` (`DataClient` / `MessageClient` / `CapabilityClient`) + OAuth 2.0 PKCE + API 36 Watch Face Push check | `WatchConnectivity` (`WCSessionDelegate`) + `.backgroundTask(.appRefresh)` |

> See [docs/feature-migration-audit.md](docs/feature-migration-audit.md) for the exact active-vs-deprecated filter applied to all 9 Wear OS samples and 9 Apple `Watch` samples.

> Both apps ship with an in-memory mock repository so they run immediately on emulators and simulators without physical sensors. Swap `MockWellnessRepository` for **Health Services** (Wear OS) or **HealthKit** (watchOS) on real hardware.

---

## Architecture

```mermaid
flowchart LR
    subgraph WearOS ["Wear OS (Kotlin + Compose M3)"]
        WM["WellnessModels.kt"] --> WR["WellnessRepository.kt"]
        WR --> WVM["PulseFlowViewModel"]
        WVM --> WUI["Dashboard / Hydration / Breath / HeartRate"]
    end

    subgraph WatchOS ["watchOS (Swift + SwiftUI)"]
        SM["WellnessModels.swift"] --> SR["WellnessRepository.swift"]
        SR --> SVM["PulseFlowViewModel"]
        SVM --> SUI["Dashboard / Hydration / Breath / HeartRate"]
    end
```

---

## Official Wear OS Repositories (`wearos-samples/`)

Active Wear OS sample and codelab repositories from `github.com/android` — both forked on GitHub and imported into [`wearos-samples/`](wearos-samples/README.md) with each project's Apache-2.0 `LICENSE` preserved:

| Directory | Fork | Upstream | Description |
| --- | --- | --- | --- |
| [`wearos-samples/wear-os-samples/`](wearos-samples/wear-os-samples/) | [cantricao/wear-os-samples](https://github.com/cantricao/wear-os-samples) | `android/wear-os-samples` | Multiple samples showing best practices in app, Tile, complication, and watch face development on Wear OS |
| [`wearos-samples/codelab-compose-for-wear-os/`](wearos-samples/codelab-compose-for-wear-os/) | [cantricao/codelab-compose-for-wear-os](https://github.com/cantricao/codelab-compose-for-wear-os) | `android/codelab-compose-for-wear-os` | Hands-on codelab for applying Jetpack Compose to Wear OS |
| [`wearos-samples/codelab-wear-tiles/`](wearos-samples/codelab-wear-tiles/) | [cantricao/codelab-wear-tiles](https://github.com/cantricao/codelab-wear-tiles) | `android/codelab-wear-tiles` | Hands-on codelab for building Wear OS Tiles |

## Official Apple watchOS Sample Code (`watchos-samples/`)

All **16** MIT-licensed Apple Developer sample code projects supporting watchOS are imported into [`watchos-samples/`](watchos-samples/README.md) with each project's original Apple Inc. `LICENSE.txt` preserved:

- **9 projects** from the official *Watch* category (including *Building a productivity app for Apple Watch*, *Updating your app and widgets for watchOS 10*, *Transferring data with Watch Connectivity*, *Customizing workouts with WorkoutKit*, and complication samples).
- **7 cross-platform projects** supporting watchOS (*WWDC26*, *Health*, *Location & MapKit*, *System*, *App services*).

---

## Repository Structure

```text
wearos-apple-watch-hub/
├── wearos/                      # Native PulseFlow Wear OS project (Kotlin + Compose M3 1.6.2)
│   ├── app/src/main/java/com/pulseflow/wear/
│   │   ├── data/                # WellnessRepository & MockWellnessRepository
│   │   ├── model/               # DailyMetrics, BreathSessionState, HeartRateZone
│   │   └── ui/                  # Theme, ViewModel, Navigation, 4 watch screens
│   └── app/src/test/            # JUnit unit tests for domain logic
├── wearos-samples/              # 3 official Android Wear OS repos (Apache-2.0)
├── watchos/                     # Native PulseFlow watchOS project (Swift + SwiftUI, watchOS 10+)
│   ├── Package.swift            # Cross-platform SwiftPM package for PulseFlowCore
│   ├── project.yml              # XcodeGen spec for generating PulseFlowWatch.xcodeproj
│   ├── Sources/PulseFlowCore/   # Pure Swift models & repository protocol
│   ├── Sources/PulseFlowWatch/  # SwiftUI app, theme, ViewModel, 4 watch views
│   └── Tests/PulseFlowCoreTests/# XCTest unit tests for domain logic
├── watchos-samples/             # 16 official Apple watchOS sample code projects (MIT)
├── docs/
│   ├── architecture-comparison.md
│   ├── design-tokens.md
│   └── getting-started.md
└── .github/workflows/
    ├── wearos-ci.yml            # Builds debug APK & runs JUnit tests on ubuntu-latest
    └── watchos-ci.yml           # Runs SwiftPM tests & xcodebuild on macos-latest
```

---

## Quick Start

### Wear OS (`wearos/`)

```bash
cd wearos
./gradlew testDebugUnitTest assembleDebug
```

Or open the `wearos/` directory in **Android Studio** and launch on a Wear OS emulator (API 30+).

### Apple Watch (`watchos/`)

Run the shared core logic tests anywhere Swift is installed:

```bash
cd watchos
swift test
```

Generate the Xcode project on macOS with [XcodeGen](https://github.com/yonaskolb/XcodeGen) and open it:

```bash
cd watchos
xcodegen generate
open PulseFlowWatch.xcodeproj
```

See [docs/getting-started.md](docs/getting-started.md) for detailed setup instructions.

---

## Documentation

- [Architecture Comparison (Wear OS vs watchOS)](docs/architecture-comparison.md)
- [Shared Design Tokens & Watch Ergonomics](docs/design-tokens.md)
- [Getting Started Guide](docs/getting-started.md)
- [Contributing Guide](CONTRIBUTING.md)

---

## License

Released under the [MIT License](LICENSE).
