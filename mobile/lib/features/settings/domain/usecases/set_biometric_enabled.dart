import '../repositories/settings_repository.dart';

class SetBiometricEnabled {
  SetBiometricEnabled(this._repository);

  final SettingsRepository _repository;

  Future<void> call(bool enabled) {
    return _repository.setBiometricEnabled(enabled);
  }
}
