# Keep application classes & models
-keep class com.smartcall.assistant.** { *; }

# Keep AndroidX Security Crypto classes
-keep class androidx.security.crypto.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
