import 'package:finora/core/services/biometric_service.dart';
import 'package:flutter/foundation.dart';

import '../../domain/usecases/get_biometric_enabled.dart';
import '../../domain/usecases/set_biometric_enabled.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({
    required GetBiometricEnabled getBiometricEnabled,
    required SetBiometricEnabled setBiometricEnabled,
    required BiometricService biometricService,
  }) : _getBiometricEnabled = getBiometricEnabled,
       _setBiometricEnabled = setBiometricEnabled,
       _biometricService = biometricService;

  final GetBiometricEnabled _getBiometricEnabled;
  final SetBiometricEnabled _setBiometricEnabled;
  final BiometricService _biometricService;
  bool _biometricEnabled = false;
  bool get biometricEnabled => _biometricEnabled;

  Future<void> load() async {
    _biometricEnabled = await _getBiometricEnabled();
    notifyListeners();
  }

  Future<void> toggleBiometric(bool enabled) async {
    if (enabled) {
      final authenticated = await _biometricService.authenticate();
      if (!authenticated) {
        return;
      }
    }

    await _setBiometricEnabled(enabled);
    _biometricEnabled = enabled;
    notifyListeners();
  }
}
