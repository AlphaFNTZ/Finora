import '../entities/reports_entities.dart';
import '../repositories/i_reports_repository.dart';

class GetReportsSummary {
  const GetReportsSummary(this._repository);

  final IReportsRepository _repository;

  Future<ReportsSummaryEntity> call(ReportsPeriod period) {
    final now = DateTime.now();
    final from = _periodStart(period, now);
    final to = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _repository.getSummary(from: from, to: to);
  }

  DateTime _periodStart(ReportsPeriod period, DateTime now) => switch (period) {
    ReportsPeriod.sevenDays => now.subtract(const Duration(days: 6)),
    ReportsPeriod.thirtyDays => now.subtract(const Duration(days: 29)),
    ReportsPeriod.threeMonths => DateTime(now.year, now.month - 2, 1),
    ReportsPeriod.twelveMonths => DateTime(now.year - 1, now.month + 1, 1),
  };
}

//TODO: Retirar esse enum de dentro do usecase
enum ReportsPeriod {
  sevenDays,
  thirtyDays,
  threeMonths,
  twelveMonths;

  String get label => switch (this) {
    ReportsPeriod.sevenDays => '7 dias',
    ReportsPeriod.thirtyDays => '30 dias',
    ReportsPeriod.threeMonths => '3 meses',
    ReportsPeriod.twelveMonths => '12 meses',
  };
}
