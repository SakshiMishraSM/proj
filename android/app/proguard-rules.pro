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
# Add this to your proguard-rules.pro file
-keepattributes Signature
-keepattributes *Annotation*



-ignorewarnings
-keep class * {
  public private *;
 }