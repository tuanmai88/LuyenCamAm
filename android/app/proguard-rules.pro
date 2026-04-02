# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Hive
-keep class com.eartrainer.** { *; }
-keep class * extends com.hive.** { *; }
-keepclassmembers class * {
    @com.hive.annotations.HiveField *;
    @com.hive.annotations.HiveType *;
}

# Keep Kotlin metadata
-keepattributes *Annotation*, InnerClasses, Signature, SourceFile, LineNumberTable
-dontwarn kotlin.**
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }

# Audio
-keep class com.eartrainer.app.AudioBridge { *; }
-keep class com.eartrainer.app.EarTrainerAccessibilityService { *; }
