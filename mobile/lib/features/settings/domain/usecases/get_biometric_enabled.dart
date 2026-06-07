import '../repositories/settings_repository.dart';

class GetBiometricEnabled {
  GetBiometricEnabled(this._repository);

  final SettingsRepository _repository;

  Future<bool> call() {
    return _repository.isBiometricEnabled();
  }
}
