import 'package:flutter/foundation.dart';

import '../../data/datasources/settings_local_datasource.dart';

const _kUserName = 'user_name';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._datasource);

  final SettingsLocalDatasource _datasource;

  String? _userName;
  bool _loaded = false;

  String? get userName => _userName;
  bool get loaded => _loaded;

  Future<void> init() async {
    _userName = await _datasource.getValue(_kUserName);
    _loaded = true;
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _datasource.setValue(_kUserName, trimmed);
    _userName = trimmed;
    notifyListeners();
  }
}
