# Flutter wrapper & plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# flutter_local_notifications / Gson
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }

# Firebase Messaging / Sentry
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keep class com.google.firebase.** { *; }
-keep class io.sentry.** { *; }
-dontwarn io.sentry.**
-dontwarn com.google.errorprone.annotations.**
