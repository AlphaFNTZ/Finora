import 'package:provider/provider.dart';

import '../../core/database/app_database.dart';
import 'data/datasources/reports_local_datasource.dart';
import 'data/repositories/reports_repository_impl.dart';
import 'domain/usecases/get_reports_summary.dart';
import 'presentation/providers/reports_provider.dart';

abstract final class ReportsInjector {
  static List<ChangeNotifierProvider> get providers => [
    ChangeNotifierProvider<ReportsProvider>(
      create: (_) {
        // monta a cadeia
        // datasource para o repositório para o use case para o provider
        final datasource = ReportsLocalDatasource(AppDatabase.instance);
        final repository = ReportsRepositoryImpl(datasource);
        final useCase = GetReportsSummary(repository);
        return ReportsProvider(useCase);
      },
    ),
  ];
}
