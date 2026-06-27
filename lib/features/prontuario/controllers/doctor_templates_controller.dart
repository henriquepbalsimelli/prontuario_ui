import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/doctor_template.dart';
import 'doctor_templates_api.dart';

class DoctorTemplatesController extends ChangeNotifier {
  DoctorTemplatesController({required DoctorTemplatesApi api}) : _api = api;

  final DoctorTemplatesApi _api;

  List<DoctorTemplate> _items = const [];
  String _activeFilter = '';
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _feedbackMessage;

  List<DoctorTemplate> get items => List.unmodifiable(_items);
  String get activeFilter => _activeFilter;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get feedbackMessage => _feedbackMessage;

  Future<void> load({String? type}) async {
    _activeFilter = type ?? '';
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _items = await _api.listTemplates(type: type);
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao carregar modelos.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    String? templateId,
    required String title,
    required String type,
    required String body,
  }) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      if (templateId == null) {
        await _api.createTemplate(
          title: title.trim(),
          type: type,
          body: body.trim(),
        );
      } else {
        await _api.updateTemplate(
          templateId: templateId,
          title: title.trim(),
          type: type,
          body: body.trim(),
        );
      }
      await load(type: _activeFilter.isEmpty ? null : _activeFilter);
      _feedbackMessage = templateId == null ? 'Modelo criado.' : 'Modelo atualizado.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao salvar modelo.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String templateId) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      await _api.deleteTemplate(templateId);
      _items = _items.where((item) => item.id != templateId).toList();
      _feedbackMessage = 'Modelo removido.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao excluir modelo.');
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
