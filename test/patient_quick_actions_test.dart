import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openapi/openapi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/app_theme.dart';
import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/prontuario/controllers/continuous_medications_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/medical_histories_api.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_consultations_api.dart';
import 'package:prontuario_ui/features/prontuario/models/clinical_evolution.dart';
import 'package:prontuario_ui/features/prontuario/models/continuous_medication.dart';
import 'package:prontuario_ui/features/prontuario/models/medical_history.dart';
import 'package:prontuario_ui/features/prontuario/widgets/patient_quick_actions.dart';

void main() {
  testWidgets(
    'quick actions show antecedent and medication history by consultation',
    (tester) async {
      final sessionController = await _buildSessionController();
      addTearDown(sessionController.dispose);

      await tester.pumpWidget(
        _wrap(
          PatientQuickActionsRow(
            sessionController: sessionController,
            patient: const PatientContext(id: 'patient-1', name: 'Maria'),
            medicalHistoriesApi: _FakeMedicalHistoriesApi(),
            continuousMedicationsApi: _FakeContinuousMedicationsApi(),
            consultationsApi: _FakePatientConsultationsApi(),
          ),
        ),
      );

      await tester.tap(find.text('Antecedentes'));
      await tester.pumpAndSettle();
      expect(find.text('Antecedentes por consulta'), findsOneWidget);
      expect(find.text('Último snapshot disponível'), findsOneWidget);
      expect(find.text('10/06/2026 • Retorno'), findsWidgets);
      expect(find.text('HAS e rinite alérgica'), findsWidgets);

      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Uso contínuo'));
      await tester.pumpAndSettle();
      expect(find.text('Uso contínuo por consulta'), findsOneWidget);
      expect(find.text('Histórico por consulta'), findsOneWidget);
      expect(find.text('Losartana'), findsWidgets);
      expect(find.text('Metformina'), findsWidgets);
    },
  );
}

Future<AppSessionController> _buildSessionController() async {
  SharedPreferences.setMockInitialValues({
    'session.access_token': 'token',
    'session.token_type': 'bearer',
    'session.expires_in': 3600,
    'session.email': 'doctor@example.com',
    'session.doctor_id': 'doctor-1',
  });
  final controller = AppSessionController();
  await controller.restoreSession();
  return controller;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: child),
  );
}

class _FakeMedicalHistoriesApi implements MedicalHistoriesApi {
  @override
  Future<MedicalHistory> createHistory({
    required String patientId,
    required String body,
    String? consultationId,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteHistory(String historyId) async {
    throw UnimplementedError();
  }

  @override
  Future<List<MedicalHistory>> listHistories({
    required String patientId,
    String? consultationId,
  }) async {
    return <MedicalHistory>[
      MedicalHistory(
        id: 'h-1',
        doctorId: 'doctor-1',
        patientId: patientId,
        consultationId: 'c-1',
        body: 'HAS e rinite alérgica',
        createdAt: DateTime(2026, 6, 10),
        updatedAt: DateTime(2026, 6, 10),
      ),
    ];
  }

  @override
  Future<MedicalHistory> updateHistory({
    required String historyId,
    required String body,
    String? consultationId,
  }) async {
    throw UnimplementedError();
  }
}

class _FakeContinuousMedicationsApi implements ContinuousMedicationsApi {
  @override
  Future<ContinuousMedication> createMedication({
    required String patientId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteMedication(String medicationId) async {
    throw UnimplementedError();
  }

  @override
  Future<List<ContinuousMedication>> listMedications({
    required String patientId,
    String? status,
    String? consultationId,
  }) async {
    return <ContinuousMedication>[
      ContinuousMedication(
        id: 'm-1',
        doctorId: 'doctor-1',
        patientId: patientId,
        consultationId: 'c-1',
        name: 'Losartana',
        dosage: '50mg',
        notes: '1x ao dia',
        status: 'active',
        createdAt: DateTime(2026, 6, 10),
        updatedAt: DateTime(2026, 6, 10),
      ),
      ContinuousMedication(
        id: 'm-2',
        doctorId: 'doctor-1',
        patientId: patientId,
        consultationId: 'c-1',
        name: 'Metformina',
        dosage: '500mg',
        notes: null,
        status: 'active',
        createdAt: DateTime(2026, 6, 10),
        updatedAt: DateTime(2026, 6, 10),
      ),
    ];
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
    throw UnimplementedError();
  }
}

class _FakePatientConsultationsApi implements PatientConsultationsApi {
  @override
  Future<ConsultationResponse> copyLatestConsultation({
    required String patientId,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ConsultationResponse> createConsultation({
    required String patientId,
    required ConsultationCreateRequest payload,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ConsultationResponse> getConsultation(String consultationId) async {
    return ConsultationResponse(
      (b) => b
        ..id = consultationId
        ..doctorId = 'doctor-1'
        ..patientId = 'patient-1'
        ..consultationDate = DateTime(2026, 6, 10).toDate()
        ..chiefComplaint = 'Retorno',
    );
  }

  @override
  Future<List<ClinicalEvolution>> listLinkedEvolutions({
    required String consultationId,
  }) async => const <ClinicalEvolution>[];

  @override
  Future<List<ConsultationResponse>> listConsultations({
    required String patientId,
    required int page,
    required int pageSize,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ConsultationResponse> updateConsultation({
    required String consultationId,
    required ConsultationCreateRequest payload,
  }) async {
    throw UnimplementedError();
  }
}
