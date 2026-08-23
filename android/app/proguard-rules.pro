# ProGuard/R8 rules for release builds.
#
# WorkManager's androidx.startup initializer creates its internal
# WorkDatabase (a Room database) reflectively through generated *_Impl
# classes. Under R8 full mode these can be renamed/stripped despite the
# libraries' own consumer rules, crashing the app on launch with:
#
#   java.lang.RuntimeException: Failed to create an instance of class
#   androidx.work.impl.WorkDatabase
#
# Keeping the packages below is cheap and fixes that reliably.
-keep class androidx.work.** { *; }
-keep interface androidx.work.** { *; }

# Room is pulled in transitively through WorkManager.
-keep class androidx.room.** { *; }
-keep interface androidx.room.** { *; }

-dontwarn androidx.work.**
-dontwarn androidx.room.**
