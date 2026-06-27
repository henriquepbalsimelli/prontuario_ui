import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/patient_exam.dart';
import 'patient_exams_api.dart';

class PatientExamsController extends ChangeNotifier {
  PatientExamsController({required PatientExamsApi api}) : _api = api;

  final PatientExamsApi _api;

  List<PatientExam> _items = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _feedbackMessage;
  String? _patientId;

  List<PatientExam> get items => List.unmodifiable(_items);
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
      _items = await _api.listExams(patientId: patientId);
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao carregar exames.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    String? examId,
    required String name,
    String? type,
    DateTime? examDate,
    required String status,
    String? resultNotes,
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
      final saved = examId == null
          ? await _api.createExam(
              patientId: patientId,
              name: name.trim(),
              type: type,
              examDate: examDate,
              status: status,
              resultNotes: resultNotes,
              consultationId: consultationId,
            )
          : await _api.updateExam(
              examId: examId,
              name: name.trim(),
              type: type,
              examDate: examDate,
              status: status,
              resultNotes: resultNotes,
              consultationId: consultationId,
            );
      _upsert(saved);
      _feedbackMessage = examId == null ? 'Exame criado.' : 'Exame atualizado.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao salvar exame.');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String examId) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      await _api.deleteExam(examId);
      _items = _items.where((item) => item.id != examId).toList();
      _feedbackMessage = 'Exame removido.';
      return true;
    } on DioException catch (error) {
      _errorMessage = _message(error, 'Falha ao excluir exame.');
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

  void _upsert(PatientExam item) {
    final items = [..._items];
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.insert(0, item);
    }
    items.sort((a, b) {
      final left = a.examDate ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final right = b.examDate ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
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
