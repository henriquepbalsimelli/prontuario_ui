import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:openapi/openapi.dart';

import '../../../app/session/app_session_controller.dart';
import '../models/clinical_evolution.dart';
import '../models/continuous_medication.dart';
import '../models/medical_history.dart';
import 'continuous_medications_api.dart';
import 'medical_histories_api.dart';
import 'patient_consultations_api.dart';

enum PatientConsultationViewMode { reading, creating, editing }

class PatientConsultationsController extends ChangeNotifier {
  PatientConsultationsController({
    required AppSessionController sessionController,
    PatientConsultationsApi? api,
    MedicalHistoriesApi? medicalHistoriesApi,
    ContinuousMedicationsApi? continuousMedicationsApi,
  }) : _sessionController = sessionController,
       _api =
           api ??
           DioPatientConsultationsApi(sessionController: sessionController),
       _medicalHistoriesApi =
           medicalHistoriesApi ??
           DioMedicalHistoriesApi(sessionController: sessionController),
       _continuousMedicationsApi =
           continuousMedicationsApi ??
           DioContinuousMedicationsApi(sessionController: sessionController);

  static const int pageSize = 20;
  static const int maxComparisons = 3;

  final AppSessionController _sessionController;
  final PatientConsultationsApi _api;
  final MedicalHistoriesApi _medicalHistoriesApi;
  final ContinuousMedicationsApi _continuousMedicationsApi;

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
  bool _isSnapshotsLoading = false;
  bool _isSubmitting = false;
  bool _hasMore = true;
  int _page = 1;
  String? _patientId;
  String? _listError;
  String? _detailError;
  String? _submitError;
  String? _feedbackMessage;
  String? _highlightedConsultationId;
  MedicalHistory? _activeMedicalHistory;
  List<MedicalHistory> _historyItems = const <MedicalHistory>[];
  List<ContinuousMedication> _loadedContinuousMedications =
      const <ContinuousMedication>[];
  List<ContinuousMedicationDraft> _continuousMedicationDrafts =
      const <ContinuousMedicationDraft>[];
  int _medicationSnapshotVersion = 0;

  DateTime? consultationDate;
  String diagnosis = '';
  String notes = '';
  String chiefComplaint = '';
  String physicalExam = '';
  String conduct = '';
  String antecedents = '';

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
  bool get isSnapshotsLoading => _isSnapshotsLoading;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _hasMore;
  String? get listError => _listError;
  String? get detailError => _detailError;
  String? get submitError => _submitError;
  String? get feedbackMessage => _feedbackMessage;
  String? get highlightedConsultationId => _highlightedConsultationId;
  List<MedicalHistory> get historyItems => List.unmodifiable(_historyItems);
  MedicalHistory? get activeMedicalHistory => _activeMedicalHistory;
  List<ContinuousMedicationDraft> get continuousMedicationDrafts =>
      List.unmodifiable(_continuousMedicationDrafts);
  int get medicationSnapshotVersion => _medicationSnapshotVersion;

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
            conduct.trim().isNotEmpty ||
            antecedents.trim().isNotEmpty;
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
            conduct.trim() != (active.conduct ?? '').trim() ||
            antecedents.trim() != (_activeMedicalHistory?.body ?? '').trim();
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
    _isSnapshotsLoading = false;
    _isSubmitting = false;
    _hasMore = true;
    _page = 1;
    _listError = null;
    _detailError = null;
    _submitError = null;
    _feedbackMessage = null;
    _highlightedConsultationId = null;
    _activeMedicalHistory = null;
    _historyItems = const <MedicalHistory>[];
    _loadedContinuousMedications = const <ContinuousMedication>[];
    _setMedicationSnapshotDrafts(const <ContinuousMedicationDraft>[]);
    consultationDate = null;
    diagnosis = '';
    notes = '';
    chiefComplaint = '';
    physicalExam = '';
    conduct = '';
    antecedents = '';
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
      await _loadConsultationSnapshots(consultationId);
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
    _activeMedicalHistory = null;
    _historyItems = const <MedicalHistory>[];
    _loadedContinuousMedications = const <ContinuousMedication>[];
    consultationDate = DateTime.now().toLocal();
    diagnosis = '';
    notes = '';
    chiefComplaint = '';
    physicalExam = '';
    conduct = '';
    antecedents = '';
    _setMedicationSnapshotDrafts(const <ContinuousMedicationDraft>[]);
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
    _applySnapshotDrafts();
    notifyListeners();
  }

  void cancelEditing() {
    _submitError = null;
    _feedbackMessage = null;
    if (_activeConsultation != null) {
      _mode = PatientConsultationViewMode.reading;
      _applyForm(_activeConsultation!);
      _applySnapshotDrafts();
    } else {
      _mode = PatientConsultationViewMode.reading;
      consultationDate = null;
      notes = '';
      chiefComplaint = '';
      physicalExam = '';
      conduct = '';
      antecedents = '';
      _linkedEvolutions = const <ClinicalEvolution>[];
      _setMedicationSnapshotDrafts(const <ContinuousMedicationDraft>[]);
    }
    notifyListeners();
  }

  void updateConsultationDate(DateTime? value, {bool notify = true}) {
    consultationDate = value;
    if (notify) {
      notifyListeners();
    }
  }

  void updateChiefComplaint(String value, {bool notify = true}) {
    chiefComplaint = value;
    if (notify) {
      notifyListeners();
    }
  }

  void updateDiagnosis(String value, {bool notify = true}) {
    diagnosis = value;
    if (notify) {
      notifyListeners();
    }
  }

  void updateNotes(String value, {bool notify = true}) {
    notes = value;
    if (notify) {
      notifyListeners();
    }
  }

  void updatePhysicalExam(String value, {bool notify = true}) {
    physicalExam = value;
    if (notify) {
      notifyListeners();
    }
  }

  void updateConduct(String value, {bool notify = true}) {
    conduct = value;
    if (notify) {
      notifyListeners();
    }
  }

  void updateAntecedents(String value, {bool notify = true}) {
    antecedents = value;
    if (notify) {
      notifyListeners();
    }
  }

  void setMedicationDrafts(
    List<ContinuousMedicationDraft> drafts, {
    bool notify = true,
  }) {
    _continuousMedicationDrafts = List<ContinuousMedicationDraft>.unmodifiable(
      drafts,
    );
    if (notify) {
      notifyListeners();
    }
  }

  void addMedicationDraft() {
    setMedicationDrafts(<ContinuousMedicationDraft>[
      ..._continuousMedicationDrafts,
      ContinuousMedicationDraft(
        draftKey: 'draft-${_continuousMedicationDrafts.length}',
        name: '',
        active: true,
      ),
    ]);
  }

  void updateMedicationDraft(
    int index, {
    String? name,
    String? dosage,
    String? notes,
    bool? active,
  }) {
    if (index < 0 || index >= _continuousMedicationDrafts.length) {
      return;
    }
    final updated = _continuousMedicationDrafts[index].copyWith(
      name: name,
      dosage: dosage,
      notes: notes,
      active: active,
    );
    final next = [..._continuousMedicationDrafts];
    next[index] = updated;
    setMedicationDrafts(next);
  }

  void removeMedicationDraft(int index) {
    if (index < 0 || index >= _continuousMedicationDrafts.length) {
      return;
    }
    setMedicationDrafts([
      for (var i = 0; i < _continuousMedicationDrafts.length; i++)
        if (i != index) _continuousMedicationDrafts[i],
    ]);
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

  String? validateForm({List<ContinuousMedicationDraft>? medicationDrafts}) {
    final value = consultationDate;
    if (value != null && value.year < 1900) {
      return 'Informe uma data válida para a consulta.';
    }
    for (final item in medicationDrafts ?? _continuousMedicationDrafts) {
      if (!item.isMeaningful) {
        continue;
      }
      if (item.name.trim().isEmpty) {
        return 'Preencha o nome da medicação de uso contínuo.';
      }
    }
    return null;
  }

  Future<bool> submit({
    List<ContinuousMedicationDraft>? medicationDrafts,
  }) async {
    if (_isSubmitting) {
      return false;
    }
    final effectiveMedicationDrafts =
        medicationDrafts ?? _continuousMedicationDrafts;
    final validationError = validateForm(
      medicationDrafts: effectiveMedicationDrafts,
    );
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
      final payload = ConsultationUpsertPayload(
        consultationDate: consultationDate?.toDate(),
        diagnosis: _normalizeNullable(diagnosis),
        notes: _normalizeNullable(notes),
        chiefComplaint: _normalizeNullable(chiefComplaint),
        physicalExam: _normalizeNullable(physicalExam),
        conduct: _normalizeNullable(conduct),
        medicalHistoryBody: antecedents.trim(),
        continuousMedications:
            _meaningfulMedicationDrafts(effectiveMedicationDrafts).map((item) {
              return ConsultationMedicationPayload(
                id: item.id,
                name: item.name.trim(),
                dosage: item.dosage,
                notes: item.notes,
                active: item.active,
              );
            }).toList(),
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
      await _loadConsultationSnapshots(saved.id);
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
    } catch (error) {
      _submitError = error.toString();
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

  Future<void> _loadConsultationSnapshots(String consultationId) async {
    final patientId = _requirePatientId();
    _isSnapshotsLoading = true;
    _submitError = null;
    notifyListeners();
    try {
      final histories = await _medicalHistoriesApi.listHistories(
        patientId: patientId,
        consultationId: consultationId,
      );
      final medications = await _continuousMedicationsApi.listMedications(
        patientId: patientId,
        consultationId: consultationId,
      );
      _historyItems = histories;
      _activeMedicalHistory = _pickLatestHistory(histories);
      _loadedContinuousMedications = _sortMedications(medications);
      _applySnapshotDrafts();
    } on DioException catch (error) {
      _historyItems = const <MedicalHistory>[];
      _activeMedicalHistory = null;
      _loadedContinuousMedications = const <ContinuousMedication>[];
      antecedents = '';
      _setMedicationSnapshotDrafts(const <ContinuousMedicationDraft>[]);
      _submitError = _errorMessage(
        error,
        fallback: 'Falha ao carregar antecedentes e medicações da consulta.',
      );
    } finally {
      _isSnapshotsLoading = false;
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
          _activeMedicalHistory = null;
          _historyItems = const <MedicalHistory>[];
          _loadedContinuousMedications = const <ContinuousMedication>[];
          _setMedicationSnapshotDrafts(const <ContinuousMedicationDraft>[]);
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

  void _applySnapshotDrafts() {
    antecedents = _activeMedicalHistory?.body ?? '';
    _setMedicationSnapshotDrafts(
      _loadedContinuousMedications
          .map(ContinuousMedicationDraft.fromMedication)
          .toList(),
    );
  }

  void _setMedicationSnapshotDrafts(List<ContinuousMedicationDraft> drafts) {
    _continuousMedicationDrafts = List<ContinuousMedicationDraft>.unmodifiable(
      drafts,
    );
    _medicationSnapshotVersion++;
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
      await _loadConsultationSnapshots(saved.id);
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

  String _requirePatientId() {
    final patientId = _patientId;
    if (patientId == null || patientId.isEmpty) {
      throw StateError('Paciente não selecionado.');
    }
    return patientId;
  }

  String? _normalizeNullable(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }

  String _errorMessage(DioException error, {required String fallback}) {
    if (error.response?.statusCode == 422) {
      return 'Não foi possível salvar. Revise os dados informados.';
    }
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

  List<ConsultationResponse> _sortConsultations(
    List<ConsultationResponse> items,
  ) {
    final sorted = [...items];
    sorted.sort((a, b) {
      final dateA = a.consultationDate?.toDateTime();
      final dateB = b.consultationDate?.toDateTime();
      final dateCompare = (dateB ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(dateA ?? DateTime.fromMillisecondsSinceEpoch(0));
      if (dateCompare != 0) {
        return dateCompare;
      }
      return (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
        a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
    });
    return sorted;
  }

  MedicalHistory? _pickLatestHistory(List<MedicalHistory> items) {
    if (items.isEmpty) {
      return null;
    }
    final sorted = [...items];
    sorted.sort((a, b) {
      return (b.updatedAt ??
              b.createdAt ??
              DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(
            a.updatedAt ??
                a.createdAt ??
                DateTime.fromMillisecondsSinceEpoch(0),
          );
    });
    return sorted.first;
  }

  List<ContinuousMedication> _sortMedications(
    List<ContinuousMedication> items,
  ) {
    final sorted = [...items];
    sorted.sort((a, b) {
      if (a.isActive != b.isActive) {
        return a.isActive ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }

  List<ContinuousMedicationDraft> _meaningfulMedicationDrafts(
    List<ContinuousMedicationDraft> items,
  ) {
    return items
        .where((item) => item.isMeaningful)
        .map(
          (item) => ContinuousMedicationDraft(
            draftKey: item.draftKey,
            id: item.id,
            name: item.name.trim(),
            dosage: _normalizeNullable(item.dosage),
            notes: _normalizeNullable(item.notes),
            active: item.active,
          ),
        )
        .toList();
  }
}
