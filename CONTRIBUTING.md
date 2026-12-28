# Contributing

Contributions that improve either the Wear OS or Apple Watch sample apps — or strengthen feature parity and documentation — are welcome!

## Guidelines

1. **Keep feature parity**: When adding a metric, screen, or behavior on one platform, implement the equivalent (or open an issue noting the gap) on the other.
2. **Use idiomatic platform patterns**: Prefer Wear Compose Material 3 on Wear OS and native SwiftUI / WatchKit APIs on watchOS rather than awkward cross-platform abstractions.
3. **Test domain logic**: Add or update unit tests in `wearos/app/src/test/` and `watchos/Tests/PulseFlowCoreTests/` whenever modifying models or calculations.
4. **Keep dependencies minimal**: Avoid adding heavy third-party libraries unless necessary.
5. **Verify before opening a PR**:
   - Wear OS: `cd wearos && ./gradlew testDebugUnitTest assembleDebug`
   - watchOS core: `cd watchos && swift test`
   - watchOS app (macOS): `cd watchos && xcodegen generate && xcodebuild ...`
