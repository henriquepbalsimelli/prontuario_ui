import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/patient_procedure.dart';
import 'patient_procedures_api.dart';

class PatientProceduresController extends ChangeNotifier {
  PatientProceduresController({required PatientProceduresApi api}) : _api = api;

  final PatientProceduresApi _api;

  List<PatientProcedure> _items = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _feedbackMessage;
  String? _patientId;

  List<PatientProcedure> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get feedbackMessage => _feedbackMessage;

  Future<void> initialize(String patientId) async {
    _patientId = patientId;
    await load();
  }

  Future<void> load() async {
    final patientId = _patientId;
    if (patientId == null) {
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _items = await _api.listProcedures(patientId: patientId);
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao carregar procedimentos.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    String? procedureId,
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  }) async {
    final patientId = _patientId;
    if (patientId == null || _isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final saved = procedureId == null
          ? await _api.createProcedure(
              patientId: patientId,
              title: title.trim(),
              procedureDate: procedureDate,
              description: description,
              notes: notes,
              consultationId: consultationId,
            )
          : await _api.updateProcedure(
              procedureId: procedureId,
              title: title.trim(),
              procedureDate: procedureDate,
              description: description,
              notes: notes,
              consultationId: consultationId,
            );
      _upsert(saved);
      _feedbackMessage = procedureId == null
          ? 'Procedimento criado.'
          : 'Procedimento atualizado.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao salvar procedimento.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String procedureId) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      await _api.deleteProcedure(procedureId);
      _items = _items.where((item) => item.id != procedureId).toList();
      _feedbackMessage = 'Procedimento removido.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao excluir procedimento.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearFeedbackMessage() {
    if (_feedbackMessage == null) {
      return;
    }
    _feedbackMessage = null;
    notifyListeners();
  }

  void _upsert(PatientProcedure item) {
    final items = [..._items];
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.insert(0, item);
    }
    items.sort((a, b) {
      final left = a.procedureDate ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final right = b.procedureDate ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return right.compareTo(left);
    });
    _items = items;
  }

  String _message(DioException error, String fallback) {
    final data = error.response?.data;
    final statusCode = error.response?.statusCode;
    final message = switch (data) {
      Map<dynamic, dynamic>() when data['detail'] != null =>
        data['detail'].toString(),
      _ when error.message != null && error.message!.isNotEmpty =>
        error.message!,
      _ => fallback,
    };
    return statusCode == null ? message : 'Erro $statusCode: $message';
  }
}
