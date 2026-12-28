# PulseFlow Watch Face Format (WFF) Template

Declarative **Watch Face Format** XML watch face ported from `android/wear-os-samples/WatchFaceFormat`.

- **Why separate from `wearos/app/`?** Watch Face Format bundles contain **no executable Kotlin/Java code** — Google Play requires standalone WFF packages for Wear OS watch faces (replacing legacy Kotlin/Canvas watch faces).
- **Integration**: The circular `ComplicationSlot` (`RANGED_VALUE` / `SHORT_TEXT`) binds directly to `PulseComplicationService` from `PulseFlow` (`wearos/app/`).
- **Validation**: Validate with Google's `watchfaceformat` validator or import `res/raw/watchface.xml` into Watch Face Studio / Android Studio Watch Face Designer.
