import 'package:flutter/foundation.dart';

import '../../../data/models/health_record.dart';
import '../../../data/repositories/health_record_repository.dart';

/// State for the Add / Edit screen. Has no widget or BuildContext imports.
class RecordFormViewModel extends ChangeNotifier {
  RecordFormViewModel(this._repository, {this.editingRecord});

  final HealthRecordRepository _repository;

  /// Non-null when editing an existing record.
  final HealthRecord? editingRecord;

  bool _isSaving = false;
  String? _errorMessage;

  bool get isEditing => editingRecord != null;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  /// Inserts (add) or updates (edit). Returns `true` on success.
  Future<bool> save(HealthRecord record) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (isEditing) {
        await _repository.update(record.copyWith(id: editingRecord!.id));
      } else {
        await _repository.insert(record);
      }
      return true;
    } catch (e) {
      debugPrint('Saving record failed: $e');
      _errorMessage = 'Could not save the record. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
