import 'package:flutter_test/flutter_test.dart';

import 'package:prontuario_ui/features/prontuario/controllers/continuous_medications_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/continuous_medications_controller.dart';
import 'package:prontuario_ui/features/prontuario/models/continuous_medication.dart';

void main() {
  late _FakeContinuousMedicationsApi api;
  late ContinuousMedicationsController controller;

  setUp(() {
    api = _FakeContinuousMedicationsApi();
    controller = ContinuousMedicationsController(api: api);
  });

  tearDown(() {
    controller.dispose();
  });

  test('loads medications filtered by consultationId', () async {
    api.items = <ContinuousMedication>[
      _medication(id: 'm-1', consultationId: 'c-1', name: 'Losartana'),
    ];

    await controller.initialize('patient-1', consultationId: 'c-1');

    expect(api.lastListConsultationId, 'c-1');
    expect(controller.items.single.consultationId, 'c-1');
  });

  test('sends consultationId on create and update', () async {
    await controller.initialize('patient-1', consultationId: 'c-1');

    await controller.save(name: 'Metformina', active: true);
    expect(api.lastCreateConsultationId, 'c-1');

    api.updatedMedication = _medication(
      id: 'm-1',
      consultationId: 'c-1',
      name: 'Metformina',
      dosage: '500mg',
    );
    await controller.save(
      medicationId: 'm-1',
      name: 'Metformina',
      dosage: '500mg',
      active: true,
    );

    expect(api.lastUpdateConsultationId, 'c-1');
  });
}

class _FakeContinuousMedicationsApi implements ContinuousMedicationsApi {
  List<ContinuousMedication> items = const <ContinuousMedication>[];
  ContinuousMedication? updatedMedication;
  String? lastListConsultationId;
  String? lastCreateConsultationId;
  String? lastUpdateConsultationId;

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
    return _medication(
      id: 'm-created',
      consultationId: consultationId,
      name: name,
      dosage: dosage,
      notes: notes,
      active: status == 'active',
    );
  }

  @override
  Future<void> deleteMedication(String medicationId) async {}

  @override
  Future<List<ContinuousMedication>> listMedications({
    required String patientId,
    String? status,
    String? consultationId,
  }) async {
    lastListConsultationId = consultationId;
    return items;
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
    return updatedMedication ??
        _medication(
          id: medicationId,
          consultationId: consultationId,
          name: name,
          dosage: dosage,
          notes: notes,
          active: status == 'active',
        );
  }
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
  );
}
