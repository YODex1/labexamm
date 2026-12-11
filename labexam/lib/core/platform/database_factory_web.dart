import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Enables SQLite in the browser using WebAssembly and IndexedDB.
void configureWebDatabaseFactory() {
  databaseFactory = databaseFactoryFfiWeb;
}
