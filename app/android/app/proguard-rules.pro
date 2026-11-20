# WorkManager (regnnotisen) skapar sin Room-databas via reflektion; utan den
# här regeln tar R8 bort konstruktorn och appen kraschar vid start.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
