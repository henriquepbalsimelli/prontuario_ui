import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../app/session/app_session_controller.dart';
import '../../../app/session/patient_context.dart';
import '../models/agenda_calendar.dart';
import '../models/agenda_consultation.dart';
import 'agenda_api.dart';

enum AgendaFormMode { creating, editing }

class AgendaController extends ChangeNotifier {
  AgendaController({
    required AppSessionController sessionController,
    AgendaApi? api,
    DateTime? initialDate,
    AgendaViewMode initialViewMode = AgendaViewMode.year,
    double initialViewportWidth = agendaDefaultViewportWidth,
  }) : _sessionController = sessionController,
       _api = api ?? DioAgendaApi(sessionController: sessionController),
       _viewMode = initialViewMode,
       _viewportWidth = initialViewportWidth {
    final seedDate = normalizeAgendaDate(initialDate ?? DateTime.now());
    _anchorDate = _anchorForMode(seedDate, initialViewMode);
    _selectedDate = seedDate;
    _interval = buildAgendaInterval(
      mode: initialViewMode,
      anchorDate: _anchorDate,
      focusedDate: _selectedDate,
    );
  }

  final AppSessionController _sessionController;
  final AgendaApi _api;

  late AgendaViewMode _viewMode;
  late DateTime _anchorDate;
  DateTime? _selectedDate;
  double _viewportWidth;
  late AgendaCalendarInterval _interval;
  List<AgendaConsultation> _items = const <AgendaConsultation>[];
  AgendaConsultation? _activeConsultation;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isSearchingPatients = false;
  String? _loadError;
  String? _submitError;
  String? _patientSearchError;
  String? _feedbackMessage;
  AgendaFormMode _formMode = AgendaFormMode.creating;

  PatientContext? _selectedPatient;
  List<PatientContext> _patientResults = const <PatientContext>[];
  DateTime? _scheduledStartAt;
  int _durationMinutes = 30;
  AgendaConsultationStatus _status = AgendaConsultationStatus.scheduled;
  String _notes = '';
  String _chiefComplaint = '';
  String _physicalExam = '';
  String _conduct = '';

  AgendaCalendarInterval get interval => _interval;
  AgendaViewMode get viewMode => _viewMode;
  DateTime get anchorDate => _anchorDate;
  DateTime get focusedDate =>
      normalizeAgendaDate(_selectedDate ?? _interval.focusedDate);
  List<AgendaConsultation> get items => List.unmodifiable(_items);
  AgendaConsultation? get activeConsultation => _activeConsultation;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get isSearchingPatients => _isSearchingPatients;
  String? get loadError => _loadError;
  String? get submitError => _submitError;
  String? get patientSearchError => _patientSearchError;
  String? get feedbackMessage => _feedbackMessage;
  AgendaFormMode get formMode => _formMode;
  double get viewportWidth => _viewportWidth;
  AgendaViewportLayout get viewportLayout => buildAgendaViewportLayout(
    viewportWidth: _viewportWidth,
    mode: _viewMode,
  );
  PatientContext? get selectedPatient => _selectedPatient;
  List<PatientContext> get patientResults => List.unmodifiable(_patientResults);
  DateTime? get scheduledStartAt => _scheduledStartAt;
  int get durationMinutes => _durationMinutes;
  AgendaConsultationStatus get status => _status;
  String get notes => _notes;
  String get chiefComplaint => _chiefComplaint;
  String get physicalExam => _physicalExam;
  String get conduct => _conduct;

  bool get canZoomIn => _viewMode != AgendaViewMode.day;
  bool get canZoomOut => _viewMode != AgendaViewMode.year;
  bool get canGoBackInHierarchy => _viewMode != AgendaViewMode.year;

  DateTime? get scheduledEndAt {
    final start = _scheduledStartAt;
    if (start == null) {
      return null;
    }
    return start.add(Duration(minutes: _durationMinutes));
  }

  Future<void> initialize() async {
    _rebuildInterval();
    await loadInterval();
  }

  Future<void> loadInterval() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final items = await _api.listConsultations(
        startAt: _interval.startAt,
        endAt: _interval.endAt,
      );
      _items = _sortItems(await _populatePatientNames(items));
      _syncActiveConsultation();
    } on DioException catch (error) {
      _loadError = _errorMessage(error, fallback: 'Falha ao carregar agenda.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    await loadInterval();
  }

  Future<void> previousInterval() async {
    await _moveInterval(-1);
  }

  Future<void> nextInterval() async {
    await _moveInterval(1);
  }

  Future<void> goToToday() async {
    final today = normalizeAgendaDate(DateTime.now());
    _selectedDate = today;
    _anchorDate = _anchorForMode(today, _viewMode);
    _rebuildInterval();
    notifyListeners();
    await loadInterval();
  }

  Future<void> openYear([DateTime? focus]) async {
    final target = normalizeAgendaDate(focus ?? focusedDate);
    _viewMode = AgendaViewMode.year;
    _selectedDate = target;
    _anchorDate = normalizeAgendaYear(target);
    _rebuildInterval();
    notifyListeners();
    await loadInterval();
  }

  Future<void> openMonth(DateTime month) async {
    final target = normalizeAgendaDate(month);
    _viewMode = AgendaViewMode.month;
    _selectedDate = target;
    _anchorDate = normalizeAgendaMonth(target);
    _rebuildInterval();
    notifyListeners();
    await loadInterval();
  }

  Future<void> openDay(DateTime day) async {
    final target = normalizeAgendaDate(day);
    _viewMode = AgendaViewMode.day;
    _selectedDate = target;
    _anchorDate = target;
    _rebuildInterval();
    notifyListeners();
    await loadInterval();
  }

  Future<void> goBackHierarchy() async {
    switch (_viewMode) {
      case AgendaViewMode.year:
        return;
      case AgendaViewMode.month:
        await openYear(focusedDate);
      case AgendaViewMode.day:
        await openMonth(focusedDate);
    }
  }

  Future<void> zoomIn() async {
    switch (_viewMode) {
      case AgendaViewMode.year:
        await openMonth(focusedDate);
      case AgendaViewMode.month:
        await openDay(focusedDate);
      case AgendaViewMode.day:
        return;
    }
  }

  Future<void> zoomOut() async {
    switch (_viewMode) {
      case AgendaViewMode.year:
        return;
      case AgendaViewMode.month:
        await openYear(focusedDate);
      case AgendaViewMode.day:
        await openMonth(focusedDate);
    }
  }

  Future<void> updateViewportWidth(double width) async {
    if (!width.isFinite || width <= 0) {
      return;
    }
    if ((_viewportWidth - width).abs() < 1) {
      return;
    }
    _viewportWidth = width;
    notifyListeners();
  }

  void selectConsultation(AgendaConsultation consultation) {
    _activeConsultation = consultation;
    _selectedDate = consultation.effectiveStartAt == null
        ? _selectedDate
        : normalizeAgendaDate(consultation.effectiveStartAt!);
    notifyListeners();
  }

  void clearActiveConsultation() {
    if (_activeConsultation == null) {
      return;
    }
    _activeConsultation = null;
    notifyListeners();
  }

  void startCreate({DateTime? startAt}) {
    final defaultStartAt = startAt ?? _defaultStartAt();
    _activeConsultation = null;
    _formMode = AgendaFormMode.creating;
    _submitError = null;
    _patientSearchError = null;
    _patientResults = const <PatientContext>[];
    _selectedPatient = null;
    _scheduledStartAt = defaultStartAt;
    _selectedDate = normalizeAgendaDate(defaultStartAt);
    _durationMinutes = 30;
    _status = AgendaConsultationStatus.scheduled;
    _notes = '';
    _chiefComplaint = '';
    _physicalExam = '';
    _conduct = '';
    notifyListeners();
  }

  void startEdit(AgendaConsultation consultation) {
    _formMode = AgendaFormMode.editing;
    _activeConsultation = consultation;
    _submitError = null;
    _patientSearchError = null;
    _patientResults = const <PatientContext>[];
    _selectedPatient = PatientContext(
      id: consultation.patientId,
      name: consultation.displayPatientName,
    );
    _scheduledStartAt = consultation.effectiveStartAt;
    _selectedDate = consultation.effectiveStartAt == null
        ? _selectedDate
        : normalizeAgendaDate(consultation.effectiveStartAt!);
    _durationMinutes =
        consultation.effectiveStartAt != null &&
            consultation.effectiveEndAt != null
        ? consultation.effectiveEndAt!
              .difference(consultation.effectiveStartAt!)
              .inMinutes
        : 30;
    _status = consultation.status;
    _notes = consultation.notes ?? '';
    _chiefComplaint = consultation.chiefComplaint ?? '';
    _physicalExam = consultation.physicalExam ?? '';
    _conduct = consultation.conduct ?? '';
    notifyListeners();
  }

  Future<void> searchPatients(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      _patientResults = const <PatientContext>[];
      _patientSearchError = null;
      notifyListeners();
      return;
    }

    _isSearchingPatients = true;
    _patientSearchError = null;
    _patientResults = const <PatientContext>[];
    notifyListeners();
    try {
      _patientResults = await _sessionController.searchPatientsByName(
        normalized,
      );
    } catch (error) {
      _patientSearchError = error.toString();
      _patientResults = const <PatientContext>[];
    } finally {
      _isSearchingPatients = false;
      notifyListeners();
    }
  }

  void selectFormPatient(PatientContext patient) {
    _selectedPatient = patient;
    notifyListeners();
  }

  void updateScheduledStartAt(DateTime value) {
    _scheduledStartAt = value;
    _selectedDate = normalizeAgendaDate(value);
    notifyListeners();
  }

  void updateDurationMinutes(int value) {
    _durationMinutes = value;
    notifyListeners();
  }

  void updateStatus(AgendaConsultationStatus value) {
    _status = value;
    notifyListeners();
  }

  void updateNotes(String value) {
    _notes = value;
    notifyListeners();
  }

  void updateChiefComplaint(String value) {
    _chiefComplaint = value;
    notifyListeners();
  }

  void updatePhysicalExam(String value) {
    _physicalExam = value;
    notifyListeners();
  }

  void updateConduct(String value) {
    _conduct = value;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (_isSubmitting) {
      return false;
    }
    final validation = validateForm();
    if (validation != null) {
      _submitError = validation;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _submitError = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final payload = AgendaConsultationUpsert(
        patientId: _selectedPatient!.id,
        scheduledStartAt: _scheduledStartAt!,
        scheduledEndAt: scheduledEndAt!,
        status: _status,
        notes: _normalizeNullable(_notes),
        chiefComplaint: _normalizeNullable(_chiefComplaint),
        physicalExam: _normalizeNullable(_physicalExam),
        conduct: _normalizeNullable(_conduct),
      );

      final saved = switch (_formMode) {
        AgendaFormMode.creating => await _api.createConsultation(
          patientId: payload.patientId,
          payload: payload,
        ),
        AgendaFormMode.editing => await _api.updateConsultation(
          consultationId: _activeConsultation!.id,
          payload: payload,
        ),
      };

      final savedWithPatient = saved.copyWith(
        patientName: _selectedPatient!.name,
      );
      _upsertItem(savedWithPatient);
      _activeConsultation = savedWithPatient;
      if (savedWithPatient.effectiveStartAt != null) {
        _selectedDate = normalizeAgendaDate(savedWithPatient.effectiveStartAt!);
      }
      _feedbackMessage = _formMode == AgendaFormMode.creating
          ? 'Agendamento criado.'
          : 'Agendamento salvo.';
      notifyListeners();
      return true;
    } on DioException catch (error) {
      _submitError = _errorMessage(
        error,
        fallback: 'Falha ao salvar agendamento.',
      );
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> markCancelled() async {
    await _updateActiveStatus(AgendaConsultationStatus.cancelled);
  }

  Future<void> markCompleted() async {
    await _updateActiveStatus(AgendaConsultationStatus.completed);
  }

  Future<void> openPatientConsultation() async {
    final active = _activeConsultation;
    if (active == null) {
      return;
    }
    final patient = await _sessionController.fetchPatientById(active.patientId);
    await _sessionController.selectPatient(patient);
  }

  void clearFeedbackMessage() {
    if (_feedbackMessage == null) {
      return;
    }
    _feedbackMessage = null;
    notifyListeners();
  }

  String? validateForm() {
    if (_selectedPatient == null) {
      return 'Selecione um paciente para agendar.';
    }
    if (_scheduledStartAt == null) {
      return 'Informe a data e hora do agendamento.';
    }
    final end = scheduledEndAt;
    if (end == null || !end.isAfter(_scheduledStartAt!)) {
      return 'Informe uma duracao valida para o agendamento.';
    }
    return null;
  }

  Future<void> _moveInterval(int offset) async {
    final nextFocus = shiftAgendaFocus(
      value: focusedDate,
      mode: _viewMode,
      offset: offset,
    );
    _selectedDate = nextFocus;
    _anchorDate = _anchorForMode(nextFocus, _viewMode);
    _rebuildInterval();
    notifyListeners();
    await loadInterval();
  }

  void _rebuildInterval() {
    _interval = buildAgendaInterval(
      mode: _viewMode,
      anchorDate: _anchorDate,
      focusedDate: _selectedDate,
    );
  }

  Future<void> _updateActiveStatus(AgendaConsultationStatus status) async {
    final active = _activeConsultation;
    if (active == null || _isSubmitting) {
      return;
    }
    _isSubmitting = true;
    _submitError = null;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final startAt = active.effectiveStartAt;
      final endAt = active.effectiveEndAt;
      if (startAt == null || endAt == null) {
        throw StateError('Consulta sem horario agendado.');
      }
      final saved = await _api.updateConsultation(
        consultationId: active.id,
        payload: AgendaConsultationUpsert(
          patientId: active.patientId,
          scheduledStartAt: startAt,
          scheduledEndAt: endAt,
          status: status,
          notes: active.notes,
          chiefComplaint: active.chiefComplaint,
          physicalExam: active.physicalExam,
          conduct: active.conduct,
        ),
      );
      final savedWithPatient = saved.copyWith(patientName: active.patientName);
      _upsertItem(savedWithPatient);
      _activeConsultation = savedWithPatient;
      if (savedWithPatient.effectiveStartAt != null) {
        _selectedDate = normalizeAgendaDate(savedWithPatient.effectiveStartAt!);
      }
      _feedbackMessage = status == AgendaConsultationStatus.cancelled
          ? 'Agendamento cancelado.'
          : 'Agendamento marcado como realizado.';
    } on DioException catch (error) {
      _submitError = _errorMessage(
        error,
        fallback: 'Falha ao atualizar o status do agendamento.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _upsertItem(AgendaConsultation saved) {
    _items = _sortItems(<AgendaConsultation>[
      ..._items.where((item) => item.id != saved.id),
      saved,
    ]);
  }

  Future<List<AgendaConsultation>> _populatePatientNames(
    List<AgendaConsultation> items,
  ) async {
    final cache = <String, PatientContext>{};
    final selectedPatient = _sessionController.selectedPatient;
    if (selectedPatient != null) {
      cache[selectedPatient.id] = selectedPatient;
    }

    final missingIds = items
        .where((item) => (item.patientName?.trim().isEmpty ?? true))
        .map((item) => item.patientId)
        .toSet()
        .toList();

    if (missingIds.isEmpty) {
      return items;
    }

    final resolvedPatients = await Future.wait(
      missingIds.map((patientId) async {
        if (cache.containsKey(patientId)) {
          return cache[patientId];
        }
        try {
          final patient = await _sessionController.fetchPatientById(patientId);
          cache[patientId] = patient;
          return patient;
        } catch (_) {
          return null;
        }
      }),
    );

    for (final patient in resolvedPatients) {
      if (patient != null) {
        cache[patient.id] = patient;
      }
    }

    return items.map((item) {
      final patient = cache[item.patientId];
      if (patient == null || patient.name.trim().isEmpty) {
        return item;
      }
      return item.copyWith(patientName: patient.name);
    }).toList();
  }

  void _syncActiveConsultation() {
    final activeId = _activeConsultation?.id;
    if (activeId == null) {
      return;
    }
    for (final item in _items) {
      if (item.id == activeId) {
        _activeConsultation = item;
        return;
      }
    }
    _activeConsultation = null;
  }

  List<AgendaConsultation> _sortItems(List<AgendaConsultation> items) {
    final sorted = items.toList();
    sorted.sort((a, b) {
      final aStart = a.effectiveStartAt ?? DateTime(1900);
      final bStart = b.effectiveStartAt ?? DateTime(1900);
      final startCompare = aStart.compareTo(bStart);
      if (startCompare != 0) {
        return startCompare;
      }
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  DateTime _defaultStartAt() {
    final now = DateTime.now().toLocal();
    final normalized = DateTime(now.year, now.month, now.day, now.hour, 0);
    final minuteBucket = now.minute < 30 ? 30 : 60;
    final start = normalized.add(Duration(minutes: minuteBucket));
    return start.hour < agendaStartHour
        ? DateTime(start.year, start.month, start.day, agendaStartHour)
        : start;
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
      return 'Nao foi possivel salvar. Revise os dados informados.';
    }
    if (statusCode == 404) {
      return 'O agendamento solicitado nao foi encontrado.';
    }
    return 'Erro $statusCode: $detail';
  }

  static DateTime _anchorForMode(DateTime value, AgendaViewMode mode) {
    return switch (mode) {
      AgendaViewMode.year => normalizeAgendaYear(value),
      AgendaViewMode.month => normalizeAgendaMonth(value),
      AgendaViewMode.day => normalizeAgendaDate(value),
    };
  }
}
