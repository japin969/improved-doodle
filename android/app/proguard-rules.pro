-keep class com.jaylircy.app.** { *; }
-keep class androidx.media3.** { *; }
-keep class com.google.common.util.concurrent.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter deferred components reference Google Play Core, which is optional at
# runtime; allow R8 to treat the missing Play Core classes as non-fatal.
-dontwarn com.google.android.play.core.**
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }
-keep class io.flutter.app.FlutterPlayStoreSplitApplication { *; }