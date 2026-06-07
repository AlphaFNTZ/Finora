abstract class SettingsRepository {
  Future<bool> isBiometricEnabled();

  Future<void> setBiometricEnabled(bool enabled);
}
