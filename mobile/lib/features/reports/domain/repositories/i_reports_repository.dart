import '../entities/reports_entities.dart';

abstract interface class IReportsRepository {
  Future<ReportsSummaryEntity> getSummary({
    required DateTime from,
    required DateTime to,
  });
}
