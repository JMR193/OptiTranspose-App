# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.**  { *; }

# Hive Local Database
-keep class hive.** { *; }
-keep class io.github.isar.** { *; }
-keepclassmembers class * extends io.realm.transformer.** { *; }

# Desugar JDK Libraries
-dontwarn java.time.**

# Flutter Local Notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }
