import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/daily_totals.dart';
import '../../../data/models/health_record.dart';
import '../../../data/repositories/health_record_repository.dart';

/// State for the Dashboard: today's totals and the last 7 days.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._repository) {
    _subscription = _repository.changes.listen((_) => load());
    load();
  }

  final HealthRecordRepository _repository;
  late final StreamSubscription<void> _subscription;
  bool _disposed = false;

  bool _isLoading = false;
  DailyTotals _today = DailyTotals.empty(AppDateUtils.dateOnly(DateTime.now()));
  List<DailyTotals> _weekly = [];
  String? _errorMessage;

  bool get isLoading => _isLoading;
  DailyTotals get today => _today;
  List<DailyTotals> get weekly => _weekly;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final now = DateTime.now();
      _today = await _repository.getTotalsForDate(now);
      _weekly = await _repository.getLast7Days(now);
    } catch (e) {
      debugPrint('Loading dashboard failed: $e');
      _errorMessage = 'Could not load your summary.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh entry point.
  Future<void> refresh() => load();

  /// Quick action: logs [ml] of water for today as a new entry.
  /// The repository's change stream then reloads this ViewModel.
  Future<void> addWater(int ml) async {
    try {
      await _repository.insert(
        HealthRecord(date: AppDateUtils.dateOnly(DateTime.now()), water: ml),
      );
    } catch (e) {
      debugPrint('Quick add water failed: $e');
      _errorMessage = 'Could not add water.';
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    super.dispose();
  }
}
