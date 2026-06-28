import 'package:flutter/material.dart';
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

    expect(find.byKey(const ValueKey<String>('agenda-year-grid')), findsOneWidget);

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

  testWidgets('year view shows the 12 months and no legacy density toolbar', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    expect(find.byKey(const ValueKey<String>('agenda-year-grid')), findsOneWidget);
    expect(_countWidgetsWithKeyPrefix('agenda-year-month-'), 12);
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Densidade'), findsNothing);
  });

  testWidgets('tap on month opens monthly view', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    final juneMonthCard = find.byKey(
      ValueKey<String>('agenda-year-month-${DateTime(2026, 6).toIso8601String()}'),
    );
    await tester.ensureVisible(juneMonthCard);
    await tester.tap(juneMonthCard);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('agenda-month-day-grid')), findsOneWidget);
  });

  testWidgets('tap on day opens daily view', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    final juneMonthCard = find.byKey(
      ValueKey<String>('agenda-year-month-${DateTime(2026, 6).toIso8601String()}'),
    );
    await tester.ensureVisible(juneMonthCard);
    await tester.tap(juneMonthCard);
    await tester.pumpAndSettle();
    final targetDay = find.byKey(
      ValueKey<String>('agenda-month-day-${DateTime(2026, 6, 24).toIso8601String()}'),
    );
    await tester.ensureVisible(targetDay);
    await tester.tap(targetDay);
    await tester.pumpAndSettle();

    expect(_countWidgetsWithKeyPrefix('agenda-day-'), 1);
  });

  testWidgets('zoom out in month returns to year', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    final juneMonthCard = find.byKey(
      ValueKey<String>('agenda-year-month-${DateTime(2026, 6).toIso8601String()}'),
    );
    await tester.ensureVisible(juneMonthCard);
    await tester.tap(juneMonthCard);
    await tester.pumpAndSettle();
    final zoomOutButton = find.byKey(const ValueKey<String>('agenda-zoom-out'));
    await tester.ensureVisible(zoomOutButton);
    await tester.tap(zoomOutButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('agenda-year-grid')), findsOneWidget);
  });

  testWidgets('zoom in in month opens day', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    final juneMonthCard = find.byKey(
      ValueKey<String>('agenda-year-month-${DateTime(2026, 6).toIso8601String()}'),
    );
    await tester.ensureVisible(juneMonthCard);
    await tester.tap(juneMonthCard);
    await tester.pumpAndSettle();
    final zoomInButton = find.byKey(const ValueKey<String>('agenda-zoom-in'));
    await tester.ensureVisible(zoomInButton);
    await tester.tap(zoomInButton);
    await tester.pumpAndSettle();

    expect(_countWidgetsWithKeyPrefix('agenda-day-'), 1);
  });

  testWidgets('zoom out in day returns to month', (tester) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    final juneMonthCard = find.byKey(
      ValueKey<String>('agenda-year-month-${DateTime(2026, 6).toIso8601String()}'),
    );
    await tester.ensureVisible(juneMonthCard);
    await tester.tap(juneMonthCard);
    await tester.pumpAndSettle();
    final targetDay = find.byKey(
      ValueKey<String>('agenda-month-day-${DateTime(2026, 6, 24).toIso8601String()}'),
    );
    await tester.ensureVisible(targetDay);
    await tester.tap(targetDay);
    await tester.pumpAndSettle();
    final zoomOutButton = find.byKey(const ValueKey<String>('agenda-zoom-out'));
    await tester.ensureVisible(zoomOutButton);
    await tester.tap(zoomOutButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('agenda-month-day-grid')), findsOneWidget);
  });

  testWidgets('essential controls stay accessible after toolbar removal', (
    tester,
  ) async {
    final sessionController = await _buildSessionController();
    final controller = AgendaController(
      sessionController: sessionController,
      api: _FakeAgendaApi(),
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

    expect(find.widgetWithText(OutlinedButton, 'Hoje'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Novo agendamento'), findsOneWidget);
  });

  testWidgets('daily view preserves slot creation and appointment interaction', (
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
      initialViewMode: AgendaViewMode.day,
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

    final consultationCard = find.byKey(const ValueKey<String>('agenda-card-a-5'));
    await tester.ensureVisible(consultationCard);
    await tester.tap(consultationCard);
    await tester.pumpAndSettle();
    expect(controller.activeConsultation?.id, 'a-5');
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    final firstSlot = find.byKey(
      ValueKey<String>('agenda-slot-${DateTime(2026, 6, 24).toIso8601String()}-0'),
    );
    await tester.ensureVisible(firstSlot);
    await tester.tap(firstSlot);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('agenda-submit')), findsOneWidget);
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

int _countWidgetsWithKeyPrefix(String prefix) {
  return find
      .byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(prefix),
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
