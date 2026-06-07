import 'package:flutter/foundation.dart';

import '../../domain/entities/reports_entities.dart';
import '../../domain/usecases/get_reports_summary.dart';

//TODO: Retirar esse enum de dentro do provider
enum ReportsStatus { initial, loading, success, error }

class ReportsProvider extends ChangeNotifier {
  ReportsProvider(this._getSummary);

  final GetReportsSummary _getSummary;

  // --- Estado ---
  ReportsStatus _status = ReportsStatus.initial;
  ReportsSummaryEntity? _summary;
  ReportsPeriod _period = ReportsPeriod.thirtyDays;
  String? _errorMessage;

  ReportsStatus get status => _status;
  ReportsSummaryEntity? get summary => _summary;
  ReportsPeriod get period => _period;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == ReportsStatus.loading;
  bool get hasData => _status == ReportsStatus.success && _summary != null;
  bool get hasError => _status == ReportsStatus.error;

  // --- Ações ---
  Future<void> init() async {
    if (_status == ReportsStatus.initial) {
      await load();
    }
  }

  Future<void> changePeriod(ReportsPeriod period) async {
    if (_period == period) return;
    _period = period;
    notifyListeners();
    await load();
  }

  Future<void> load() async {
    _status = ReportsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _summary = await _getSummary(_period);
      _status = ReportsStatus.success;
    } catch (e, st) {
      _status = ReportsStatus.error;
      _errorMessage = e.toString();
      debugPrint('[ReportsProvider] erro: $e\n$st');
    }

    notifyListeners();
  }
}
