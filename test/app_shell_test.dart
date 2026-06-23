import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openapi/openapi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/app_theme.dart';
import 'package:prontuario_ui/app/router/app_router.dart';
import 'package:prontuario_ui/app/session/app_session_controller.dart';
import 'package:prontuario_ui/app/session/patient_context.dart';
import 'package:prontuario_ui/app/shell/app_shell.dart';

void main() {
  testWidgets(
    'authenticated shell shows global header and hides session email',
    (WidgetTester tester) async {
      final controller = await _buildController(withPatient: true);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: AppShell(
            sessionController: controller,
            location: '/prontuario/resumo',
            onNavigate: (_) {},
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Paciente ativo'), findsOneWidget);
      expect(find.text('Maria Silva'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Buscar paciente por nome'), findsOneWidget);
      expect(find.text('doctor@example.com'), findsNothing);
      expect(find.text('Selecionar paciente'), findsNothing);
    },
  );

  testWidgets(
    'header keeps empty patient slot when there is no active patient',
    (WidgetTester tester) async {
      final controller = await _buildController(withPatient: false);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: AppShell(
            sessionController: controller,
            location: '/agenda/semanal',
            onNavigate: (_) {},
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Paciente ativo'), findsOneWidget);
      expect(find.text('Maria Silva'), findsNothing);
      expect(find.byTooltip('Encerrar contexto'), findsNothing);
    },
  );

  testWidgets(
    'pressing enter in patient search does not throw during menu open',
    (WidgetTester tester) async {
      final controller = _FakeAppSessionController();
      await controller.restoreSession();
      addTearDown(controller.dispose);

      controller.searchCompleter = Completer<List<PatientContext>>();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: AppShell(
            sessionController: controller,
            location: '/prontuario/resumo',
            onNavigate: (_) {},
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Maria');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(tester.takeException(), isNull);

      controller.searchCompleter!.complete(const <PatientContext>[]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'clicking Dados navigates to patient data without redirecting active patient',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'session.access_token': 'token',
        'session.token_type': 'bearer',
        'session.expires_in': 3600,
        'session.email': 'doctor@example.com',
        'session.doctor_id': 'doctor-1',
      });

      final controller = _FakeRouterSessionController();
      await controller.restoreSession();
      await controller.selectPatient(
        const PatientContext(
          id: 'patient-1',
          name: 'Maria Silva',
          phone: '(11) 99999-0000',
          gender: 'Feminino',
        ),
      );
      addTearDown(controller.dispose);

      final router = createRouter(controller);

      await tester.pumpWidget(
        MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.toString(), '/prontuario/resumo');

      expect(
        find.byKey(const ValueKey<String>('section-nav-dados')),
        findsOneWidget,
      );
      router.go('/prontuario/dados');
      await tester.pumpAndSettle();

      expect(router.state.uri.toString(), '/prontuario/dados');

      expect(find.text('Dados cadastrais'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Editar'), findsOneWidget);
      expect(router.state.uri.toString(), '/prontuario/dados');

      final navTileMaterial = _nearestMaterial(tester, find.text('Dados'));
      expect(navTileMaterial.color, primaryBrownDark);
    },
  );
}

Future<AppSessionController> _buildController({
  required bool withPatient,
}) async {
  SharedPreferences.setMockInitialValues({
    'session.access_token': 'token',
    'session.token_type': 'bearer',
    'session.expires_in': 3600,
    'session.email': 'doctor@example.com',
    'session.doctor_id': 'doctor-1',
  });

  final controller = AppSessionController();
  await controller.restoreSession();

  if (withPatient) {
    await controller.selectPatient(
      PatientContext(
        id: 'patient-1',
        name: 'Maria Silva',
        phone: '(11) 99999-0000',
        gender: 'Feminino',
      ),
    );
  }

  return controller;
}

class _FakeAppSessionController extends AppSessionController {
  Completer<List<PatientContext>>? searchCompleter;

  @override
  Future<List<PatientContext>> searchPatientsByName(String name) {
    return searchCompleter?.future ?? Future.value(const <PatientContext>[]);
  }
}

class _FakeRouterSessionController extends AppSessionController {
  @override
  Future<List<PatientContext>> fetchPatients({
    int page = 1,
    int pageSize = 50,
    String? name,
  }) async {
    return const <PatientContext>[
      PatientContext(
        id: 'patient-1',
        name: 'Maria Silva',
        phone: '(11) 99999-0000',
        gender: 'Feminino',
      ),
    ];
  }

  @override
  Future<PatientContext> fetchSelectedPatientDetails() async {
    return const PatientContext(
      id: 'patient-1',
      name: 'Maria Silva',
      phone: '(11) 99999-0000',
      gender: 'Feminino',
      notes: 'Paciente em acompanhamento.',
    );
  }

  @override
  Future<List<ConsultationResponse>> fetchConsultationsForSelectedPatient({
    int page = 1,
    int pageSize = 20,
  }) async {
    return const <ConsultationResponse>[];
  }

  @override
  Future<List<ImageResponse>> fetchImagesForSelectedPatient({
    int page = 1,
    int pageSize = 20,
  }) async {
    return const <ImageResponse>[];
  }

  @override
  Future<List<LesionResponse>> fetchLesionsForSelectedPatient({
    int page = 1,
    int pageSize = 20,
  }) async {
    return const <LesionResponse>[];
  }
}

Material _nearestMaterial(WidgetTester tester, Finder finder) {
  final element = tester.element(finder);
  Material? material;

  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Material) {
      material = widget;
      return false;
    }
    return true;
  });

  if (material == null) {
    throw StateError('No Material ancestor found for finder: $finder');
  }

  return material!;
}
