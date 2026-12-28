# Sample Feature Migration Audit (Active vs Deprecated)

This document records which features from the **9 `wear-os-samples` projects** and the **9 Apple `Watch` sample code projects** were ported into `PulseFlow` (`wearos/` and `watchos/`), and which legacy APIs were intentionally filtered out.

---

## Wear OS (`wearos-samples/wear-os-samples/` → `wearos/`)

| # | Sample Project | Decision | Active Feature Ported into `wearos/` | Filtered Out / Excluded |
| --- | --- | --- | --- | --- |
| 1 | `ComposeStarter` | **Ported** | Wear Compose Material 3 (`AppScaffold`, `ScreenScaffold`, `TransformingLazyColumn`, `TimeText`) | Legacy Wear Compose Material 2.5 |
| 2 | `Complications` | **Ported** | `PulseComplicationService` (`SuspendingComplicationDataSourceService`: `SHORT_TEXT` & `RANGED_VALUE`) | Legacy Kotlin/Canvas watch faces |
| 3 | `DataLayer` | **Ported** | `WearDataLayerManager` (`DataClient`, `MessageClient`, `CapabilityClient`) + `PulseWearableListenerService` | Horologist DataLayer wrapper |
| 4 | `WatchFaceFormat` | **Ported (Template)** | Declarative XML template in `wearos/watchface-wff/` with `ComplicationSlot` bound to PulseFlow | Imperative Kotlin watch face APIs |
| 5 | `WatchFacePush` | **Capability-gated** | Runtime API 36+ check in `ConnectScreen` (`Build.VERSION.SDK_INT >= 36`) | Hard compile dependency on Wear OS 6 (API 36) so API 30–35 builds stay compatible |
| 6 | `WearOAuth` | **Ported** | RFC 7636 PKCE `OAuthConfig` (`S256` challenge) + `RemoteActivityHelper` phone prompt in `ConnectScreen` | Hardcoded client secrets & legacy Sign-In APIs |
| 7 | `WearSpeakerSample` | **Ported** | `VoiceNoteScreen` with `AudioManager` capability detection, `RECORD_AUDIO` runtime permission, `AudioRecord`/`AudioTrack` + emulator fallback | Unchecked legacy `MediaRecorder` calls |
| 8 | `WearTilesKotlin` | **Ported** | `PulseHydrationTileService` using `androidx.wear.tiles:tiles` & `protolayout-material` | Deprecated `androidx.glance.wear.tiles.GlanceTileService` |
| 9 | `WearWidget` | **Deferred (Alpha)** | Documented Wear OS 7 migration path | Unstable alpha-only `Glance Wear` / `Remote Compose` dependencies |

---

## Apple Watch (`watchos-samples/` `Watch` category → `watchos/`)

| # | Sample Project | Decision | Active Feature Ported into `watchos/` | Filtered Out / Excluded |
| --- | --- | --- | --- | --- |
| 1 | `building-a-productivity-app-for-apple-watch` | **Ported** | `TasksView` daily habits checklist + **Swift Charts** (`BarMark`) weekly trend | Legacy `ClockKit` complications |
| 2 | `create-accessible-experiences-for-watchos` | **Ported** | VoiceOver labels, values, hints, and `.accessibilityAdjustableAction` on `HydrationView` & rings | Legacy `ClockKit` accessibility descriptors |
| 3 | `updating-your-app-and-widgets-for-watchos-10` | **Ported** | `.containerBackground` tinted gradients, watchOS 10+ navigation styling, and `PulseFlowWidgets` extension | Unrelated `BackyardBirds` assets & SwiftData schema |
| 4 | `transferring-data-with-watch-connectivity` | **Ported** | `WatchConnectivityManager` (`WCSessionDelegate` + `updateApplicationContext`) + `ConnectView` | Legacy `WKInterfaceController` Storyboards |
| 5 | `customizing-workouts-with-workoutkit` | **Ported (Model)** | `CustomWorkoutPlan` & `WorkoutInterval` models + `WorkoutPlanView` preview | iOS-only `WorkoutScheduler` authoring target |
| 6 | `displaying-essential-information-on-a-watch-face` | **Replaced** | `.accessoryCircular`, `.accessoryCorner`, `.accessoryRectangular`, `.accessoryInline` via **WidgetKit** | **Deprecated `ClockKit`** (`CLKComplicationDataSource`) & Storyboards |
| 7 | `creating-and-updating-a-complications-timeline` | **Replaced** | Projected hydration timeline (`projectedHydrationTimeline`) in `WidgetKit` `TimelineProvider` + `.backgroundTask(.appRefresh)` | **Deprecated `ClockKit`** (`CLKComplicationServer`) batch timelines |
| 8 | `providing-multiple-complications` | **Replaced** | `PulseFlowWidgetsBundle` exporting 2 distinct WidgetKit widgets (`HydrationComplicationWidget` + `DailyActivityComplicationWidget`) | **Deprecated `ClockKit`** (`CLKComplicationDescriptor`) |
| 9 | `interacting-with-bluetooth-peripherals-during-background-app-refresh` | **Ported** | `BluetoothSensorManager` (`CoreBluetooth` HR UUID `0x180D`) + SwiftUI `.backgroundTask(.appRefresh)` | **Deprecated `ClockKit`** reloads & legacy `WKRefreshBackgroundTask` |
