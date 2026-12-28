# Wear OS vs watchOS Architecture Comparison

This guide maps every pattern implemented in `PulseFlow` across Wear OS (Kotlin / Jetpack Compose Material 3) and Apple Watch (Swift / SwiftUI).

| Concept | Wear OS (`wearos/`) | Apple Watch (`watchos/`) |
| --- | --- | --- |
| **App Shell** | `AppScaffold` + `ScreenScaffold` | `WindowGroup` + `NavigationStack` |
| **Navigation** | `SwipeDismissableNavHost` (edge-swipe back) | `NavigationStack` + `NavigationLink` |
| **Scrollable List** | `TransformingLazyColumn` | `List` (curved optical scaling by system) |
| **Rotary / Crown** | `Modifier.onRotaryScrollEvent` + `focusRequester` | `.digitalCrownRotation($value, ...)` + `@FocusState` |
| **Haptics** | `LocalHapticFeedback.current.performHapticFeedback(...)` | `WKInterfaceDevice.current().play(...)` |
| **State Management** | `ViewModel` + `StateFlow` + `collectAsStateWithLifecycle` | `@MainActor ObservableObject` + `@Published` |
| **Async / Timers** | `viewModelScope.launch` + `delay(...)` | Swift Concurrency `Task` + `Task.sleep(for:)` |
| **Progress Rings** | `Canvas` `drawArc(...)` / `CircularProgressIndicator` | `Circle().trim(from:to:).stroke(...)` |
| **Standalone Flag** | `<meta-data android:name="com.google.android.wearable.standalone" android:value="true" />` | `WKApplication = true` & `WKWatchOnly = true` |
| **Production Sensors** | Wear OS Health Services (`MeasureClient`) | HealthKit (`HKHealthStore`, `HKLiveWorkoutBuilder`) |
| **Glanceable Surfaces** | Tiles (ProtoLayout) & Complications | WidgetKit Smart Stack & Complications |
| **Unit Testing** | JUnit 4 (`./gradlew testDebugUnitTest`) | XCTest (`swift test`) |

## Key Platform Ergonomic Differences

1. **Circular vs Rectangular Viewport**:
   - Wear OS watches are predominantly round (`ScreenScaffold` and `TransformingLazyColumn` keep top/bottom items clear of circular clipping).
   - Apple Watch displays are rounded rectangles with safe-area padding managed by SwiftUI `List` and `NavigationStack`.
2. **Back Gesture & Dismiss**:
   - Wear OS relies on `SwipeDismissableNavHost` so users swipe right from the left edge to pop screens.
   - watchOS provides system swipe-to-pop inside `NavigationStack` plus a top-left navigation chevron.
3. **Rotary Input Focus**:
   - Both platforms require explicit focus registration (`focusable()` + `FocusRequester` on Wear OS, `.focusable(true)` + `@FocusState` on watchOS) so hardware rotation targets the active view instead of a parent scroll container.
4. **Power & Sensor Lifecycle**:
   - Simulated heart-rate sampling starts when entering the Heart Rate screen and cancels on exit (`DisposableEffect` on Wear OS, `.onAppear` / `.onDisappear` on watchOS). Production apps should keep active workout sessions scoped tightly to preserve watch battery life.
