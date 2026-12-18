# JNI (lib/utils/android/bindings.g.dart) looks these classes/members up by name at runtime,
# so R8 must not rename or strip them. Keep both the original and the pink package name.
-keep class com.example.piliplusx.AndroidHelper { public *; }
-keep class com.example.piliplusx.AndroidHelper$ToDart { public *; }
-keep class tv.danmaku.bili.AndroidHelper { public *; }
-keep class tv.danmaku.bili.AndroidHelper$ToDart { public *; }