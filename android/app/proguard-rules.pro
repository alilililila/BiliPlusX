# JNI (lib/utils/android/bindings.g.dart) looks these classes/members up by name at runtime,
# so R8 must not rename or strip them. Both pink and master share the tv.danmaku.bili namespace.
-keep class tv.danmaku.bili.AndroidHelper { public *; }
-keep class tv.danmaku.bili.AndroidHelper$ToDart { public *; }