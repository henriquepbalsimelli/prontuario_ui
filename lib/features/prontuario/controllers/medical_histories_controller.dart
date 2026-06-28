import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/medical_history.dart';
import 'medical_histories_api.dart';

class MedicalHistoriesController extends ChangeNotifier {
  MedicalHistoriesController({required MedicalHistoriesApi api}) : _api = api;

  final MedicalHistoriesApi _api;

  List<MedicalHistory> _items = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _patientId;
  String? _consultationId;
  String? _errorMessage;
  String? _feedbackMessage;

  List<MedicalHistory> get items => List.unmodifiable(_items);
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
      _items = await _api.listHistories(
        patientId: patientId,
        consultationId: _consultationId,
      );
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao carregar antecedentes.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    String? historyId,
    required String body,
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
      final trimmedBody = body.trim();
      final saved = historyId == null
          ? await _api.createHistory(
              patientId: patientId,
              body: trimmedBody,
              consultationId: consultationId ?? _consultationId,
            )
          : await _api.updateHistory(
              historyId: historyId,
              body: trimmedBody,
              consultationId: consultationId ?? _consultationId,
            );
      _upsert(saved);
      _feedbackMessage = historyId == null
          ? 'Antecedente salvo.'
          : 'Antecedente atualizado.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao salvar antecedente.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String historyId) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      await _api.deleteHistory(historyId);
      _items = _items.where((item) => item.id != historyId).toList();
      _feedbackMessage = 'Antecedente removido.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao excluir antecedente.');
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

  void _upsert(MedicalHistory item) {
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
