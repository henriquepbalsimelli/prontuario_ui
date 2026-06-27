import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/app_theme.dart';
import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/features/agenda/controllers/agenda_api.dart';
import 'package:prontuario_ui/features/agenda/controllers/agenda_controller.dart';
import 'package:prontuario_ui/features/agenda/models/agenda_calendar.dart';
import 'package:prontuario_ui/features/agenda/models/agenda_consultation.dart';
import 'package:prontuario_ui/features/agenda/sections/agenda_section.dart';

void main() {
  testWidgets('renders empty state and validates patient requirement in form', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final api = _FakeAgendaApi();
    final controller = AgendaController(
      sessionController: sessionController,
      api: api,
      initialDate: DateTime(2026, 6, 24),
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhum agendamento no periodo'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Novo agendamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('agenda-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Selecione um paciente para agendar.'), findsWidgets);
  });

  testWidgets(
    'shows notes by default and reveals clinical fields only after expanding',
    (tester) async {
      final sessionController = await _buildSessionController();
      final api = _FakeAgendaApi();
      final controller = AgendaController(
        sessionController: sessionController,
        api: api,
        initialDate: DateTime(2026, 6, 24),
      );
      addTearDown(() {
        controller.dispose();
        sessionController.dispose();
      });

      await tester.pumpWidget(
        _wrap(
          child: AgendaSection(
            sessionController: sessionController,
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Novo agendamento'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Observacoes'), findsOneWidget);
      expect(find.text('Dados clinicos opcionais'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Queixa principal'), findsNothing);
      expect(find.widgetWithText(TextField, 'Exame fisico'), findsNothing);
      expect(find.widgetWithText(TextField, 'Conduta'), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('agenda-clinical-optional')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('agenda-clinical-optional')),
      );
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextField, 'Queixa principal'),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextField, 'Exame fisico'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Conduta'), findsOneWidget);
    },
  );

  testWidgets('renders monthly navigation rail and keeps detail card removed', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final api = _FakeAgendaApi()
      ..listResult = <AgendaConsultation>[
        _consultation(
          id: 'a-1',
          startAt: DateTime(2026, 6, 24, 9),
          endAt: DateTime(2026, 6, 24, 9, 30),
          complaint: 'Retorno dermatologico',
        ),
      ];
    final controller = AgendaController(
      sessionController: sessionController,
      api: api,
      initialDate: DateTime(2026, 6, 24),
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detalhe do agendamento'), findsNothing);
    expect(find.text('Navegacao mensal'), findsOneWidget);
  });

  testWidgets('shows density controls and updates visible window', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 980,
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('agenda-density-slider')),
      findsOneWidget,
    );
    final initialDayCount = controller.interval.dayCount;

    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-decrease')),
    );
    await tester.pumpAndSettle();

    expect(controller.density, AgendaDensity.compacta);
    expect(controller.interval.dayCount, greaterThan(initialDayCount));
    expect(find.textContaining('dias visiveis'), findsOneWidget);
  });

  testWidgets('pinch zoom in and out changes density', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 980,
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.density, AgendaDensity.padrao);

    final surface = find.byKey(const ValueKey<String>('agenda-zoom-surface'));
    final detector = tester.widget<GestureDetector>(surface);

    detector.onScaleStart?.call(ScaleStartDetails());
    detector.onScaleUpdate?.call(
      ScaleUpdateDetails(scale: 1.2, focalPoint: Offset.zero),
    );
    detector.onScaleEnd?.call(ScaleEndDetails());
    await tester.pumpAndSettle();
    expect(controller.density, AgendaDensity.confortavel);

    detector.onScaleStart?.call(ScaleStartDetails());
    detector.onScaleUpdate?.call(
      ScaleUpdateDetails(scale: 0.8, focalPoint: Offset.zero),
    );
    detector.onScaleEnd?.call(ScaleEndDetails());
    await tester.pumpAndSettle();
    expect(controller.density, AgendaDensity.padrao);
  });

  testWidgets('wide layout shows more days in compact density than detailed', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 980,
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final standardCount = _countRenderedDayColumns();
    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-decrease')),
    );
    await tester.pumpAndSettle();
    final compactCount = _countRenderedDayColumns();

    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-increase')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-increase')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-increase')),
    );
    await tester.pumpAndSettle();
    final detailedCount = _countRenderedDayColumns();

    expect(compactCount, greaterThan(standardCount));
    expect(standardCount, greaterThan(detailedCount));
  });

  testWidgets('monthly density shows month blocks and tapping month zooms in', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final api = _FakeAgendaApi()
      ..listResult = <AgendaConsultation>[
        _consultation(
          id: 'a-7',
          startAt: DateTime(2026, 6, 24, 10),
          endAt: DateTime(2026, 6, 24, 10, 30),
        ),
      ];
    final controller = AgendaController(
      sessionController: sessionController,
      api: api,
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 980,
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-decrease')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-decrease')),
    );
    await tester.pumpAndSettle();

    expect(controller.density, AgendaDensity.meses);
    expect(
      find.byKey(const ValueKey<String>('agenda-month-grid')),
      findsOneWidget,
    );
    expect(_countRenderedDayColumns(), 0);

    await tester.tap(
      find.byKey(
        ValueKey<String>('agenda-month-${DateTime(2026, 6).toIso8601String()}'),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.density, AgendaDensity.compacta);
    expect(_countRenderedDayColumns(), greaterThan(0));
  });

  testWidgets('narrow layout stays stable without overflow', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 360,
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.binding.setSurfaceSize(const Size(430, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: AgendaSection(
              sessionController: sessionController,
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('slot tap and consultation tap still work after density change', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final api = _FakeAgendaApi()
      ..listResult = <AgendaConsultation>[
        _consultation(
          id: 'a-5',
          startAt: DateTime(2026, 6, 24, 10),
          endAt: DateTime(2026, 6, 24, 10, 30),
          patientName: 'Bianca',
          complaint: 'Revisao',
        ),
      ];
    final controller = AgendaController(
      sessionController: sessionController,
      api: api,
      initialDate: DateTime(2026, 6, 24),
      initialViewportWidth: 980,
    );
    addTearDown(() {
      controller.dispose();
      sessionController.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        child: AgendaSection(
          sessionController: sessionController,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('agenda-density-decrease')),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('agenda-card-a-5')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('agenda-card-a-5')));
    await tester.pumpAndSettle();
    expect(controller.activeConsultation?.id, 'a-5');
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(
        ValueKey<String>(
          'agenda-slot-${DateTime(2026, 6, 24).toIso8601String()}-0',
        ),
      ),
    );
    await tester.tap(
      find.byKey(
        ValueKey<String>(
          'agenda-slot-${DateTime(2026, 6, 24).toIso8601String()}-0',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('agenda-submit')), findsOneWidget);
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
  final controller = _FakeSessionController();
  await controller.restoreSession();
  await controller.selectPatient(
    const PatientContext(id: 'patient-1', name: 'Maria'),
  );
  return controller;
}

Widget _wrap({required Widget child}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 1400, child: child)),
    ),
  );
}

int _countRenderedDayColumns() {
  return find
      .byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('agenda-day-'),
      )
      .evaluate()
      .length;
}

class _FakeAgendaApi implements AgendaApi {
  List<AgendaConsultation> listResult = const <AgendaConsultation>[];
  AgendaConsultationUpsert? lastCreatePayload;
  AgendaConsultationUpsert? lastUpdatePayload;

  @override
  Future<AgendaConsultation> createConsultation({
    required String patientId,
    required AgendaConsultationUpsert payload,
  }) async {
    lastCreatePayload = payload;
    return _consultation(
      id: 'created',
      patientId: patientId,
      startAt: payload.scheduledStartAt,
      endAt: payload.scheduledEndAt,
      status: payload.status,
    );
  }

  @override
  Future<List<AgendaConsultation>> listConsultations({
    required DateTime startAt,
    required DateTime endAt,
    String? status,
  }) async {
    return listResult;
  }

  @override
  Future<AgendaConsultation> updateConsultation({
    required String consultationId,
    required AgendaConsultationUpsert payload,
  }) async {
    lastUpdatePayload = payload;
    return _consultation(
      id: consultationId,
      patientId: payload.patientId,
      startAt: payload.scheduledStartAt,
      endAt: payload.scheduledEndAt,
      status: payload.status,
    );
  }
}

class _FakeSessionController extends AppSessionController {
  @override
  Future<PatientContext> fetchPatientById(String patientId) async {
    return switch (patientId) {
      'patient-9' => const PatientContext(id: 'patient-9', name: 'Paula'),
      _ => const PatientContext(id: 'patient-1', name: 'Maria'),
    };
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
    conduct: 'Conduta',
    createdAt: startAt,
  );
}
