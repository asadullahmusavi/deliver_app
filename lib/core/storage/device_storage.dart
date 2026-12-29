import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// v10 is the migration step for existing v9 installs. Preserve older data if
/// migration is interrupted instead of resetting all keys on a read error.
const deviceStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(migrateWithBackup: true, resetOnError: false),
);
