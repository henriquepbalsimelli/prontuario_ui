import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openapi/openapi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/app_theme.dart';
import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/prontuario/controllers/patient_consultations_controller.dart';
import 'package:prontuario_ui/features/prontuario/models/clinical_evolution.dart';
import 'package:prontuario_ui/features/prontuario/models/continuous_medication.dart';
import 'package:prontuario_ui/features/prontuario/sections/patient_consultations_section.dart';

void main() {
  testWidgets('renders empty state for consultations section', (tester) async {
    final controller = await _buildSessionController();
    final consultationsController = _StubPatientConsultationsController(
      sessionController: controller,
    )..setState(items: const <ConsultationResponse>[], isListLoading: false);
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Nenhuma consulta registrada'), findsOneWidget);
  });

  testWidgets('renders loading and error states for consultations section', (
    tester,
  ) async {
    final controller = await _buildSessionController();
    final consultationsController = _StubPatientConsultationsController(
      sessionController: controller,
    )..setState(isListLoading: true);
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    consultationsController.setState(
      isListLoading: false,
      listError: 'Falha ao carregar consultas.',
    );
    await tester.pump();
    expect(find.text('Falha ao carregar consultas.'), findsOneWidget);
  });

  testWidgets('renders desktop layout with detail above comparison', (
    tester,
  ) async {
    final controller = await _buildSessionController();
    final consultationsController =
        _StubPatientConsultationsController(sessionController: controller)
          ..setState(
            items: <ConsultationResponse>[
              _consultation(id: 'c-1'),
              _consultation(id: 'c-2'),
            ],
            activeConsultation: _consultation(id: 'c-1'),
          );
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Diagnóstico'), findsOneWidget);
    expect(find.text('Observações da consulta/agendamento'), findsOneWidget);
    expect(find.text('Antecedentes da consulta'), findsOneWidget);
    expect(find.text('Medicações de uso contínuo'), findsOneWidget);
    expect(find.text('Detalhe da consulta'), findsOneWidget);
    expect(find.text('Comparação de consultas'), findsOneWidget);
    expect(find.text('Consultas'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('consultation-main-pane')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('consultation-comparison-pane')),
      findsOneWidget,
    );

    final detailTopLeft = tester.getTopLeft(find.text('Detalhe da consulta'));
    final comparisonTopLeft = tester.getTopLeft(
      find.text('Comparação de consultas'),
    );
    final listTopLeft = tester.getTopLeft(find.text('Consultas'));

    expect(comparisonTopLeft.dy, greaterThan(detailTopLeft.dy));
    expect(detailTopLeft.dx, greaterThan(listTopLeft.dx));
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey<String>('consultation-comparison-pane')),
          )
          .dy,
      greaterThan(
        tester
            .getBottomLeft(
              find.byKey(const ValueKey<String>('consultation-main-pane')),
            )
            .dy,
      ),
    );
  });

  testWidgets('shows compare actions and updated empty comparison guidance', (
    tester,
  ) async {
    final controller = await _buildSessionController();
    final consultationsController =
        _StubPatientConsultationsController(sessionController: controller)
          ..setState(
            items: <ConsultationResponse>[_consultation(id: 'c-1')],
            activeConsultation: _consultation(id: 'c-1'),
          );
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Comparar'), findsOneWidget);
    expect(find.text('Comparação de consultas'), findsOneWidget);
    expect(
      find.text('Selecione até 3 consultas na lista lateral para comparar.'),
      findsOneWidget,
    );
    expect(find.text('Nenhuma consulta em comparação'), findsOneWidget);
    expect(
      find.text('Use o controle "Comparar" em cada item da lista.'),
      findsOneWidget,
    );
  });

  testWidgets('renders compact layout stacking list detail and comparison', (
    tester,
  ) async {
    final controller = await _buildSessionController();
    final consultationsController =
        _StubPatientConsultationsController(sessionController: controller)
          ..setState(
            items: <ConsultationResponse>[
              _consultation(id: 'c-1'),
              _consultation(id: 'c-2'),
            ],
            activeConsultation: _consultation(id: 'c-1'),
          );
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.binding.setSurfaceSize(const Size(700, 1000));
    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    await tester.pump();

    final listTop = tester.getTopLeft(find.text('Consultas'));
    final detailTop = tester.getTopLeft(find.text('Detalhe da consulta'));
    final comparisonTop = tester.getTopLeft(
      find.text('Comparação de consultas'),
    );

    expect(detailTop.dy, greaterThan(listTop.dy));
    expect(comparisonTop.dy, greaterThan(detailTop.dy));
  });

  testWidgets('renders comparison cards without linked evolutions content', (
    tester,
  ) async {
    final controller = await _buildSessionController();
    final first = _consultation(
      id: 'c-1',
      complaint: '',
      exam: '',
      conduct: '',
    );
    final second = _consultation(
      id: 'c-2',
      complaint: 'Retorno',
      exam: 'Sem alterações',
      conduct: 'Manter plano',
    );
    final consultationsController =
        _StubPatientConsultationsController(sessionController: controller)
          ..setState(
            items: <ConsultationResponse>[first, second],
            activeConsultation: first,
            comparisonItems: <ConsultationResponse>[first, second],
          );
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Queixa principal não informada.'), findsOneWidget);
    expect(find.text('Exame físico não informado.'), findsOneWidget);
    expect(find.text('Conduta não informada.'), findsOneWidget);
    expect(find.text('Sem alterações'), findsOneWidget);
    expect(find.text('Manter plano'), findsNWidgets(2));
    expect(find.text('Diagnóstico'), findsOneWidget);
  });

  testWidgets('keeps active and comparison states visually independent', (
    tester,
  ) async {
    final controller = await _buildSessionController();
    final first = _consultation(id: 'c-1');
    final second = _consultation(id: 'c-2');
    final consultationsController =
        _StubPatientConsultationsController(sessionController: controller)
          ..setState(
            items: <ConsultationResponse>[first, second],
            activeConsultation: first,
            comparisonItems: <ConsultationResponse>[second],
          );
    addTearDown(() {
      consultationsController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        PatientConsultationsSection(
          sessionController: controller,
          patientId: 'patient-1',
          controller: consultationsController,
        ),
      ),
    );
    await tester.pump();

    final materials = tester
        .widgetList<Material>(find.byType(Material))
        .toList();
    expect(materials.any((item) => item.color == nudeAccentSoft), isTrue);
    final decoratedContainers = tester
        .widgetList<Container>(find.byType(Container))
        .where((item) {
          final decoration = item.decoration;
          return decoration is BoxDecoration && decoration.border != null;
        });
    expect(
      decoratedContainers.any((item) {
        final decoration = item.decoration! as BoxDecoration;
        final border = decoration.border! as Border;
        return border.top.color == successBorder;
      }),
      isTrue,
    );
  });

  testWidgets(
    'uses horizontal scrolling for comparison cards on compact layout',
    (tester) async {
      final controller = await _buildSessionController();
      final consultationsController =
          _StubPatientConsultationsController(sessionController: controller)
            ..setState(
              items: <ConsultationResponse>[
                _consultation(id: 'c-1'),
                _consultation(id: 'c-2'),
                _consultation(id: 'c-3'),
              ],
              activeConsultation: _consultation(id: 'c-1'),
              comparisonItems: <ConsultationResponse>[
                _consultation(id: 'c-1'),
                _consultation(id: 'c-2'),
                _consultation(id: 'c-3'),
              ],
            );
      addTearDown(() {
        consultationsController.dispose();
        controller.dispose();
      });

      await tester.binding.setSurfaceSize(const Size(700, 1000));
      await tester.pumpWidget(
        _wrap(
          PatientConsultationsSection(
            sessionController: controller,
            patientId: 'patient-1',
            controller: consultationsController,
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ListView && widget.scrollDirection == Axis.horizontal,
        ),
        findsOneWidget,
      );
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

class _StubPatientConsultationsController
    extends PatientConsultationsController {
  _StubPatientConsultationsController({required super.sessionController});

  List<ConsultationResponse> _items = const <ConsultationResponse>[];
  List<ClinicalEvolution> _linkedEvolutions = const <ClinicalEvolution>[];
  ConsultationResponse? _activeConsultation;
  List<ConsultationResponse> _comparisonItems = const <ConsultationResponse>[];
  List<ContinuousMedicationDraft> _continuousMedicationDrafts =
      const <ContinuousMedicationDraft>[];
  bool _isListLoading = false;
  String? _listError;
  String _antecedents = '';
  void setState({
    List<ConsultationResponse>? items,
    List<ClinicalEvolution>? linkedEvolutions,
    ConsultationResponse? activeConsultation,
    List<ConsultationResponse>? comparisonItems,
    List<ContinuousMedicationDraft>? continuousMedicationDrafts,
    bool? isListLoading,
    String? listError,
    String? antecedents,
  }) {
    _items = items ?? _items;
    _linkedEvolutions = linkedEvolutions ?? _linkedEvolutions;
    _activeConsultation = activeConsultation ?? _activeConsultation;
    _comparisonItems = comparisonItems ?? _comparisonItems;
    _continuousMedicationDrafts =
        continuousMedicationDrafts ?? _continuousMedicationDrafts;
    _isListLoading = isListLoading ?? _isListLoading;
    _listError = listError;
    _antecedents = antecedents ?? _antecedents;
    notifyListeners();
  }

  @override
  List<ConsultationResponse> get items => _items;

  @override
  List<ClinicalEvolution> get linkedEvolutions => _linkedEvolutions;

  @override
  ConsultationResponse? get activeConsultation => _activeConsultation;

  @override
  List<ConsultationResponse> get comparisonItems => _comparisonItems;

  @override
  bool get isListLoading => _isListLoading;

  @override
  String? get listError => _listError;

  @override
  String get antecedents => _antecedents;

  @override
  List<ContinuousMedicationDraft> get continuousMedicationDrafts =>
      _continuousMedicationDrafts;

  @override
  Future<void> initializeForPatient(String patientId) async {}

  @override
  bool get hasMore => false;

  @override
  bool isSelectedForComparison(String consultationId) {
    return _comparisonItems.any((item) => item.id == consultationId);
  }
}

ConsultationResponse _consultation({
  required String id,
  String complaint = 'Consulta',
  String diagnosis = 'Diagnóstico',
  String notes = 'Observação da consulta',
  String exam = 'Exame',
  String conduct = 'Conduta',
}) {
  return ConsultationResponse(
    (b) => b
      ..id = id
      ..doctorId = 'doctor-1'
      ..patientId = 'patient-1'
      ..consultationDate = DateTime(2026, 6, 5).toDate()
      ..diagnosis = diagnosis
      ..notes = notes
      ..chiefComplaint = complaint
      ..physicalExam = exam
      ..conduct = conduct
      ..createdAt = DateTime(2026, 6, 5),
  );
}
