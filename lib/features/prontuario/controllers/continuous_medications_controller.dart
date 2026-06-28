import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/continuous_medication.dart';
import 'continuous_medications_api.dart';

class ContinuousMedicationsController extends ChangeNotifier {
  ContinuousMedicationsController({required ContinuousMedicationsApi api})
    : _api = api;

  final ContinuousMedicationsApi _api;

  List<ContinuousMedication> _items = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _feedbackMessage;
  String? _patientId;
  String? _consultationId;

  List<ContinuousMedication> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get feedbackMessage => _feedbackMessage;

  Future<void> initialize(String patientId, {String? consultationId}) async {
    _patientId = patientId;
    _consultationId = consultationId;
    await load();
  }

  Future<void> updateScope({
    required String patientId,
    String? consultationId,
  }) async {
    _patientId = patientId;
    _consultationId = consultationId;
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
      _items = await _api.listMedications(
        patientId: patientId,
        consultationId: _consultationId,
      );
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao carregar medicações.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    String? medicationId,
    required String name,
    String? dosage,
    String? notes,
    required bool active,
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
      final saved = medicationId == null
          ? await _api.createMedication(
              patientId: patientId,
              name: name.trim(),
              dosage: dosage,
              notes: notes,
              status: active ? 'active' : 'inactive',
              consultationId: consultationId ?? _consultationId,
            )
          : await _api.updateMedication(
              medicationId: medicationId,
              name: name.trim(),
              dosage: dosage,
              notes: notes,
              status: active ? 'active' : 'inactive',
              consultationId: consultationId ?? _consultationId,
            );
      _upsert(saved);
      _feedbackMessage = medicationId == null
          ? 'Medicação adicionada.'
          : 'Medicação atualizada.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao salvar medicação.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> toggleStatus(ContinuousMedication item) {
    return save(
      medicationId: item.id,
      name: item.name,
      dosage: item.dosage,
      notes: item.notes,
      active: !item.isActive,
      consultationId: item.consultationId,
    );
  }

  Future<bool> delete(String medicationId) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      await _api.deleteMedication(medicationId);
      _items = _items.where((item) => item.id != medicationId).toList();
      _feedbackMessage = 'Medicação removida.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao excluir medicação.');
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

  void _upsert(ContinuousMedication item) {
    final items = [..._items];
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.insert(0, item);
    }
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
