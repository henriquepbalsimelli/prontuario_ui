import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../app/session/app_session_controller.dart';
import '../models/clinical_evolution.dart';
import 'patient_evolutions_api.dart';

enum PatientEvolutionViewMode { reading, creating, editing }

class PatientEvolutionsController extends ChangeNotifier {
  PatientEvolutionsController({
    required AppSessionController sessionController,
    PatientEvolutionsApi? api,
  }) : _sessionController = sessionController,
       _api = api ?? DioPatientEvolutionsApi(sessionController: sessionController);

  static const int pageSize = 20;
  static const int maxComparisons = 3;

  final AppSessionController _sessionController;
  final PatientEvolutionsApi _api;

  List<ClinicalEvolution> _items = const <ClinicalEvolution>[];
  List<ConsultationLinkOption> _consultations = const <ConsultationLinkOption>[];
  Set<String> _comparisonIds = <String>{};
  PatientEvolutionViewMode _mode = PatientEvolutionViewMode.reading;
  ClinicalEvolution? _activeEvolution;
  bool _isListLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  bool _isConsultationsLoading = false;
  bool _hasMore = true;
  int _page = 1;
  String? _listError;
  String? _detailError;
  String? _submitError;
  String? _feedbackMessage;
  String? _patientId;

  DateTime? occurredAt;
  String? originType;
  String? consultationId;
  String content = '';

  List<ClinicalEvolution> get items => List.unmodifiable(_items);
  List<ConsultationLinkOption> get consultations => List.unmodifiable(_consultations);
  List<ClinicalEvolution> get comparisonItems => _items
      .where((item) => _comparisonIds.contains(item.id))
      .toList();
  PatientEvolutionViewMode get mode => _mode;
  ClinicalEvolution? get activeEvolution => _activeEvolution;
  bool get isListLoading => _isListLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get isConsultationsLoading => _isConsultationsLoading;
  bool get hasMore => _hasMore;
  String? get listError => _listError;
  String? get detailError => _detailError;
  String? get submitError => _submitError;
  String? get feedbackMessage => _feedbackMessage;
  bool get isDirty {
    final trimmedContent = content.trim();
    switch (_mode) {
      case PatientEvolutionViewMode.creating:
        final now = occurredAt;
        return trimmedContent.isNotEmpty ||
            originType != null ||
            consultationId != null ||
            now != null;
      case PatientEvolutionViewMode.editing:
        final active = _activeEvolution;
        if (active == null) {
          return false;
        }
        return trimmedContent != active.content.trim() ||
            originType != active.originType ||
            consultationId != active.consultationId ||
            occurredAt?.toIso8601String() != active.occurredAt.toIso8601String();
      case PatientEvolutionViewMode.reading:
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
      await Future.wait<void>(<Future<void>>[
        _loadConsultations(patientId),
        _loadFirstPage(patientId),
      ]);
    } finally {
      _isListLoading = false;
      notifyListeners();
    }
  }

  void resetForPatient(String patientId) {
    _patientId = patientId;
    _items = const <ClinicalEvolution>[];
    _consultations = const <ConsultationLinkOption>[];
    _comparisonIds = <String>{};
    _mode = PatientEvolutionViewMode.reading;
    _activeEvolution = null;
    _isListLoading = false;
    _isLoadingMore = false;
    _isSubmitting = false;
    _isConsultationsLoading = false;
    _hasMore = true;
    _page = 1;
    _listError = null;
    _detailError = null;
    _submitError = null;
    _feedbackMessage = null;
    occurredAt = null;
    originType = null;
    consultationId = null;
    content = '';
    notifyListeners();
  }

  Future<void> retryList() async {
    final patientId = _requirePatientId();
    await initializeForPatient(patientId);
  }

  Future<void> loadMore() async {
    final patientId = _requirePatientId();
    if (_isLoadingMore || !_hasMore || _isListLoading) {
      return;
    }
    _isLoadingMore = true;
    _listError = null;
    notifyListeners();
    try {
      final nextPage = _page + 1;
      final nextItems = await _api.listEvolutions(
        patientId: patientId,
        page: nextPage,
        pageSize: pageSize,
      );
      _page = nextPage;
      _items = <ClinicalEvolution>[..._items, ...nextItems];
      _hasMore = nextItems.length == pageSize;
    } on DioException catch (error) {
      _listError = _errorMessage(error, fallback: 'Falha ao carregar mais evoluções.');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> selectEvolution(String evolutionId) async {
    if (_activeEvolution?.id == evolutionId && _mode == PatientEvolutionViewMode.reading) {
      return;
    }
    _detailError = null;
    notifyListeners();
    try {
      final detail = await _api.getEvolution(evolutionId);
      _activeEvolution = detail;
      _mode = PatientEvolutionViewMode.reading;
      _applyFormFromEvolution(detail);
    } on DioException catch (error) {
      await _handleDetailError(error, evolutionId: evolutionId);
    }
    notifyListeners();
  }

  void startCreate() {
    _mode = PatientEvolutionViewMode.creating;
    _submitError = null;
    _detailError = null;
    _feedbackMessage = null;
    occurredAt = DateTime.now().toLocal();
    originType = null;
    consultationId = null;
    content = '';
    notifyListeners();
  }

  void startEdit() {
    final active = _activeEvolution;
    if (active == null) {
      return;
    }
    _mode = PatientEvolutionViewMode.editing;
    _submitError = null;
    _detailError = null;
    _feedbackMessage = null;
    _applyFormFromEvolution(active);
    notifyListeners();
  }

  void cancelEditing() {
    _submitError = null;
    _feedbackMessage = null;
    if (_activeEvolution != null) {
      _mode = PatientEvolutionViewMode.reading;
      _applyFormFromEvolution(_activeEvolution!);
    } else {
      _mode = PatientEvolutionViewMode.reading;
      occurredAt = null;
      originType = null;
      consultationId = null;
      content = '';
    }
    notifyListeners();
  }

  void updateOccurredAt(DateTime value) {
    occurredAt = value;
    notifyListeners();
  }

  void updateOriginType(String? value) {
    originType = value;
    notifyListeners();
  }

  void updateConsultationId(String? value) {
    consultationId = value?.trim().isEmpty == true ? null : value;
    notifyListeners();
  }

  void updateContent(String value) {
    content = value;
    notifyListeners();
  }

  bool toggleComparison(String evolutionId) {
    if (_comparisonIds.contains(evolutionId)) {
      _comparisonIds = <String>{..._comparisonIds}..remove(evolutionId);
      notifyListeners();
      return true;
    }
    if (_comparisonIds.length >= maxComparisons) {
      _feedbackMessage = 'Você pode comparar no máximo 3 evoluções.';
      notifyListeners();
      return false;
    }
    _comparisonIds = <String>{..._comparisonIds, evolutionId};
    _feedbackMessage = null;
    notifyListeners();
    return true;
  }

  bool isSelectedForComparison(String evolutionId) => _comparisonIds.contains(evolutionId);

  void clearFeedbackMessage() {
    if (_feedbackMessage == null) {
      return;
    }
    _feedbackMessage = null;
    notifyListeners();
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

    final patientId = _requirePatientId();
    final payload = ClinicalEvolutionUpsert(
      consultationId: consultationId,
      originType: originType!,
      content: content.trim(),
      occurredAt: occurredAt!,
    );

    _isSubmitting = true;
    _submitError = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final saved = switch (_mode) {
        PatientEvolutionViewMode.creating => await _api.createEvolution(
          patientId: patientId,
          payload: payload,
        ),
        PatientEvolutionViewMode.editing => await _api.updateEvolution(
          evolutionId: _activeEvolution!.id,
          payload: payload,
        ),
        PatientEvolutionViewMode.reading => null,
      };
      if (saved == null) {
        return false;
      }
      _upsertItem(saved);
      _activeEvolution = saved;
      final wasCreating = _mode == PatientEvolutionViewMode.creating;
      _mode = PatientEvolutionViewMode.reading;
      _applyFormFromEvolution(saved);
      _feedbackMessage = wasCreating ? 'Evolução criada.' : 'Evolução salva.';
      return true;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        await _handleDetailError(
          error,
          evolutionId: _activeEvolution?.id,
          fallbackMessage: 'A evolução não está mais disponível. A lista foi recarregada.',
        );
      } else {
        _submitError = _errorMessage(error, fallback: 'Falha ao salvar evolução.');
      }
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String? validateForm() {
    if (occurredAt == null) {
      return 'Informe a data e hora da ocorrência.';
    }
    if (originType == null || originType!.trim().isEmpty) {
      return 'Selecione a origem clínica.';
    }
    if (content.trim().isEmpty) {
      return 'Preencha o conteúdo clínico.';
    }
    return null;
  }

  Future<void> _loadFirstPage(String patientId) async {
    try {
      final items = await _api.listEvolutions(
        patientId: patientId,
        page: 1,
        pageSize: pageSize,
      );
      _items = items;
      _page = 1;
      _hasMore = items.length == pageSize;
      if (items.isNotEmpty) {
        final latest = await _api.getEvolution(items.first.id);
        _activeEvolution = latest;
        _mode = PatientEvolutionViewMode.reading;
        _applyFormFromEvolution(latest);
      }
    } on DioException catch (error) {
      _listError = _errorMessage(error, fallback: 'Falha ao carregar evoluções.');
    }
  }

  Future<void> _loadConsultations(String patientId) async {
    _isConsultationsLoading = true;
    notifyListeners();
    try {
      _consultations = await _api.listConsultations(patientId: patientId);
    } catch (_) {
      _consultations = const <ConsultationLinkOption>[];
    } finally {
      _isConsultationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> _handleDetailError(
    DioException error, {
    String? evolutionId,
    String? fallbackMessage,
  }) async {
    if (error.response?.statusCode == 404) {
      if (evolutionId != null) {
        _items = _items.where((item) => item.id != evolutionId).toList();
        _comparisonIds = <String>{..._comparisonIds}..remove(evolutionId);
        if (_activeEvolution?.id == evolutionId) {
          _activeEvolution = null;
        }
      }
      _detailError =
          fallbackMessage ??
          'A evolução solicitada não foi encontrada. A lista foi atualizada.';
      final patientId = _requirePatientId();
      await _loadFirstPage(patientId);
      if (evolutionId != null) {
        _items = _items.where((item) => item.id != evolutionId).toList();
        _comparisonIds = <String>{..._comparisonIds}..remove(evolutionId);
        if (_activeEvolution?.id == evolutionId) {
          _activeEvolution = null;
        }
      }
    } else {
      _detailError = _errorMessage(error, fallback: 'Falha ao carregar evolução.');
    }
  }

  void _upsertItem(ClinicalEvolution saved) {
    final updated = _items.where((item) => item.id != saved.id).toList()
      ..add(saved)
      ..sort((a, b) {
        final occurredCompare = b.occurredAt.compareTo(a.occurredAt);
        if (occurredCompare != 0) {
          return occurredCompare;
        }
        return (b.createdAt ?? DateTime(1900)).compareTo(a.createdAt ?? DateTime(1900));
      });
    _items = updated;
  }

  void _applyFormFromEvolution(ClinicalEvolution evolution) {
    occurredAt = evolution.occurredAt.toLocal();
    originType = evolution.originType;
    consultationId = evolution.consultationId;
    content = evolution.content;
  }

  String _requirePatientId() {
    final patientId = _patientId ?? _sessionController.selectedPatient?.id;
    if (patientId == null || patientId.isEmpty) {
      throw StateError('Paciente não selecionado para carregar evoluções.');
    }
    return patientId;
  }

  String _errorMessage(DioException error, {required String fallback}) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    final detail = switch (data) {
      Map<dynamic, dynamic>() when data['detail'] != null => data['detail'].toString(),
      _ when error.message != null && error.message!.trim().isNotEmpty => error.message!.trim(),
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
