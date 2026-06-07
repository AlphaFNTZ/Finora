import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_constants.dart';

class SettingsLocalDatasource {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<String?> getValue(String key) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.settings,
      where: '${SettingsColumns.key} = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first[SettingsColumns.value] as String?;
  }

  Future<void> setValue(String key, String value) async {
    final db = await _db;
    await db.insert(
      DbTables.settings,
      {SettingsColumns.key: key, SettingsColumns.value: value},
      conflictAlgorithm: ConflictAlgorithm.replace, // upsert
    );
  }

  Future<String?> getUserName() => getValue('user_name');

  Future<void> setUserName(String name) => setValue('user_name', name);

  Future<bool> isBiometricEnabled() async {
    final value = await getValue('biometria_enabled');
    return value == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) =>
      setValue('biometria_enabled', enabled.toString());
}
