# Razorpay SDK ProGuard rules
-keep class com.razorpay.** { *; }
-keep class proguard.annotation.Keep { *; }
-keep class proguard.annotation.KeepClassMembers { *; }
-keep @proguard.annotation.Keep class * { *; }
-keep @proguard.annotation.KeepClassMembers class * { *; }

# Keep all Razorpay classes
-keep class com.razorpay.AnalyticsEvent { *; }
-keep class com.razorpay.** { *; }

# Keep Google Pay classes
-keep class com.google.android.apps.nbu.paisa.inapp.client.api.** { *; }

# Keep Flutter Play Store classes
-keep class com.google.android.play.core.** { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }

# Keep all native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep all classes with @Keep annotation
-keep @androidx.annotation.Keep class * { *; }
-keep class * {
    @androidx.annotation.Keep *;
}

# Keep all classes with @KeepClassMembers annotation
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}

# Keep all Flutter classes
-keep class io.flutter.** { *; }

# Keep all classes that might be referenced by reflection
-keep class * {
    @com.razorpay.** *;
}

# Keep all enum classes
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
