import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/services/biometric_service.dart';
import 'core/services/keyboard_service.dart';
import 'features/reports/reports_injector.dart';
import 'features/settings/presentation/screen/app_lock_gate.dart';
import 'features/settings/settings_injector.dart';
import 'shared/theme/app_theme.dart';
import 'features/transactions/data/datasources/transaction_local_datasource.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/domain/usecases/delete_transaction.dart';
import 'features/transactions/domain/usecases/get_dashboard_summary.dart';
import 'features/transactions/domain/usecases/get_transactions.dart';
import 'features/transactions/domain/usecases/save_transaction.dart';
import 'features/transactions/presentation/controllers/transaction_controller.dart';
import 'features/settings/data/datasources/settings_local_datasource.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/usecases/get_biometric_enabled.dart';
import 'features/settings/domain/usecases/set_biometric_enabled.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final transactionDatasource = TransactionLocalDatasource();
  final transactionRepository = TransactionRepositoryImpl(
    transactionDatasource,
  );
  final getTransactions = GetTransactions(transactionRepository);
  final saveTransaction = SaveTransaction(transactionRepository);
  final deleteTransaction = DeleteTransaction(transactionRepository);
  final getDashboardSummary = GetDashboardSummary(transactionRepository);

  final settingsDatasource = SettingsLocalDatasource();
  final settingsRepository = SettingsRepositoryImpl(settingsDatasource);
  final getBiometricEnabled = GetBiometricEnabled(settingsRepository);
  final setBiometricEnabled = SetBiometricEnabled(settingsRepository);
  final biometricService = BiometricService();

  runApp(
    MultiProvider(
      providers: [
        ...SettingsInjector.providers,
        ...ReportsInjector.providers,
        ChangeNotifierProvider(create: (_) => KeyboardService()),
        Provider<BiometricService>.value(value: biometricService),
        ChangeNotifierProvider(
          create: (_) => TransactionController(
            getTransactions: getTransactions,
            saveTransaction: saveTransaction,
            deleteTransaction: deleteTransaction,
            getDashboardSummary: getDashboardSummary,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsController(
            getBiometricEnabled: getBiometricEnabled,
            setBiometricEnabled: setBiometricEnabled,
            biometricService: biometricService,
          )..load(),
        ),
      ],
      child: const FinoraApp(),
    ),
  );
}

class FinoraApp extends StatelessWidget {
  const FinoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finora',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,

      locale: const Locale('pt', 'BR'),

      supportedLocales: const [Locale('pt', 'BR')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: const AppLockGate(),
    );
  }
}
