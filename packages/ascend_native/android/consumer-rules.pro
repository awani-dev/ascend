# WorkManager creates these by reflection. R8 keeps the classes but removes
# their constructors, which crashes release builds at startup.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
