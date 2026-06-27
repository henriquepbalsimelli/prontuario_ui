import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/timeline_event.dart';
import 'patient_timeline_api.dart';

class PatientTimelineController extends ChangeNotifier {
  PatientTimelineController({required PatientTimelineApi api}) : _api = api;

  final PatientTimelineApi _api;

  List<TimelineEvent> _items = const [];
  bool _isLoading = false;
  bool _showConsultations = true;
  bool _showProcedures = true;
  String? _errorMessage;
  String? _patientId;

  List<TimelineEvent> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get showConsultations => _showConsultations;
  bool get showProcedures => _showProcedures;
  String? get errorMessage => _errorMessage;

  List<TimelineEvent> get visibleItems {
    return _items.where((item) {
      if (item.isConsultation && !_showConsultations) {
        return false;
      }
      if (item.isProcedure && !_showProcedures) {
        return false;
      }
      return true;
    }).toList();
  }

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
      _items = await _api.listTimeline(patientId: patientId);
    } on DioException catch (error) {
      final data = error.response?.data;
      final statusCode = error.response?.statusCode;
      final message = switch (data) {
        Map<dynamic, dynamic>() when data['detail'] != null =>
          data['detail'].toString(),
        _ when error.message != null && error.message!.isNotEmpty =>
          error.message!,
        _ => 'Falha ao carregar a linha do tempo.',
      };
      _errorMessage = statusCode == null ? message : 'Erro $statusCode: $message';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setShowConsultations(bool value) {
    if (_showConsultations == value) {
      return;
    }
    _showConsultations = value;
    notifyListeners();
  }

  void setShowProcedures(bool value) {
    if (_showProcedures == value) {
      return;
    }
    _showProcedures = value;
    notifyListeners();
  }
}
