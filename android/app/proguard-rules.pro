# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep your model classes
-keep class com.kpro.nyota.models.** { *; }

# Facebook SDK
-keep class com.facebook.** { *; }

# Google Sign-In
-keep class com.google.android.gms.** { *; }

# Keep methods that are accessed via reflection or native methods
-keepclassmembers class * {
    native <methods>;
}
# ✅ PERFORMANCE: Enhanced ProGuard optimizations
-keepattributes Signature
-keepattributes *Annotation*

# Firebase and Google Services optimizations
-keep class com.google.firebase.** { *; }

# Gson optimizations for JSON parsing
-keep class com.google.gson.** { *; }

# GetX optimizations
-keep class get.** { *; }

# Remove debug logging in release builds for better performance
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int i(...);
    public static int w(...);
    public static int d(...);
    public static int e(...);
}

# General optimizations
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-optimizationpasses 3
-allowaccessmodification

# Keep enum classes
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

-ignorewarnings
-keep class * {
  public private *;
 }