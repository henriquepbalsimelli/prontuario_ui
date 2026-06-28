import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openapi/openapi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_consultations_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_consultations_controller.dart';
import 'package:prontuario_ui/features/prontuario/controllers/continuous_medications_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/medical_histories_api.dart';
import 'package:prontuario_ui/features/prontuario/models/clinical_evolution.dart';
import 'package:prontuario_ui/features/prontuario/models/continuous_medication.dart';
import 'package:prontuario_ui/features/prontuario/models/medical_history.dart';

void main() {
  late AppSessionController sessionController;
  late _FakePatientConsultationsApi api;
  late _FakeMedicalHistoriesApi medicalHistoriesApi;
  late _FakeContinuousMedicationsApi continuousMedicationsApi;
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
    medicalHistoriesApi = _FakeMedicalHistoriesApi();
    continuousMedicationsApi = _FakeContinuousMedicationsApi();
    controller = PatientConsultationsController(
      sessionController: sessionController,
      api: api,
      medicalHistoriesApi: medicalHistoriesApi,
      continuousMedicationsApi: continuousMedicationsApi,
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
    medicalHistoriesApi.byConsultationId['c-2'] = <MedicalHistory>[
      _history(id: 'h-1', consultationId: 'c-2', body: 'HAS e DM2'),
    ];
    continuousMedicationsApi.byConsultationId['c-2'] = <ContinuousMedication>[
      _medication(id: 'm-1', consultationId: 'c-2', name: 'Losartana'),
    ];

    await controller.initializeForPatient('patient-1');

    expect(controller.items, hasLength(2));
    expect(controller.activeConsultation?.id, 'c-2');
    expect(controller.mode, PatientConsultationViewMode.reading);
    expect(controller.chiefComplaint, 'Retorno recente');
    expect(controller.linkedEvolutions, hasLength(1));
    expect(controller.antecedents, 'HAS e DM2');
    expect(controller.continuousMedicationDrafts, hasLength(1));
  });

  test(
    'uses createdAt to break ties when consultations share the same date',
    () async {
      api.listPages[1] = <ConsultationResponse>[
        _consultation(
          id: 'c-older',
          date: DateTime(2026, 6, 26),
          createdAt: DateTime(2026, 6, 26, 9),
        ),
        _consultation(
          id: 'c-newer',
          date: DateTime(2026, 6, 26),
          createdAt: DateTime(2026, 6, 26, 15),
        ),
      ];
      api.detailById['c-newer'] = _consultation(
        id: 'c-newer',
        complaint: 'Consulta mais recente do dia',
        createdAt: DateTime(2026, 6, 26, 15),
      );

      await controller.initializeForPatient('patient-1');

      expect(controller.items.first.id, 'c-newer');
      expect(controller.activeConsultation?.id, 'c-newer');
    },
  );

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
    medicalHistoriesApi.createdHistory = _history(
      id: 'h-new',
      consultationId: 'c-new',
      body: 'Antecedente criado',
    );
    continuousMedicationsApi.createdMedication = _medication(
      id: 'm-new',
      consultationId: 'c-new',
      name: 'Metformina',
    );
    controller.updateAntecedents('  Antecedente criado  ');
    controller.addMedicationDraft();
    controller.updateMedicationDraft(0, name: '  Metformina  ');

    expect(await controller.submit(), isTrue);
    expect(api.lastCreatePayload?.notes, 'Observacao da consulta');
    expect(api.lastCreatePayload?.chiefComplaint, 'Dor');
    expect(api.lastCreatePayload?.medicalHistoryBody, 'Antecedente criado');
    expect(
      api.lastCreatePayload?.continuousMedications.single.name,
      'Metformina',
    );
    expect(controller.activeConsultation?.id, 'c-new');

    api.detailById['c-new'] = _consultation(
      id: 'c-new',
      notes: 'Observacao da consulta',
      complaint: 'Dor',
    );
    medicalHistoriesApi.byConsultationId['c-new'] = <MedicalHistory>[
      _history(
        id: 'h-new',
        consultationId: 'c-new',
        body: 'Antecedente criado',
      ),
    ];
    continuousMedicationsApi.byConsultationId['c-new'] = <ContinuousMedication>[
      _medication(id: 'm-new', consultationId: 'c-new', name: 'Metformina'),
    ];
    api.listPages[1] = <ConsultationResponse>[_consultation(id: 'c-new')];
    await controller.initializeForPatient('patient-1');
    controller.startEdit();
    controller.updateNotes('  Observacao ajustada  ');
    controller.updateConduct('  Conduta ajustada  ');
    controller.updateAntecedents('  Antecedente ajustado  ');
    controller.updateMedicationDraft(0, dosage: '  500mg  ');
    api.updatedConsultation = _consultation(
      id: 'c-new',
      notes: 'Observacao ajustada',
      complaint: 'Dor',
      conduct: 'Conduta ajustada',
    );
    medicalHistoriesApi.updatedHistory = _history(
      id: 'h-new',
      consultationId: 'c-new',
      body: 'Antecedente ajustado',
    );
    continuousMedicationsApi.updatedMedication = _medication(
      id: 'm-new',
      consultationId: 'c-new',
      name: 'Metformina',
      dosage: '500mg',
    );

    expect(await controller.submit(), isTrue);
    expect(api.lastUpdatePayload?.notes, 'Observacao ajustada');
    expect(api.lastUpdatePayload?.conduct, 'Conduta ajustada');
    expect(api.lastUpdatePayload?.medicalHistoryBody, 'Antecedente ajustado');
  });

  test('loads consultation snapshots by consultation id', () async {
    api.listPages[1] = <ConsultationResponse>[_consultation(id: 'c-1')];
    api.detailById['c-1'] = _consultation(id: 'c-1');
    medicalHistoriesApi.byConsultationId['c-1'] = <MedicalHistory>[
      _history(id: 'h-1', consultationId: 'c-1', body: 'Snapshot atual'),
    ];
    continuousMedicationsApi.byConsultationId['c-1'] = <ContinuousMedication>[
      _medication(id: 'm-1', consultationId: 'c-1', name: 'AAS'),
      _medication(id: 'm-2', consultationId: 'c-1', name: 'Vitamina D'),
    ];

    await controller.initializeForPatient('patient-1');

    expect(controller.antecedents, 'Snapshot atual');
    expect(
      controller.continuousMedicationDrafts.map((item) => item.name),
      <String>['AAS', 'Vitamina D'],
    );
  });

  test('copy latest reloads snapshots created by backend', () async {
    api.listPages[1] = <ConsultationResponse>[_consultation(id: 'c-1')];
    api.detailById['c-1'] = _consultation(id: 'c-1');
    api.copiedConsultation = _consultation(
      id: 'c-copy',
      complaint: 'Copiada',
      conduct: 'Plano copiado',
    );
    medicalHistoriesApi.byConsultationId['c-copy'] = <MedicalHistory>[
      _history(
        id: 'h-copy',
        consultationId: 'c-copy',
        body: 'Snapshot copiado',
      ),
    ];
    continuousMedicationsApi
        .byConsultationId['c-copy'] = <ContinuousMedication>[
      _medication(id: 'm-copy', consultationId: 'c-copy', name: 'Losartana'),
    ];

    await controller.initializeForPatient('patient-1');

    expect(await controller.copyLatest(), isTrue);
    expect(controller.activeConsultation?.id, 'c-copy');
    expect(controller.mode, PatientConsultationViewMode.editing);
    expect(controller.antecedents, 'Snapshot copiado');
    expect(controller.continuousMedicationDrafts.single.name, 'Losartana');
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
}

class _FakePatientConsultationsApi implements PatientConsultationsApi {
  final Map<int, List<ConsultationResponse>> listPages =
      <int, List<ConsultationResponse>>{};
  final Map<String, ConsultationResponse> detailById =
      <String, ConsultationResponse>{};
  final Map<String, List<ClinicalEvolution>> linkedById =
      <String, List<ClinicalEvolution>>{};
  final Map<String, DioException> errorsByDetailId = <String, DioException>{};
  ConsultationUpsertPayload? lastCreatePayload;
  ConsultationUpsertPayload? lastUpdatePayload;
  ConsultationResponse? createdConsultation;
  ConsultationResponse? updatedConsultation;
  ConsultationResponse? copiedConsultation;
  DioException? createError;

  @override
  Future<ConsultationResponse> createConsultation({
    required String patientId,
    required ConsultationUpsertPayload payload,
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
    required ConsultationUpsertPayload payload,
  }) async {
    lastUpdatePayload = payload;
    return updatedConsultation ?? _consultation(id: consultationId);
  }
}

class _FakeMedicalHistoriesApi implements MedicalHistoriesApi {
  final Map<String, List<MedicalHistory>> byConsultationId =
      <String, List<MedicalHistory>>{};
  MedicalHistory? createdHistory;
  MedicalHistory? updatedHistory;
  String? lastCreateBody;
  String? lastCreateConsultationId;
  String? lastUpdateBody;

  @override
  Future<MedicalHistory> createHistory({
    required String patientId,
    required String body,
    String? consultationId,
  }) async {
    lastCreateBody = body;
    lastCreateConsultationId = consultationId;
    final item =
        createdHistory ??
        _history(id: 'h-created', consultationId: consultationId, body: body);
    if (consultationId != null) {
      byConsultationId[consultationId] = <MedicalHistory>[item];
    }
    return item;
  }

  @override
  Future<void> deleteHistory(String historyId) async {}

  @override
  Future<List<MedicalHistory>> listHistories({
    required String patientId,
    String? consultationId,
  }) async {
    if (consultationId == null) {
      return byConsultationId.values.expand((items) => items).toList();
    }
    return byConsultationId[consultationId] ?? const <MedicalHistory>[];
  }

  @override
  Future<MedicalHistory> updateHistory({
    required String historyId,
    required String body,
    String? consultationId,
  }) async {
    lastUpdateBody = body;
    final item =
        updatedHistory ??
        _history(id: historyId, consultationId: consultationId, body: body);
    if (consultationId != null) {
      byConsultationId[consultationId] = <MedicalHistory>[item];
    }
    return item;
  }
}

class _FakeContinuousMedicationsApi implements ContinuousMedicationsApi {
  final Map<String, List<ContinuousMedication>> byConsultationId =
      <String, List<ContinuousMedication>>{};
  ContinuousMedication? createdMedication;
  ContinuousMedication? updatedMedication;
  String? lastCreateConsultationId;
  String? lastCreateName;
  String? lastUpdateConsultationId;
  String? lastUpdateDosage;

  @override
  Future<ContinuousMedication> createMedication({
    required String patientId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  }) async {
    lastCreateConsultationId = consultationId;
    lastCreateName = name;
    final item =
        createdMedication ??
        _medication(
          id: 'm-created',
          consultationId: consultationId,
          name: name,
          dosage: dosage,
          notes: notes,
          active: status == 'active',
        );
    if (consultationId != null) {
      byConsultationId.update(
        consultationId,
        (items) => <ContinuousMedication>[...items, item],
        ifAbsent: () => <ContinuousMedication>[item],
      );
    }
    return item;
  }

  @override
  Future<void> deleteMedication(String medicationId) async {
    for (final entry in byConsultationId.entries) {
      entry.value.removeWhere((item) => item.id == medicationId);
    }
  }

  @override
  Future<List<ContinuousMedication>> listMedications({
    required String patientId,
    String? status,
    String? consultationId,
  }) async {
    if (consultationId == null) {
      return byConsultationId.values.expand((items) => items).toList();
    }
    return byConsultationId[consultationId] ?? const <ContinuousMedication>[];
  }

  @override
  Future<ContinuousMedication> updateMedication({
    required String medicationId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  }) async {
    lastUpdateConsultationId = consultationId;
    lastUpdateDosage = dosage;
    final item =
        updatedMedication ??
        _medication(
          id: medicationId,
          consultationId: consultationId,
          name: name,
          dosage: dosage,
          notes: notes,
          active: status == 'active',
        );
    if (consultationId != null) {
      final current =
          byConsultationId[consultationId] ?? const <ContinuousMedication>[];
      byConsultationId[consultationId] = <ContinuousMedication>[
        for (final existing in current)
          if (existing.id == medicationId) item else existing,
      ];
    }
    return item;
  }
}

ConsultationResponse _consultation({
  required String id,
  DateTime? date,
  DateTime? createdAt,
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
      ..createdAt = createdAt ?? DateTime(2026, 6, 5),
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

MedicalHistory _history({
  required String id,
  String? consultationId,
  String body = 'Antecedente',
}) {
  final timestamp = DateTime(2026, 6, 4, 14, 30);
  return MedicalHistory(
    id: id,
    doctorId: 'doctor-1',
    patientId: 'patient-1',
    consultationId: consultationId,
    body: body,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}

ContinuousMedication _medication({
  required String id,
  String? consultationId,
  required String name,
  String? dosage,
  String? notes,
  bool active = true,
}) {
  return ContinuousMedication(
    id: id,
    doctorId: 'doctor-1',
    patientId: 'patient-1',
    consultationId: consultationId,
    name: name,
    dosage: dosage,
    notes: notes,
    status: active ? 'active' : 'inactive',
    createdAt: DateTime(2026, 6, 4, 14, 30),
    updatedAt: DateTime(2026, 6, 4, 14, 30),
  );
}
