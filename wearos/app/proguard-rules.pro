# Keep rules for PulseFlow Wear OS release builds.
-keepattributes *Annotation*
-keepclassmembers class * {
    @androidx.annotation.Keep <methods>;
}
