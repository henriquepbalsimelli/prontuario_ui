import 'package:flutter_test/flutter_test.dart';

import 'package:prontuario_ui/features/prontuario/controllers/medical_histories_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/medical_histories_controller.dart';
import 'package:prontuario_ui/features/prontuario/models/medical_history.dart';

void main() {
  late _FakeMedicalHistoriesApi api;
  late MedicalHistoriesController controller;

  setUp(() {
    api = _FakeMedicalHistoriesApi();
    controller = MedicalHistoriesController(api: api);
  });

  tearDown(() {
    controller.dispose();
  });

  test('lists histories filtered by consultationId', () async {
    api.items = <MedicalHistory>[
      _history(id: 'h-1', consultationId: 'c-1', body: 'HAS'),
    ];

    await controller.initialize('patient-1', consultationId: 'c-1');

    expect(api.lastListConsultationId, 'c-1');
    expect(controller.items.single.body, 'HAS');
  });

  test('creates and updates history with consultationId', () async {
    await controller.initialize('patient-1', consultationId: 'c-1');

    await controller.save(body: 'HAS controlada');
    expect(api.lastCreateConsultationId, 'c-1');
    expect(api.lastCreateBody, 'HAS controlada');

    await controller.save(historyId: 'h-1', body: 'HAS ajustada');
    expect(api.lastUpdateConsultationId, 'c-1');
    expect(api.lastUpdateBody, 'HAS ajustada');
  });
}

class _FakeMedicalHistoriesApi implements MedicalHistoriesApi {
  List<MedicalHistory> items = const <MedicalHistory>[];
  String? lastListConsultationId;
  String? lastCreateConsultationId;
  String? lastCreateBody;
  String? lastUpdateConsultationId;
  String? lastUpdateBody;

  @override
  Future<MedicalHistory> createHistory({
    required String patientId,
    required String body,
    String? consultationId,
  }) async {
    lastCreateConsultationId = consultationId;
    lastCreateBody = body;
    return _history(
      id: 'h-created',
      consultationId: consultationId,
      body: body,
    );
  }

  @override
  Future<void> deleteHistory(String historyId) async {}

  @override
  Future<List<MedicalHistory>> listHistories({
    required String patientId,
    String? consultationId,
  }) async {
    lastListConsultationId = consultationId;
    return items;
  }

  @override
  Future<MedicalHistory> updateHistory({
    required String historyId,
    required String body,
    String? consultationId,
  }) async {
    lastUpdateConsultationId = consultationId;
    lastUpdateBody = body;
    return _history(id: historyId, consultationId: consultationId, body: body);
  }
}

MedicalHistory _history({
  required String id,
  String? consultationId,
  required String body,
}) {
  return MedicalHistory(
    id: id,
    doctorId: 'doctor-1',
    patientId: 'patient-1',
    consultationId: consultationId,
    body: body,
  );
}
