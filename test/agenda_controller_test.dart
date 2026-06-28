import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/agenda/controllers/agenda_api.dart';
import 'package:prontuario_ui/features/agenda/controllers/agenda_controller.dart';
import 'package:prontuario_ui/features/agenda/models/agenda_calendar.dart';
import 'package:prontuario_ui/features/agenda/models/agenda_consultation.dart';

void main() {
  late _FakeSessionController sessionController;
  late _FakeAgendaApi api;
  late AgendaController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'session.access_token': 'token',
      'session.token_type': 'bearer',
      'session.expires_in': 3600,
      'session.email': 'doctor@example.com',
      'session.doctor_id': 'doctor-1',
    });
    sessionController = _FakeSessionController();
    await sessionController.restoreSession();
    api = _FakeAgendaApi();
    controller = AgendaController(
      sessionController: sessionController,
      api: api,
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 980,
    );
  });

  tearDown(() {
    controller.dispose();
    sessionController.dispose();
  });

  test('agenda opens in year mode and loads year interval by default', () async {
    await controller.initialize();

    expect(controller.viewMode, AgendaViewMode.year);
    expect(controller.interval.startAt, DateTime(2026));
    expect(controller.interval.endAt, DateTime(2027));
    expect(api.requests.single.$1, DateTime(2026));
    expect(api.requests.single.$2, DateTime(2027));
  });

  test('supports hierarchy transitions year month day month year', () async {
    await controller.initialize();

    await controller.openMonth(DateTime(2026, 6, 24));
    expect(controller.viewMode, AgendaViewMode.month);
    expect(controller.anchorDate, DateTime(2026, 6));

    await controller.openDay(DateTime(2026, 6, 24));
    expect(controller.viewMode, AgendaViewMode.day);
    expect(controller.anchorDate, DateTime(2026, 6, 24));

    await controller.zoomOut();
    expect(controller.viewMode, AgendaViewMode.month);
    expect(controller.anchorDate, DateTime(2026, 6));

    await controller.zoomOut();
    expect(controller.viewMode, AgendaViewMode.year);
    expect(controller.anchorDate, DateTime(2026));
  });

  test('zoom in follows year to month to day', () async {
    await controller.initialize();

    await controller.zoomIn();
    expect(controller.viewMode, AgendaViewMode.month);
    expect(controller.focusedDate, DateTime(2026, 6, 24));

    await controller.zoomIn();
    expect(controller.viewMode, AgendaViewMode.day);
    expect(controller.focusedDate, DateTime(2026, 6, 24));
  });

  test('go to today keeps current hierarchy level', () async {
    await controller.initialize();
    await controller.openMonth(DateTime(2026, 6, 24));
    await controller.goToToday();

    final today = normalizeAgendaDate(DateTime.now());
    expect(controller.viewMode, AgendaViewMode.month);
    expect(controller.focusedDate, today);
    expect(controller.anchorDate, DateTime(today.year, today.month));

    await controller.openDay(DateTime(2026, 6, 24));
    await controller.goToToday();
    expect(controller.viewMode, AgendaViewMode.day);
    expect(controller.anchorDate, today);
  });

  test('previous and next respect current mode semantics', () async {
    await controller.initialize();

    await controller.nextInterval();
    expect(controller.anchorDate, DateTime(2027));

    await controller.previousInterval();
    expect(controller.anchorDate, DateTime(2026));

    await controller.openMonth(DateTime(2026, 6, 24));
    await controller.nextInterval();
    expect(controller.anchorDate, DateTime(2026, 7));

    await controller.openDay(DateTime(2026, 6, 24));
    await controller.previousInterval();
    expect(controller.anchorDate, DateTime(2026, 6, 23));
  });

  test('preserves focused date across zoom transitions', () async {
    await controller.initialize();
    await controller.openMonth(DateTime(2026, 6, 24));
    expect(controller.focusedDate, DateTime(2026, 6, 24));

    await controller.zoomIn();
    expect(controller.focusedDate, DateTime(2026, 6, 24));

    await controller.zoomOut();
    expect(controller.focusedDate, DateTime(2026, 6, 24));
  });

  test('requires patient before submitting a new appointment', () async {
    controller.startCreate(startAt: DateTime(2026, 6, 24, 10));

    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Selecione um paciente para agendar.');
  });

  test('creates appointment and preserves draft after 422 failures', () async {
    controller.startCreate(startAt: DateTime(2026, 6, 24, 10));
    controller.selectFormPatient(
      const PatientContext(id: 'patient-1', name: 'Maria'),
    );
    controller.updateNotes('Levar exames');
    controller.updateChiefComplaint('Retorno');
    controller.updateConduct('Nova conduta');

    api.createError = DioException(
      requestOptions: RequestOptions(path: '/patients/patient-1/consultations'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(
          path: '/patients/patient-1/consultations',
        ),
        statusCode: 422,
        data: <String, dynamic>{'detail': 'validation'},
      ),
    );

    expect(await controller.submit(), isFalse);
    expect(
      controller.submitError,
      'Nao foi possivel salvar. Revise os dados informados.',
    );
    expect(controller.notes, 'Levar exames');
    expect(controller.chiefComplaint, 'Retorno');
    expect(controller.conduct, 'Nova conduta');

    api.createError = null;
    api.createdConsultation = _consultation(
      id: 'created',
      patientName: 'Maria',
      startAt: DateTime(2026, 6, 24, 10),
      endAt: DateTime(2026, 6, 24, 10, 30),
      notes: 'Levar exames',
      complaint: 'Retorno',
      conduct: 'Nova conduta',
    );

    expect(await controller.submit(), isTrue);
    expect(controller.activeConsultation?.id, 'created');
    expect(api.lastCreatePayload?.patientId, 'patient-1');
    expect(
      api.lastCreatePayload?.toJson()['scheduled_start_at'],
      DateTime(2026, 6, 24, 10).toUtc().toIso8601String(),
    );
    expect(api.lastCreatePayload?.toJson()['notes'], 'Levar exames');
  });

  test('updates active consultation status and opens patient context', () async {
    api.listResult = <AgendaConsultation>[
      _consultation(
        id: 'a-1',
        patientId: 'patient-9',
        patientName: 'Paula',
        startAt: DateTime(2026, 6, 24, 11),
        endAt: DateTime(2026, 6, 24, 11, 30),
      ),
    ];
    api.updatedConsultation = _consultation(
      id: 'a-1',
      patientId: 'patient-9',
      patientName: 'Paula',
      startAt: DateTime(2026, 6, 24, 11),
      endAt: DateTime(2026, 6, 24, 11, 30),
      status: AgendaConsultationStatus.cancelled,
    );

    await controller.initialize();
    controller.selectConsultation(controller.items.single);
    await controller.markCancelled();
    await controller.openPatientConsultation();

    expect(
      controller.activeConsultation?.status,
      AgendaConsultationStatus.cancelled,
    );
    expect(sessionController.selectedPatient?.id, 'patient-9');
    expect(sessionController.selectedPatient?.name, 'Paula');
  });
}

class _FakeSessionController extends AppSessionController {
  @override
  Future<List<PatientContext>> searchPatientsByName(String name) async {
    return const <PatientContext>[
      PatientContext(id: 'patient-1', name: 'Maria'),
      PatientContext(id: 'patient-9', name: 'Paula'),
    ];
  }

  @override
  Future<PatientContext> fetchPatientById(String patientId) async {
    return switch (patientId) {
      'patient-9' => const PatientContext(id: 'patient-9', name: 'Paula'),
      _ => const PatientContext(id: 'patient-1', name: 'Maria'),
    };
  }
}

class _FakeAgendaApi implements AgendaApi {
  List<AgendaConsultation> listResult = const <AgendaConsultation>[];
  List<(DateTime, DateTime, String?)> requests =
      <(DateTime, DateTime, String?)>[];
  AgendaConsultation? createdConsultation;
  AgendaConsultation? updatedConsultation;
  AgendaConsultationUpsert? lastCreatePayload;
  AgendaConsultationUpsert? lastUpdatePayload;
  DioException? createError;
  DioException? updateError;

  @override
  Future<AgendaConsultation> createConsultation({
    required String patientId,
    required AgendaConsultationUpsert payload,
  }) async {
    lastCreatePayload = payload;
    if (createError != null) {
      throw createError!;
    }
    return createdConsultation ??
        _consultation(
          id: 'created',
          patientId: patientId,
          startAt: payload.scheduledStartAt,
          endAt: payload.scheduledEndAt,
          status: payload.status,
          complaint: payload.chiefComplaint ?? '',
          conduct: payload.conduct ?? '',
        );
  }

  @override
  Future<List<AgendaConsultation>> listConsultations({
    required DateTime startAt,
    required DateTime endAt,
    String? status,
  }) async {
    requests.add((startAt, endAt, status));
    return listResult;
  }

  @override
  Future<AgendaConsultation> updateConsultation({
    required String consultationId,
    required AgendaConsultationUpsert payload,
  }) async {
    lastUpdatePayload = payload;
    if (updateError != null) {
      throw updateError!;
    }
    return updatedConsultation ??
        _consultation(
          id: consultationId,
          patientId: payload.patientId,
          startAt: payload.scheduledStartAt,
          endAt: payload.scheduledEndAt,
          status: payload.status,
          complaint: payload.chiefComplaint ?? '',
          conduct: payload.conduct ?? '',
        );
  }
}

AgendaConsultation _consultation({
  required String id,
  String patientId = 'patient-1',
  String patientName = 'Maria',
  required DateTime startAt,
  required DateTime endAt,
  AgendaConsultationStatus status = AgendaConsultationStatus.scheduled,
  String? notes,
  String complaint = 'Consulta',
  String conduct = 'Conduta',
}) {
  return AgendaConsultation(
    id: id,
    doctorId: 'doctor-1',
    patientId: patientId,
    patientName: patientName,
    consultationDate: startAt,
    scheduledStartAt: startAt,
    scheduledEndAt: endAt,
    status: status,
    notes: notes,
    chiefComplaint: complaint,
    physicalExam: 'Exame',
    conduct: conduct,
    createdAt: startAt,
  );
}
