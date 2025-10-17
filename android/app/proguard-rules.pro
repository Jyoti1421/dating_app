# Keep Flutter and plugin classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep MainActivity
-keep class com.example.dating_app.MainActivity { *; }

# Keep all @Keep annotated classes
-keep @androidx.annotation.Keep class * { *; }

# Ignore warnings for Kotlin/AndroidX
-dontwarn kotlin.**  

-dontwarn androidx.**
-dontwarn io.flutter.**
