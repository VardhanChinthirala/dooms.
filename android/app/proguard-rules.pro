# ==============================================================================
# dooms. ProGuard & R8 Obfuscation Rules
# Secures runtime Dart parameters, JNI bindings, Gemini and Supabase communication layers
# ==============================================================================

# Flutter Core & Engine Embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Preserve native JNI function entry points
-keepclasseswithmembernames class * {
    native <methods>;
}

# Preserve essential annotations and reflection metadata for JSON/Supabase/Gemini
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Google Generative AI / HTTP / Network
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
-keep class io.flutter.plugins.google_generative_ai.** { *; }
-keep class com.google.ai.client.generativeai.** { *; }

# Supabase Serialization & PostgREST Models
-keep class io.supabase.** { *; }
-keep class io.supabase.postgrest.** { *; }
-keep class io.supabase.realtime.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Flutter Local Notifications & Alarm Receivers
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

# Speech-to-Text & Record Audio Native Channels
-keep class com.csdcorp.speech_to_text.** { *; }
-keep class record.hedgehog.** { *; }

# Biometric & Keystore Security
-keep class androidx.biometric.** { *; }
-keep class androidx.security.crypto.** { *; }

# Google Play Core & Deferred Components
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**


