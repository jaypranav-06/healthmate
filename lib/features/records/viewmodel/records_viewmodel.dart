import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/health_record.dart';
import '../../../data/repositories/health_record_repository.dart';

/// State for the Records list screen: list, date filter, delete + undo.
class RecordsViewModel extends ChangeNotifier {
  RecordsViewModel(this._repository) {
    // Reload automatically whenever any screen changes the data.
    _subscription = _repository.changes.listen((_) => load());
    load();
  }

  final HealthRecordRepository _repository;
  late final StreamSubscription<void> _subscription;
  bool _disposed = false;

  bool _isLoading = false;
  List<HealthRecord> _records = [];
  DateTime? _selectedDate;
  String? _errorMessage;
  HealthRecord? _lastDeleted;

  bool get isLoading => _isLoading;
  List<HealthRecord> get records => List.unmodifiable(_records);
  DateTime? get selectedDate => _selectedDate;
  bool get isFiltered => _selectedDate != null;
  String? get errorMessage => _errorMessage;

  /// Loads all records, or only those of [selectedDate] when a filter is set.
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _records = _selectedDate == null
          ? await _repository.getAll()
          : await _repository.getByDate(_selectedDate!);
    } catch (e) {
      debugPrint('Loading records failed: $e');
      _errorMessage = 'Could not load records.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterByDate(DateTime date) {
    _selectedDate = AppDateUtils.dateOnly(date);
    return load();
  }

  Future<void> clearFilter() {
    _selectedDate = null;
    return load();
  }

  /// Removes [record] from the list immediately (a dismissed `Dismissible`
  /// must leave the tree synchronously), then deletes it from the database.
  Future<void> deleteRecord(HealthRecord record) async {
    _lastDeleted = record;
    _records.removeWhere((r) => r.id == record.id);
    notifyListeners();
    try {
      await _repository.delete(record.id!);
    } catch (e) {
      debugPrint('Deleting record failed: $e');
      _errorMessage = 'Could not delete the record.';
      await load();
    }
  }

  /// Restores the most recently deleted record (keeps its original id).
  Future<void> undoDelete() async {
    final record = _lastDeleted;
    if (record == null) return;
    _lastDeleted = null;
    try {
      await _repository.insert(record);
    } catch (e) {
      debugPrint('Undo delete failed: $e');
      _errorMessage = 'Could not restore the record.';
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
