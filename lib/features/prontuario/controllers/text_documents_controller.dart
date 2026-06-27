import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/text_document.dart';
import 'text_documents_api.dart';

class TextDocumentsController extends ChangeNotifier {
  TextDocumentsController({required TextDocumentsApi api}) : _api = api;

  final TextDocumentsApi _api;

  List<TextDocument> _items = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _feedbackMessage;
  String? _patientId;

  List<TextDocument> get items => List.unmodifiable(_items);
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
      _items = await _api.listDocuments(patientId: patientId);
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao carregar documentos.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createFromTemplate({
    required String templateId,
    String? title,
    String? body,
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
      final saved = await _api.createFromTemplate(
        patientId: patientId,
        templateId: templateId,
        title: title,
        body: body,
        consultationId: consultationId,
      );
      _upsert(saved);
      _feedbackMessage = 'Documento criado.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao gerar documento.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> update({
    required String documentId,
    required String type,
    required String title,
    required String body,
    String? consultationId,
  }) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final saved = await _api.updateDocument(
        documentId: documentId,
        type: type,
        title: title.trim(),
        body: body.trim(),
        consultationId: consultationId,
      );
      _upsert(saved);
      _feedbackMessage = 'Documento atualizado.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao salvar documento.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String documentId) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      await _api.deleteDocument(documentId);
      _items = _items.where((item) => item.id != documentId).toList();
      _feedbackMessage = 'Documento removido.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao excluir documento.');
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

  void _upsert(TextDocument item) {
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
