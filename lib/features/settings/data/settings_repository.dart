import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';

part 'settings_repository.g.dart';

class SettingsRepository {
  final AppDatabase _db;

  SettingsRepository(this._db);

  Future<Map<String, String>> getAllSettings() => _db.getAllSettings();

  Stream<Map<String, String>> watchAllSettings() => _db.watchAllSettings();

  Future<void> updateSetting(String key, String value) => _db.setSetting(key, value);

  Future<String?> getSetting(String key) async {
    final all = await getAllSettings();
    return all[key];
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return SettingsRepository(db);
}
