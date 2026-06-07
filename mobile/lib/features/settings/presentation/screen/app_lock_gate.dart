import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/biometric_service.dart';
import '../../../app_shell/presentation/screens/app_shell_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../quick_entry/presentation/screens/quick_entry_screen.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import '../../../transactions/presentation/screens/transactions_screen.dart';
import '../controllers/settings_controller.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _authenticate();
  }

  Future<void> _authenticate() async {
    final settings = context.read<SettingsController>();
    final biometric = context.read<BiometricService>();

    await settings.load();

    if (!mounted) return;

    if (settings.biometricEnabled) {
      final authenticated = await biometric.authenticate();

      if (!authenticated) {
        await SystemNavigator.pop();
        return;
      }
    }

    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AppShell(
      screens: [
        const DashboardScreen(),
        const QuickEntryScreen(),
        const TransactionsScreen(),
        const ReportsScreen(),
      ],
    );
  }
}
