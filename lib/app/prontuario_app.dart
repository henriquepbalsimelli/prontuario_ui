import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'router/app_router.dart';
import 'session/app_session_controller.dart';

class ProntuarioApp extends StatefulWidget {
  const ProntuarioApp({super.key});

  @override
  State<ProntuarioApp> createState() => _ProntuarioAppState();
}

class _ProntuarioAppState extends State<ProntuarioApp> {
  late final AppSessionController _sessionController;
  late final router = createRouter(_sessionController);

  @override
  void initState() {
    super.initState();
    _sessionController = AppSessionController()..restoreSession();
  }

  @override
  void dispose() {
    _sessionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Prontuario UI',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
    );
  }
}
