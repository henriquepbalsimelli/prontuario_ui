import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openapi/openapi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/app_theme.dart';
import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_evolutions_controller.dart';
import 'package:prontuario_ui/features/prontuario/models/clinical_evolution.dart';
import 'package:prontuario_ui/features/prontuario/sections/patient_evolutions_section.dart';
import 'package:prontuario_ui/features/prontuario/sections/patient_summary_section.dart';

void main() {
  testWidgets('renders empty state for evolutions section', (tester) async {
    final controller = await _buildSessionController();
    final evolutionsController = _StubPatientEvolutionsController(
      sessionController: controller,
    )..setState(items: const <ClinicalEvolution>[], isListLoading: false);
    addTearDown(() {
      evolutionsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientEvolutionsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: evolutionsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Nenhuma evolução clínica registrada'), findsOneWidget);
  });

  testWidgets('renders loading state for evolutions section', (tester) async {
    final controller = await _buildSessionController();
    final evolutionsController = _StubPatientEvolutionsController(
      sessionController: controller,
    )..setState(isListLoading: true);
    addTearDown(() {
      evolutionsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientEvolutionsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: evolutionsController,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state for evolutions section', (tester) async {
    final controller = await _buildSessionController();
    final evolutionsController = _StubPatientEvolutionsController(
      sessionController: controller,
    )..setState(listError: 'Falha ao carregar evoluções.');
    addTearDown(() {
      evolutionsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientEvolutionsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: evolutionsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Falha ao carregar evoluções.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('renders desktop and compact comparison layouts', (tester) async {
    final controller = await _buildSessionController();
    final evolutionsController =
        _StubPatientEvolutionsController(sessionController: controller)
          ..setState(
            items: <ClinicalEvolution>[
              _evolution(id: 'e-1'),
              _evolution(id: 'e-2'),
            ],
            comparisonItems: <ClinicalEvolution>[
              _evolution(id: 'e-1'),
              _evolution(id: 'e-2'),
            ],
          );
    addTearDown(() {
      evolutionsController.dispose();
      controller.dispose();
    });

    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    await tester.pumpWidget(
      _wrap(
        PatientEvolutionsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: evolutionsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Row), findsWidgets);
    expect(find.text('Comparação de evoluções'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(700, 1000));
    await tester.pumpWidget(
      _wrap(
        PatientEvolutionsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: evolutionsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(ListView), findsWidgets);
  });

  testWidgets('summary uses real evolutions and keeps consultations separate', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PatientSummarySection(
          patient: const PatientContext(id: 'patient-1', name: 'Maria'),
          evolutions: <ClinicalEvolution>[
            _evolution(
              id: 'e-1',
              originType: 'phone_contact',
              content: 'Discussão sobre ajuste terapêutico',
            ),
          ],
          consultations: <ConsultationResponse>[
            ConsultationResponse(
              (b) => b
                ..id = 'c-1'
                ..doctorId = 'doctor-1'
                ..patientId = 'patient-1'
                ..chiefComplaint = 'Consulta dermatológica'
                ..conduct = 'Retorno em 30 dias',
            ),
          ],
          images: const <ImageResponse>[],
          lesions: const <LesionResponse>[],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Resumo clínico'), findsOneWidget);
    expect(find.text('Últimas consultas'), findsOneWidget);
    expect(find.text('Conduta da última consulta'), findsOneWidget);
    expect(find.text('Consulta dermatológica'), findsOneWidget);
  });

  testWidgets('summary uses the latest consultation date for diagnosis', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PatientSummarySection(
          patient: const PatientContext(id: 'patient-1', name: 'Maria'),
          evolutions: const <ClinicalEvolution>[],
          consultations: <ConsultationResponse>[
            ConsultationResponse(
              (b) => b
                ..id = 'c-older-created-later'
                ..doctorId = 'doctor-1'
                ..patientId = 'patient-1'
                ..consultationDate = DateTime(2026, 6, 1).toDate()
                ..diagnosis = 'Diagnóstico antigo'
                ..createdAt = DateTime(2026, 6, 10),
            ),
            ConsultationResponse(
              (b) => b
                ..id = 'c-latest-by-date'
                ..doctorId = 'doctor-1'
                ..patientId = 'patient-1'
                ..consultationDate = DateTime(2026, 6, 5).toDate()
                ..diagnosis = 'Diagnóstico mais recente'
                ..createdAt = DateTime(2026, 6, 5),
            ),
          ],
          images: const <ImageResponse>[],
          lesions: const <LesionResponse>[],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Diagnóstico mais recente'), findsOneWidget);
    expect(find.text('Diagnóstico antigo'), findsNothing);
  });

  testWidgets('summary uses createdAt when consultations share the same date', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PatientSummarySection(
          patient: const PatientContext(id: 'patient-1', name: 'Maria'),
          evolutions: const <ClinicalEvolution>[],
          consultations: <ConsultationResponse>[
            ConsultationResponse(
              (b) => b
                ..id = 'c-earlier'
                ..doctorId = 'doctor-1'
                ..patientId = 'patient-1'
                ..consultationDate = DateTime(2026, 6, 26).toDate()
                ..diagnosis = 'Diagnóstico anterior do dia'
                ..createdAt = DateTime(2026, 6, 26, 9),
            ),
            ConsultationResponse(
              (b) => b
                ..id = 'c-later'
                ..doctorId = 'doctor-1'
                ..patientId = 'patient-1'
                ..consultationDate = DateTime(2026, 6, 26).toDate()
                ..diagnosis = 'Diagnóstico mais recente do dia'
                ..createdAt = DateTime(2026, 6, 26, 15),
            ),
          ],
          images: const <ImageResponse>[],
          lesions: const <LesionResponse>[],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Diagnóstico mais recente do dia'), findsOneWidget);
    expect(find.text('Diagnóstico anterior do dia'), findsNothing);
  });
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
  await controller.selectPatient(
    const PatientContext(id: 'patient-1', name: 'Maria'),
  );
  return controller;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

class _StubPatientEvolutionsController extends PatientEvolutionsController {
  _StubPatientEvolutionsController({required super.sessionController});

  List<ClinicalEvolution> _items = const <ClinicalEvolution>[];
  List<ClinicalEvolution> _comparisonItems = const <ClinicalEvolution>[];
  bool _isListLoading = false;
  String? _listError;

  void setState({
    List<ClinicalEvolution>? items,
    List<ClinicalEvolution>? comparisonItems,
    bool? isListLoading,
    String? listError,
  }) {
    _items = items ?? _items;
    _comparisonItems = comparisonItems ?? _comparisonItems;
    _isListLoading = isListLoading ?? _isListLoading;
    _listError = listError;
    notifyListeners();
  }

  @override
  List<ClinicalEvolution> get items => _items;

  @override
  List<ClinicalEvolution> get comparisonItems => _comparisonItems;

  @override
  bool get isListLoading => _isListLoading;

  @override
  String? get listError => _listError;

  @override
  Future<void> initializeForPatient(String patientId) async {}

  @override
  bool isSelectedForComparison(String evolutionId) =>
      _comparisonItems.any((item) => item.id == evolutionId);

  @override
  bool get hasMore => false;
}

ClinicalEvolution _evolution({
  required String id,
  String originType = 'consultation',
  String content = 'Evolução clínica',
}) {
  final timestamp = DateTime(2026, 6, 4, 14, 30);
  return ClinicalEvolution(
    id: id,
    doctorId: 'doctor-1',
    patientId: 'patient-1',
    originType: originType,
    content: content,
    occurredAt: timestamp,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}
