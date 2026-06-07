import 'package:provider/provider.dart';

import 'data/datasources/settings_local_datasource.dart';
import 'presentation/provider/settings_provider.dart';

abstract final class SettingsInjector {
  static List<ChangeNotifierProvider> get providers => [
    ChangeNotifierProvider<SettingsProvider>(
      create: (_) {
        final datasource = SettingsLocalDatasource();
        final provider = SettingsProvider(datasource);
        provider.init(); // carrega userName do banco imediatamente
        return provider;
      },
    ),
  ];
}
