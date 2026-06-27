import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    AgendaDensity initialDensity = AgendaDensity.padrao,
    double initialViewportWidth = agendaDefaultViewportWidth,
  }) : _sessionController = sessionController,
       _api = api ?? DioAgendaApi(sessionController: sessionController),
       _density = initialDensity,
       _viewportWidth = initialViewportWidth,
       _interval = buildAgendaInterval(
         anchorDate: initialDate ?? DateTime.now(),
         layout: buildAgendaViewportLayout(
           viewportWidth: initialViewportWidth,
           density: initialDensity,
         ),
       );

  static const _densityPreferenceKey = 'preferences.agenda_density';

  final AppSessionController _sessionController;
  final AgendaApi _api;

  AgendaDensity _density;
  double _viewportWidth;
  AgendaCalendarInterval _interval;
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
  AgendaDensity get density => _density;
  double get viewportWidth => _viewportWidth;
  AgendaViewportLayout get viewportLayout => buildAgendaViewportLayout(
    viewportWidth: _viewportWidth,
    density: _density,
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

  DateTime? get scheduledEndAt {
    final start = _scheduledStartAt;
    if (start == null) {
      return null;
    }
    return start.add(Duration(minutes: _durationMinutes));
  }

  Future<void> initialize() async {
    await _restoreDensityPreference();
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
    _interval = buildAgendaInterval(
      anchorDate: _interval.isMonthly
          ? DateTime(
              _interval.anchorDate.year,
              _interval.anchorDate.month - _interval.monthCount,
            )
          : _interval.anchorDate.subtract(Duration(days: _interval.dayCount)),
      layout: viewportLayout,
    );
    await loadInterval();
  }

  Future<void> nextInterval() async {
    _interval = buildAgendaInterval(
      anchorDate: _interval.isMonthly
          ? DateTime(
              _interval.anchorDate.year,
              _interval.anchorDate.month + _interval.monthCount,
            )
          : _interval.anchorDate.add(Duration(days: _interval.dayCount)),
      layout: viewportLayout,
    );
    await loadInterval();
  }

  Future<void> goToToday() async {
    _interval = buildAgendaInterval(
      anchorDate: DateTime.now(),
      layout: viewportLayout,
    );
    await loadInterval();
  }

  Future<void> jumpToDate(DateTime value) async {
    _interval = buildAgendaInterval(anchorDate: value, layout: viewportLayout);
    await loadInterval();
  }

  Future<void> jumpToMonth(int month) async {
    final current = _interval.anchorDate;
    await jumpToDate(DateTime(current.year, month, 1));
  }

  Future<void> zoomIntoMonth(DateTime month) async {
    _density = AgendaDensity.compacta;
    await _persistDensityPreference();
    _interval = buildAgendaInterval(anchorDate: month, layout: viewportLayout);
    notifyListeners();
    await loadInterval();
  }

  Future<void> updateDensity(AgendaDensity density) async {
    if (_density == density) {
      return;
    }
    _density = density;
    _rebuildInterval();
    notifyListeners();
    await _persistDensityPreference();
    await loadInterval();
  }

  Future<void> zoomInDensity() async {
    if (_density.index >= AgendaDensity.values.length - 1) {
      return;
    }
    await updateDensity(AgendaDensity.values[_density.index + 1]);
  }

  Future<void> zoomOutDensity() async {
    if (_density.index <= 0) {
      return;
    }
    await updateDensity(AgendaDensity.values[_density.index - 1]);
  }

  Future<void> resetDensity() async {
    await updateDensity(AgendaDensity.padrao);
  }

  Future<void> updateViewportWidth(double width) async {
    if (!width.isFinite || width <= 0) {
      return;
    }
    if ((_viewportWidth - width).abs() < 1) {
      return;
    }
    final previousDayCount = viewportLayout.dayCount;
    _viewportWidth = width;
    final nextDayCount = viewportLayout.dayCount;
    if (previousDayCount == nextDayCount) {
      return;
    }
    _rebuildInterval();
    notifyListeners();
    await loadInterval();
  }

  void selectConsultation(AgendaConsultation consultation) {
    _activeConsultation = consultation;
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
    _activeConsultation = null;
    _formMode = AgendaFormMode.creating;
    _submitError = null;
    _patientSearchError = null;
    _patientResults = const <PatientContext>[];
    _selectedPatient = null;
    _scheduledStartAt = startAt ?? _defaultStartAt();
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

  void _rebuildInterval() {
    _interval = buildAgendaInterval(
      anchorDate: _interval.anchorDate,
      layout: viewportLayout,
    );
  }

  Future<void> _restoreDensityPreference() async {
    final preferences = await SharedPreferences.getInstance();
    final savedName = preferences.getString(_densityPreferenceKey);
    for (final density in AgendaDensity.values) {
      if (density.name == savedName) {
        _density = density;
        break;
      }
    }
  }

  Future<void> _persistDensityPreference() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_densityPreferenceKey, _density.name);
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
}
