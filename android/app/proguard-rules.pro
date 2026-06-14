# Flutter plugin registrants and Android plugin classes are referenced from
# generated code and platform channels.
-keep class io.flutter.plugins.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }
-keep class com.llfbandit.record.** { *; }

# Drift, pdf, excel, and Supabase run in Dart for this app. sqlite3_flutter_libs
# ships native SQLite libraries and does not require app-specific Java keep rules.
