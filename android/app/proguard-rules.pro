# Keep generics, annotations, and inner-class metadata for Firebase & Gson/JSON deserialization
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Firebase (Auth persistence, Firestore, Messaging, Core) & Google Play Services
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keepclassmembers class com.google.firebase.auth.** { *; }
-keepclassmembers class com.google.android.gms.internal.** { *; }

# Flutter plugins & Pigeon IPC wrappers (firebase_auth / cloud_firestore / shared_preferences)
-keep class io.flutter.plugins.** { *; }
-keep class dev.flutter.pigeon.** { *; }
-keepclassmembers class dev.flutter.pigeon.** { *; }
