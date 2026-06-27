import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:openapi/openapi.dart';

import '../../../app/session/app_session_controller.dart';
import '../models/clinical_evolution.dart';
import 'patient_consultations_api.dart';

enum PatientConsultationViewMode { reading, creating, editing }

class PatientConsultationsController extends ChangeNotifier {
  PatientConsultationsController({
    required AppSessionController sessionController,
    PatientConsultationsApi? api,
  }) : _sessionController = sessionController,
       _api =
           api ??
           DioPatientConsultationsApi(sessionController: sessionController);

  static const int pageSize = 20;
  static const int maxComparisons = 3;

  final AppSessionController _sessionController;
  final PatientConsultationsApi _api;

  AppSessionController get sessionController => _sessionController;

  List<ConsultationResponse> _items = const <ConsultationResponse>[];
  List<ClinicalEvolution> _linkedEvolutions = const <ClinicalEvolution>[];
  ConsultationResponse? _activeConsultation;
  List<String> _comparisonIds = const <String>[];
  PatientConsultationViewMode _mode = PatientConsultationViewMode.reading;
  bool _isListLoading = false;
  bool _isLoadingMore = false;
  bool _isDetailLoading = false;
  bool _isLinkedEvolutionsLoading = false;
  bool _isSubmitting = false;
  bool _hasMore = true;
  int _page = 1;
  String? _patientId;
  String? _listError;
  String? _detailError;
  String? _submitError;
  String? _feedbackMessage;
  String? _highlightedConsultationId;

  DateTime? consultationDate;
  String diagnosis = '';
  String notes = '';
  String chiefComplaint = '';
  String physicalExam = '';
  String conduct = '';

  List<ConsultationResponse> get items => List.unmodifiable(_items);
  List<ClinicalEvolution> get linkedEvolutions =>
      List.unmodifiable(_linkedEvolutions);
  ConsultationResponse? get activeConsultation => _activeConsultation;
  List<ConsultationResponse> get comparisonItems => List.unmodifiable(
    _comparisonIds.map((id) {
      for (final item in _items) {
        if (item.id == id) {
          return item;
        }
      }
      return null;
    }).whereType<ConsultationResponse>(),
  );
  PatientConsultationViewMode get mode => _mode;
  bool get isListLoading => _isListLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isDetailLoading => _isDetailLoading;
  bool get isLinkedEvolutionsLoading => _isLinkedEvolutionsLoading;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _hasMore;
  String? get listError => _listError;
  String? get detailError => _detailError;
  String? get submitError => _submitError;
  String? get feedbackMessage => _feedbackMessage;
  String? get highlightedConsultationId => _highlightedConsultationId;

  bool isSelectedForComparison(String consultationId) =>
      _comparisonIds.contains(consultationId);
  bool get isDirty {
    switch (_mode) {
      case PatientConsultationViewMode.creating:
        return consultationDate != null ||
            diagnosis.trim().isNotEmpty ||
            notes.trim().isNotEmpty ||
            chiefComplaint.trim().isNotEmpty ||
            physicalExam.trim().isNotEmpty ||
            conduct.trim().isNotEmpty;
      case PatientConsultationViewMode.editing:
        final active = _activeConsultation;
        if (active == null) {
          return false;
        }
        return consultationDate?.toIso8601String() !=
                active.consultationDate?.toDateTime().toIso8601String() ||
            diagnosis.trim() != (active.diagnosis ?? '').trim() ||
            notes.trim() != (active.notes ?? '').trim() ||
            chiefComplaint.trim() != (active.chiefComplaint ?? '').trim() ||
            physicalExam.trim() != (active.physicalExam ?? '').trim() ||
            conduct.trim() != (active.conduct ?? '').trim();
      case PatientConsultationViewMode.reading:
        return false;
    }
  }

  Future<void> initializeForPatient(String patientId) async {
    if (_patientId != patientId) {
      resetForPatient(patientId);
    }
    _isListLoading = true;
    _listError = null;
    _detailError = null;
    _submitError = null;
    _feedbackMessage = null;
    notifyListeners();

    try {
      await _loadFirstPage(patientId);
    } finally {
      _isListLoading = false;
      notifyListeners();
    }
  }

  void resetForPatient(String patientId) {
    _patientId = patientId;
    _items = const <ConsultationResponse>[];
    _linkedEvolutions = const <ClinicalEvolution>[];
    _activeConsultation = null;
    _comparisonIds = const <String>[];
    _mode = PatientConsultationViewMode.reading;
    _isListLoading = false;
    _isLoadingMore = false;
    _isDetailLoading = false;
    _isLinkedEvolutionsLoading = false;
    _isSubmitting = false;
    _hasMore = true;
    _page = 1;
    _listError = null;
    _detailError = null;
    _submitError = null;
    _feedbackMessage = null;
    _highlightedConsultationId = null;
    consultationDate = null;
    diagnosis = '';
    notes = '';
    chiefComplaint = '';
    physicalExam = '';
    conduct = '';
    notifyListeners();
  }

  Future<void> retryList() async {
    await initializeForPatient(_requirePatientId());
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || _isListLoading || !_hasMore) {
      return;
    }
    _isLoadingMore = true;
    _listError = null;
    notifyListeners();
    try {
      final nextPage = _page + 1;
      final nextItems = await _api.listConsultations(
        patientId: _requirePatientId(),
        page: nextPage,
        pageSize: pageSize,
      );
      _items = <ConsultationResponse>[..._items, ...nextItems];
      _syncComparisonIds();
      _page = nextPage;
      _hasMore = nextItems.length == pageSize;
    } on DioException catch (error) {
      _listError = _errorMessage(
        error,
        fallback: 'Falha ao carregar mais consultas.',
      );
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> selectConsultation(String consultationId) async {
    if (_activeConsultation?.id == consultationId &&
        _mode == PatientConsultationViewMode.reading) {
      return;
    }
    _detailError = null;
    _isDetailLoading = true;
    notifyListeners();
    try {
      final detail = await _api.getConsultation(consultationId);
      _activeConsultation = detail;
      _mode = PatientConsultationViewMode.reading;
      _applyForm(detail);
      await _loadLinkedEvolutions(consultationId);
    } on DioException catch (error) {
      await _handleDetailError(error, consultationId: consultationId);
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  void toggleComparison(String consultationId) {
    if (_comparisonIds.contains(consultationId)) {
      _comparisonIds = _comparisonIds
          .where((id) => id != consultationId)
          .toList();
      notifyListeners();
      return;
    }
    if (_comparisonIds.length >= maxComparisons) {
      _feedbackMessage = 'Você pode comparar no máximo 3 consultas.';
      notifyListeners();
      return;
    }
    _comparisonIds = <String>[..._comparisonIds, consultationId];
    notifyListeners();
  }

  void startCreate() {
    _mode = PatientConsultationViewMode.creating;
    _submitError = null;
    _detailError = null;
    _feedbackMessage = null;
    _linkedEvolutions = const <ClinicalEvolution>[];
    consultationDate = DateTime.now().toLocal();
    diagnosis = '';
    notes = '';
    chiefComplaint = '';
    physicalExam = '';
    conduct = '';
    notifyListeners();
  }

  void startEdit() {
    final active = _activeConsultation;
    if (active == null) {
      return;
    }
    _mode = PatientConsultationViewMode.editing;
    _submitError = null;
    _detailError = null;
    _feedbackMessage = null;
    _applyForm(active);
    notifyListeners();
  }

  void cancelEditing() {
    _submitError = null;
    _feedbackMessage = null;
    if (_activeConsultation != null) {
      _mode = PatientConsultationViewMode.reading;
      _applyForm(_activeConsultation!);
    } else {
      _mode = PatientConsultationViewMode.reading;
      consultationDate = null;
      notes = '';
      chiefComplaint = '';
      physicalExam = '';
      conduct = '';
      _linkedEvolutions = const <ClinicalEvolution>[];
    }
    notifyListeners();
  }

  void updateConsultationDate(DateTime? value) {
    consultationDate = value;
    notifyListeners();
  }

  void updateChiefComplaint(String value) {
    chiefComplaint = value;
    notifyListeners();
  }

  void updateDiagnosis(String value) {
    diagnosis = value;
    notifyListeners();
  }

  void updateNotes(String value) {
    notes = value;
    notifyListeners();
  }

  void updatePhysicalExam(String value) {
    physicalExam = value;
    notifyListeners();
  }

  void updateConduct(String value) {
    conduct = value;
    notifyListeners();
  }

  void clearFeedbackMessage() {
    if (_feedbackMessage == null) {
      return;
    }
    _feedbackMessage = null;
    notifyListeners();
  }

  void clearHighlightedConsultation() {
    if (_highlightedConsultationId == null) {
      return;
    }
    _highlightedConsultationId = null;
    notifyListeners();
  }

  String? validateForm() {
    final value = consultationDate;
    if (value != null && value.year < 1900) {
      return 'Informe uma data válida para a consulta.';
    }
    return null;
  }

  Future<bool> submit() async {
    if (_isSubmitting) {
      return false;
    }
    final validationError = validateForm();
    if (validationError != null) {
      _submitError = validationError;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _submitError = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final wasCreating = _mode == PatientConsultationViewMode.creating;
      final payload = ConsultationCreateRequest(
        (b) => b
          ..consultationDate = consultationDate?.toDate()
          ..diagnosis = _normalizeNullable(diagnosis)
          ..notes = _normalizeNullable(notes)
          ..chiefComplaint = _normalizeNullable(chiefComplaint)
          ..physicalExam = _normalizeNullable(physicalExam)
          ..conduct = _normalizeNullable(conduct),
      );
      final saved = switch (_mode) {
        PatientConsultationViewMode.creating => await _api.createConsultation(
          patientId: _requirePatientId(),
          payload: payload,
        ),
        PatientConsultationViewMode.editing => await _api.updateConsultation(
          consultationId: _activeConsultation!.id,
          payload: payload,
        ),
        PatientConsultationViewMode.reading => null,
      };
      if (saved == null) {
        return false;
      }
      _upsertItem(saved);
      _activeConsultation = saved;
      _mode = PatientConsultationViewMode.reading;
      _applyForm(saved);
      await _loadLinkedEvolutions(saved.id);
      _feedbackMessage = wasCreating ? 'Consulta criada.' : 'Consulta salva.';
      return true;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        await _handleDetailError(
          error,
          consultationId: _activeConsultation?.id,
          fallbackMessage:
              'A consulta não está mais disponível. A lista foi recarregada.',
        );
      } else {
        _submitError = _errorMessage(
          error,
          fallback: 'Falha ao salvar consulta.',
        );
      }
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> _loadFirstPage(
    String patientId, {
    String? skipConsultationId,
  }) async {
    try {
      final items = await _api.listConsultations(
        patientId: patientId,
        page: 1,
        pageSize: pageSize,
      );
      _items = _sortConsultations(
        items,
      ).where((item) => item.id != skipConsultationId).toList();
      _syncComparisonIds();
      _page = 1;
      _hasMore = items.length == pageSize;
      if (_items.isNotEmpty) {
        await selectConsultation(_items.first.id);
      }
    } on DioException catch (error) {
      _listError = _errorMessage(
        error,
        fallback: 'Falha ao carregar consultas.',
      );
    }
  }

  Future<void> _loadLinkedEvolutions(String consultationId) async {
    _isLinkedEvolutionsLoading = true;
    notifyListeners();
    try {
      _linkedEvolutions = await _api.listLinkedEvolutions(
        consultationId: consultationId,
      );
    } on DioException catch (_) {
      _linkedEvolutions = const <ClinicalEvolution>[];
    } finally {
      _isLinkedEvolutionsLoading = false;
      notifyListeners();
    }
  }

  Future<void> _handleDetailError(
    DioException error, {
    String? consultationId,
    String? fallbackMessage,
  }) async {
    if (error.response?.statusCode == 404) {
      if (consultationId != null) {
        _items = _items.where((item) => item.id != consultationId).toList();
        _comparisonIds = _comparisonIds
            .where((id) => id != consultationId)
            .toList();
        if (_activeConsultation?.id == consultationId) {
          _activeConsultation = null;
          _linkedEvolutions = const <ClinicalEvolution>[];
        }
      }
      _detailError =
          fallbackMessage ??
          'A consulta solicitada não foi encontrada. A lista foi atualizada.';
      await _loadFirstPage(
        _requirePatientId(),
        skipConsultationId: consultationId,
      );
    } else {
      _detailError = _errorMessage(
        error,
        fallback: 'Falha ao carregar consulta.',
      );
    }
  }

  void _applyForm(ConsultationResponse consultation) {
    consultationDate = consultation.consultationDate?.toDateTime().toLocal();
    diagnosis = consultation.diagnosis ?? '';
    notes = consultation.notes ?? '';
    chiefComplaint = consultation.chiefComplaint ?? '';
    physicalExam = consultation.physicalExam ?? '';
    conduct = consultation.conduct ?? '';
  }

  Future<bool> copyLatest() async {
    if (_isSubmitting) {
      return false;
    }
    _isSubmitting = true;
    _submitError = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final saved = await _api.copyLatestConsultation(
        patientId: _requirePatientId(),
      );
      _upsertItem(saved);
      _activeConsultation = saved;
      _mode = PatientConsultationViewMode.editing;
      _applyForm(saved);
      _linkedEvolutions = const <ClinicalEvolution>[];
      _highlightedConsultationId = saved.id;
      _feedbackMessage = 'Consulta copiada da anterior.';
      return true;
    } on DioException catch (error) {
      _submitError = _errorMessage(
        error,
        fallback: 'Falha ao copiar a consulta anterior.',
      );
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _upsertItem(ConsultationResponse saved) {
    _items = _sortConsultations(<ConsultationResponse>[
      ..._items.where((item) => item.id != saved.id),
      saved,
    ]);
    _syncComparisonIds();
  }

  void _syncComparisonIds() {
    final validIds = _items.map((item) => item.id).toSet();
    _comparisonIds = _comparisonIds.where(validIds.contains).toList();
  }

  List<ConsultationResponse> _sortConsultations(
    List<ConsultationResponse> items,
  ) {
    final sorted = items.toList();
    sorted.sort((a, b) {
      final dateCompare = _sortValue(b).compareTo(_sortValue(a));
      if (dateCompare != 0) {
        return dateCompare;
      }
      return b.id.compareTo(a.id);
    });
    return sorted;
  }

  DateTime _sortValue(ConsultationResponse item) {
    return item.consultationDate?.toDateTime() ??
        item.createdAt ??
        DateTime(1900);
  }

  String _requirePatientId() {
    final patientId = _patientId ?? _sessionController.selectedPatient?.id;
    if (patientId == null || patientId.isEmpty) {
      throw StateError('Paciente não selecionado para carregar consultas.');
    }
    return patientId;
  }

  String? _normalizeNullable(String value) {
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }

  String _errorMessage(DioException error, {required String fallback}) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    final detail = switch (data) {
      Map<dynamic, dynamic>() when data['detail'] != null =>
        data['detail'].toString(),
      _ when error.message != null && error.message!.trim().isNotEmpty =>
        error.message!.trim(),
      _ => fallback,
    };
    if (statusCode == null) {
      return detail;
    }
    if (statusCode == 422) {
      return 'Não foi possível salvar. Revise os dados informados.';
    }
    if (statusCode == 404) {
      return 'O recurso solicitado não foi encontrado.';
    }
    return 'Erro $statusCode: $detail';
  }
}
