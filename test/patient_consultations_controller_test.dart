import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openapi/openapi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_consultations_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_consultations_controller.dart';
import 'package:prontuario_ui/features/prontuario/models/clinical_evolution.dart';

void main() {
  late AppSessionController sessionController;
  late _FakePatientConsultationsApi api;
  late PatientConsultationsController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'session.access_token': 'token',
      'session.token_type': 'bearer',
      'session.expires_in': 3600,
      'session.email': 'doctor@example.com',
      'session.doctor_id': 'doctor-1',
    });
    sessionController = AppSessionController();
    await sessionController.restoreSession();
    await sessionController.selectPatient(
      const PatientContext(id: 'patient-1', name: 'Maria'),
    );
    api = _FakePatientConsultationsApi();
    controller = PatientConsultationsController(
      sessionController: sessionController,
      api: api,
    );
  });

  tearDown(() {
    controller.dispose();
    sessionController.dispose();
  });

  test('loads list and opens most recent consultation automatically', () async {
    api.listPages[1] = <ConsultationResponse>[
      _consultation(id: 'c-2', date: DateTime(2026, 6, 5)),
      _consultation(id: 'c-1', date: DateTime(2026, 6, 4)),
    ];
    api.detailById['c-2'] = _consultation(
      id: 'c-2',
      complaint: 'Retorno recente',
      conduct: 'Observar',
    );
    api.linkedById['c-2'] = <ClinicalEvolution>[_evolution(id: 'e-1')];

    await controller.initializeForPatient('patient-1');

    expect(controller.items, hasLength(2));
    expect(controller.activeConsultation?.id, 'c-2');
    expect(controller.mode, PatientConsultationViewMode.reading);
    expect(controller.chiefComplaint, 'Retorno recente');
    expect(controller.linkedEvolutions, hasLength(1));
  });

  test('supports pagination until response smaller than 20', () async {
    api.listPages[1] = List<ConsultationResponse>.generate(
      20,
      (index) => _consultation(id: 'c1-$index'),
    );
    api.listPages[2] = List<ConsultationResponse>.generate(
      4,
      (index) => _consultation(id: 'c2-$index'),
    );
    api.detailById['c1-0'] = _consultation(id: 'c1-0');

    await controller.initializeForPatient('patient-1');
    await controller.loadMore();

    expect(controller.items, hasLength(24));
    expect(controller.hasMore, isFalse);
  });

  test('creates and updates consultation with normalized text', () async {
    api.listPages[1] = const <ConsultationResponse>[];
    await controller.initializeForPatient('patient-1');

    controller.startCreate();
    controller.updateConsultationDate(DateTime(2026, 6, 5));
    controller.updateNotes('  Observacao da consulta  ');
    controller.updateChiefComplaint('  Dor  ');
    controller.updatePhysicalExam('  Exame  ');
    controller.updateConduct('  Conduta  ');
    api.createdConsultation = _consultation(
      id: 'c-new',
      notes: 'Observacao da consulta',
      complaint: 'Dor',
    );

    expect(await controller.submit(), isTrue);
    expect(api.lastCreatePayload?.notes, 'Observacao da consulta');
    expect(api.lastCreatePayload?.chiefComplaint, 'Dor');
    expect(controller.activeConsultation?.id, 'c-new');

    controller.startEdit();
    controller.updateNotes('  Observacao ajustada  ');
    controller.updateConduct('  Conduta ajustada  ');
    api.updatedConsultation = _consultation(
      id: 'c-new',
      notes: 'Observacao ajustada',
      complaint: 'Dor',
      conduct: 'Conduta ajustada',
    );

    expect(await controller.submit(), isTrue);
    expect(api.lastUpdatePayload?.notes, 'Observacao ajustada');
    expect(api.lastUpdatePayload?.conduct, 'Conduta ajustada');
  });

  test('keeps draft after 422 and network failures', () async {
    api.listPages[1] = const <ConsultationResponse>[];
    await controller.initializeForPatient('patient-1');
    controller.startCreate();
    controller.updateChiefComplaint('rascunho');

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
      'Não foi possível salvar. Revise os dados informados.',
    );
    expect(controller.chiefComplaint, 'rascunho');

    api.createError = DioException(
      requestOptions: RequestOptions(path: '/patients/patient-1/consultations'),
      message: 'Sem conexão',
    );
    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Sem conexão');
  });

  test('resetForPatient clears state on patient switch', () async {
    api.listPages[1] = <ConsultationResponse>[_consultation(id: 'c-1')];
    api.detailById['c-1'] = _consultation(id: 'c-1', complaint: 'Original');
    await controller.initializeForPatient('patient-1');
    controller.toggleComparison('c-1');
    controller.startEdit();
    controller.updateChiefComplaint('Alterada');

    controller.resetForPatient('patient-2');

    expect(controller.items, isEmpty);
    expect(controller.activeConsultation, isNull);
    expect(controller.comparisonItems, isEmpty);
    expect(controller.chiefComplaint, isEmpty);
  });

  test(
    'handles 404 by removing inaccessible consultation and reloading list',
    () async {
      api.listPages[1] = <ConsultationResponse>[
        _consultation(id: 'c-1'),
        _consultation(id: 'c-2'),
      ];
      api.detailById['c-1'] = _consultation(id: 'c-1');
      api.errorsByDetailId['c-2'] = DioException(
        requestOptions: RequestOptions(path: '/consultations/c-2'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/consultations/c-2'),
          statusCode: 404,
        ),
      );

      await controller.initializeForPatient('patient-1');
      controller.toggleComparison('c-2');
      await controller.selectConsultation('c-2');

      expect(controller.items.map((item) => item.id), isNot(contains('c-2')));
      expect(
        controller.comparisonItems.map((item) => item.id),
        isNot(contains('c-2')),
      );
      expect(controller.detailError, contains('não foi encontrada'));
    },
  );

  test('adds and removes consultation from comparison', () async {
    api.listPages[1] = <ConsultationResponse>[
      _consultation(id: 'c-1'),
      _consultation(id: 'c-2'),
    ];
    api.detailById['c-1'] = _consultation(id: 'c-1');

    await controller.initializeForPatient('patient-1');
    controller.toggleComparison('c-1');
    expect(controller.isSelectedForComparison('c-1'), isTrue);
    expect(controller.comparisonItems.map((item) => item.id), <String>['c-1']);

    controller.toggleComparison('c-1');
    expect(controller.isSelectedForComparison('c-1'), isFalse);
    expect(controller.comparisonItems, isEmpty);
  });

  test('blocks selecting a fourth consultation for comparison', () async {
    api.listPages[1] = <ConsultationResponse>[
      _consultation(id: 'c-1'),
      _consultation(id: 'c-2'),
      _consultation(id: 'c-3'),
      _consultation(id: 'c-4'),
    ];
    api.detailById['c-1'] = _consultation(id: 'c-1');

    await controller.initializeForPatient('patient-1');
    controller.toggleComparison('c-1');
    controller.toggleComparison('c-2');
    controller.toggleComparison('c-3');
    controller.toggleComparison('c-4');

    expect(controller.comparisonItems.map((item) => item.id), <String>[
      'c-1',
      'c-2',
      'c-3',
    ]);
    expect(
      controller.feedbackMessage,
      'Você pode comparar no máximo 3 consultas.',
    );
  });

  test(
    'keeps comparison card updated after editing compared consultation',
    () async {
      api.listPages[1] = <ConsultationResponse>[
        _consultation(id: 'c-1', conduct: 'Conduta inicial'),
      ];
      api.detailById['c-1'] = _consultation(
        id: 'c-1',
        conduct: 'Conduta inicial',
      );

      await controller.initializeForPatient('patient-1');
      controller.toggleComparison('c-1');
      controller.startEdit();
      controller.updateConduct('Conduta ajustada');
      api.updatedConsultation = _consultation(
        id: 'c-1',
        conduct: 'Conduta ajustada',
      );

      await controller.submit();

      expect(controller.comparisonItems.single.conduct, 'Conduta ajustada');
    },
  );

  test(
    'copy latest opens copied consultation in editing mode and highlights it',
    () async {
      api.listPages[1] = <ConsultationResponse>[_consultation(id: 'c-1')];
      api.detailById['c-1'] = _consultation(id: 'c-1');
      api.copiedConsultation = _consultation(
        id: 'c-copy',
        complaint: 'Copiada',
        conduct: 'Plano copiado',
      );

      await controller.initializeForPatient('patient-1');

      expect(await controller.copyLatest(), isTrue);
      expect(controller.activeConsultation?.id, 'c-copy');
      expect(controller.mode, PatientConsultationViewMode.editing);
      expect(controller.highlightedConsultationId, 'c-copy');
      expect(controller.items.first.id, 'c-copy');
    },
  );
}

class _FakePatientConsultationsApi implements PatientConsultationsApi {
  final Map<int, List<ConsultationResponse>> listPages =
      <int, List<ConsultationResponse>>{};
  final Map<String, ConsultationResponse> detailById =
      <String, ConsultationResponse>{};
  final Map<String, List<ClinicalEvolution>> linkedById =
      <String, List<ClinicalEvolution>>{};
  final Map<String, DioException> errorsByDetailId = <String, DioException>{};
  ConsultationCreateRequest? lastCreatePayload;
  ConsultationCreateRequest? lastUpdatePayload;
  ConsultationResponse? createdConsultation;
  ConsultationResponse? updatedConsultation;
  ConsultationResponse? copiedConsultation;
  DioException? createError;

  @override
  Future<ConsultationResponse> createConsultation({
    required String patientId,
    required ConsultationCreateRequest payload,
  }) async {
    lastCreatePayload = payload;
    if (createError != null) {
      throw createError!;
    }
    return createdConsultation ?? _consultation(id: 'created');
  }

  @override
  Future<ConsultationResponse> getConsultation(String consultationId) async {
    final error = errorsByDetailId[consultationId];
    if (error != null) {
      throw error;
    }
    return detailById[consultationId] ?? _consultation(id: consultationId);
  }

  @override
  Future<ConsultationResponse> copyLatestConsultation({
    required String patientId,
  }) async {
    return copiedConsultation ?? _consultation(id: 'copied');
  }

  @override
  Future<List<ClinicalEvolution>> listLinkedEvolutions({
    required String consultationId,
  }) async => linkedById[consultationId] ?? const <ClinicalEvolution>[];

  @override
  Future<List<ConsultationResponse>> listConsultations({
    required String patientId,
    required int page,
    required int pageSize,
  }) async => listPages[page] ?? const <ConsultationResponse>[];

  @override
  Future<ConsultationResponse> updateConsultation({
    required String consultationId,
    required ConsultationCreateRequest payload,
  }) async {
    lastUpdatePayload = payload;
    return updatedConsultation ?? _consultation(id: consultationId);
  }
}

ConsultationResponse _consultation({
  required String id,
  DateTime? date,
  String? notes,
  String complaint = 'Consulta',
  String conduct = 'Conduta',
}) {
  return ConsultationResponse(
    (b) => b
      ..id = id
      ..doctorId = 'doctor-1'
      ..patientId = 'patient-1'
      ..consultationDate = date?.toDate()
      ..notes = notes
      ..chiefComplaint = complaint
      ..physicalExam = 'Exame'
      ..conduct = conduct
      ..createdAt = DateTime(2026, 6, 5),
  );
}

ClinicalEvolution _evolution({required String id}) {
  final timestamp = DateTime(2026, 6, 4, 14, 30);
  return ClinicalEvolution(
    id: id,
    doctorId: 'doctor-1',
    patientId: 'patient-1',
    originType: 'consultation',
    content: 'Evolução vinculada',
    occurredAt: timestamp,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}
