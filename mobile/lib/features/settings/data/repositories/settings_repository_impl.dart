import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._datasource);

  final SettingsLocalDatasource _datasource;

  @override
  Future<bool> isBiometricEnabled() {
    return _datasource.isBiometricEnabled();
  }

  @override
  Future<void> setBiometricEnabled(bool enabled) {
    return _datasource.setBiometricEnabled(enabled);
  }
}
