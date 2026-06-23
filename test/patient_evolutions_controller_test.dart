import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_evolutions_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_evolutions_controller.dart';
import 'package:prontuario_ui/features/prontuario/models/clinical_evolution.dart';

void main() {
  late AppSessionController sessionController;
  late _FakePatientEvolutionsApi api;
  late PatientEvolutionsController controller;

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

    api = _FakePatientEvolutionsApi();
    controller = PatientEvolutionsController(
      sessionController: sessionController,
      api: api,
    );
  });

  tearDown(() {
    controller.dispose();
    sessionController.dispose();
  });

  test('loads list, consultations and opens most recent evolution automatically', () async {
    api.listPages[1] = <ClinicalEvolution>[
      _evolution(id: 'e-2', occurredAt: DateTime(2026, 6, 5, 10)),
      _evolution(id: 'e-1', occurredAt: DateTime(2026, 6, 4, 9)),
    ];
    api.detailById['e-2'] = _evolution(id: 'e-2', content: 'detalhe recente');
    api.consultations = const <ConsultationLinkOption>[
      ConsultationLinkOption(id: 'c-1', label: '04/06/2026 • Retorno'),
    ];

    await controller.initializeForPatient('patient-1');

    expect(controller.items, hasLength(2));
    expect(controller.activeEvolution?.id, 'e-2');
    expect(controller.mode, PatientEvolutionViewMode.reading);
    expect(controller.consultations, hasLength(1));
    expect(controller.content, 'detalhe recente');
  });

  test('supports pagination until page smaller than 20', () async {
    api.listPages[1] = List<ClinicalEvolution>.generate(
      20,
      (index) => _evolution(id: 'p1-$index'),
    );
    api.listPages[2] = List<ClinicalEvolution>.generate(
      5,
      (index) => _evolution(id: 'p2-$index'),
    );
    api.detailById['p1-0'] = _evolution(id: 'p1-0');

    await controller.initializeForPatient('patient-1');
    await controller.loadMore();

    expect(controller.items, hasLength(25));
    expect(controller.hasMore, isFalse);
  });

  test('creates evolution with and without consultation link', () async {
    api.listPages[1] = const <ClinicalEvolution>[];
    await controller.initializeForPatient('patient-1');

    controller.startCreate();
    controller.updateOccurredAt(DateTime(2026, 6, 4, 14, 30));
    controller.updateOriginType('consultation');
    controller.updateContent('Conteúdo clínico');
    api.createdEvolution = _evolution(
      id: 'new-1',
      consultationId: null,
      content: 'Conteúdo clínico',
    );

    final firstSaved = await controller.submit();

    expect(firstSaved, isTrue);
    expect(api.lastCreatePayload?.consultationId, isNull);

    controller.startCreate();
    controller.updateOccurredAt(DateTime(2026, 6, 4, 14, 30));
    controller.updateOriginType('procedure');
    controller.updateConsultationId('c-1');
    controller.updateContent('Outro conteúdo');
    api.createdEvolution = _evolution(
      id: 'new-2',
      consultationId: 'c-1',
      originType: 'procedure',
      content: 'Outro conteúdo',
    );

    final secondSaved = await controller.submit();

    expect(secondSaved, isTrue);
    expect(api.lastCreatePayload?.consultationId, 'c-1');
  });

  test('validates content, origin and occurredAt before submit', () async {
    api.listPages[1] = const <ClinicalEvolution>[];
    await controller.initializeForPatient('patient-1');
    controller.startCreate();

    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Selecione a origem clínica.');

    controller.updateOccurredAt(DateTime(2026, 6, 4, 14, 30));
    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Selecione a origem clínica.');

    controller.updateOriginType('other');
    controller.updateOccurredAt(DateTime(2026, 6, 4, 14, 30));
    controller.updateContent('   ');
    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Preencha o conteúdo clínico.');
  });

  test('exposes all nine origin labels', () {
    expect(clinicalEvolutionOriginLabels, hasLength(9));
    expect(clinicalEvolutionOriginLabels['consultation'], 'Consulta');
    expect(
      clinicalEvolutionOriginLabels['multidisciplinary_discussion'],
      'Discussão multidisciplinar',
    );
  });

  test('supports comparison removal and blocks fourth selection', () async {
    api.listPages[1] = <ClinicalEvolution>[
      _evolution(id: 'e-1'),
      _evolution(id: 'e-2'),
      _evolution(id: 'e-3'),
      _evolution(id: 'e-4'),
    ];
    api.detailById['e-1'] = _evolution(id: 'e-1');
    await controller.initializeForPatient('patient-1');

    expect(controller.toggleComparison('e-1'), isTrue);
    expect(controller.toggleComparison('e-2'), isTrue);
    expect(controller.toggleComparison('e-3'), isTrue);
    expect(controller.toggleComparison('e-4'), isFalse);
    expect(controller.feedbackMessage, 'Você pode comparar no máximo 3 evoluções.');

    expect(controller.comparisonItems, hasLength(3));
    expect(controller.toggleComparison('e-2'), isTrue);
    expect(controller.comparisonItems, hasLength(2));
  });

  test('cancel editing clears dirty state and restores active evolution', () async {
    api.listPages[1] = <ClinicalEvolution>[_evolution(id: 'e-1', content: 'original')];
    api.detailById['e-1'] = _evolution(id: 'e-1', content: 'original');
    await controller.initializeForPatient('patient-1');

    controller.startEdit();
    controller.updateContent('alterado');
    expect(controller.isDirty, isTrue);

    controller.cancelEditing();

    expect(controller.isDirty, isFalse);
    expect(controller.mode, PatientEvolutionViewMode.reading);
    expect(controller.content, 'original');
  });

  test('resetForPatient clears state on patient switch', () async {
    api.listPages[1] = <ClinicalEvolution>[_evolution(id: 'e-1')];
    api.detailById['e-1'] = _evolution(id: 'e-1');
    await controller.initializeForPatient('patient-1');
    controller.toggleComparison('e-1');
    controller.startEdit();
    controller.updateContent('alterado');

    controller.resetForPatient('patient-2');

    expect(controller.items, isEmpty);
    expect(controller.comparisonItems, isEmpty);
    expect(controller.activeEvolution, isNull);
    expect(controller.content, isEmpty);
  });

  test('handles 404 on detail by reloading list and removing inaccessible evolution', () async {
    api.listPages[1] = <ClinicalEvolution>[
      _evolution(id: 'e-1'),
      _evolution(id: 'e-2'),
    ];
    api.detailById['e-1'] = _evolution(id: 'e-1');
    api.errorsByDetailId['e-2'] = DioException(
      requestOptions: RequestOptions(path: '/evolutions/e-2'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/evolutions/e-2'),
        statusCode: 404,
      ),
    );

    await controller.initializeForPatient('patient-1');
    controller.toggleComparison('e-2');

    await controller.selectEvolution('e-2');

    expect(controller.items.map((item) => item.id), isNot(contains('e-2')));
    expect(controller.comparisonItems, isEmpty);
    expect(controller.detailError, contains('não foi encontrada'));
  });

  test('preserves draft after 422 and network failures', () async {
    api.listPages[1] = const <ClinicalEvolution>[];
    await controller.initializeForPatient('patient-1');
    controller.startCreate();
    controller.updateOccurredAt(DateTime(2026, 6, 4, 14, 30));
    controller.updateOriginType('other');
    controller.updateContent('rascunho');
    api.createError = DioException(
      requestOptions: RequestOptions(path: '/patients/patient-1/evolutions'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/patients/patient-1/evolutions'),
        statusCode: 422,
        data: <String, dynamic>{'detail': 'validation'},
      ),
    );

    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Não foi possível salvar. Revise os dados informados.');
    expect(controller.content, 'rascunho');

    api.createError = DioException(
      requestOptions: RequestOptions(path: '/patients/patient-1/evolutions'),
      message: 'Sem conexão',
    );

    expect(await controller.submit(), isFalse);
    expect(controller.submitError, 'Sem conexão');
    expect(controller.content, 'rascunho');
  });
}

class _FakePatientEvolutionsApi implements PatientEvolutionsApi {
  final Map<int, List<ClinicalEvolution>> listPages = <int, List<ClinicalEvolution>>{};
  final Map<String, ClinicalEvolution> detailById = <String, ClinicalEvolution>{};
  final Map<String, DioException> errorsByDetailId = <String, DioException>{};
  List<ConsultationLinkOption> consultations = const <ConsultationLinkOption>[];
  ClinicalEvolution? createdEvolution;
  ClinicalEvolution? updatedEvolution;
  ClinicalEvolutionUpsert? lastCreatePayload;
  DioException? createError;

  @override
  Future<ClinicalEvolution> createEvolution({
    required String patientId,
    required ClinicalEvolutionUpsert payload,
  }) async {
    lastCreatePayload = payload;
    if (createError != null) {
      throw createError!;
    }
    return createdEvolution ?? _evolution(id: 'created');
  }

  @override
  Future<ClinicalEvolution> getEvolution(String evolutionId) async {
    final error = errorsByDetailId[evolutionId];
    if (error != null) {
      throw error;
    }
    return detailById[evolutionId] ?? _evolution(id: evolutionId);
  }

  @override
  Future<List<ConsultationLinkOption>> listConsultations({
    required String patientId,
  }) async => consultations;

  @override
  Future<List<ClinicalEvolution>> listEvolutions({
    required String patientId,
    required int page,
    required int pageSize,
  }) async => listPages[page] ?? const <ClinicalEvolution>[];

  @override
  Future<ClinicalEvolution> updateEvolution({
    required String evolutionId,
    required ClinicalEvolutionUpsert payload,
  }) async {
    return updatedEvolution ?? _evolution(id: evolutionId);
  }
}

ClinicalEvolution _evolution({
  required String id,
  String? consultationId,
  String originType = 'consultation',
  String content = 'Evolução clínica',
  DateTime? occurredAt,
}) {
  final timestamp = occurredAt ?? DateTime(2026, 6, 4, 14, 30);
  return ClinicalEvolution(
    id: id,
    doctorId: 'doctor-1',
    patientId: 'patient-1',
    consultationId: consultationId,
    originType: originType,
    content: content,
    occurredAt: timestamp,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}
