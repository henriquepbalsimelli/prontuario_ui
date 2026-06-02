import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../app/session/app_session_controller.dart';
import '../../app/session/patient_context.dart';

class PatientSelectionPage extends StatefulWidget {
  const PatientSelectionPage({
    super.key,
    required this.sessionController,
    this.embeddedInShell = false,
    this.onPatientSelectedRoute,
  });

  final AppSessionController sessionController;
  final bool embeddedInShell;
  final String? onPatientSelectedRoute;

  @override
  State<PatientSelectionPage> createState() => _PatientSelectionPageState();
}

class _PatientSelectionPageState extends State<PatientSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<PatientContext>> _patientsFuture;

  @override
  void initState() {
    super.initState();
    _patientsFuture = widget.sessionController.fetchPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(36),
            boxShadow: const [
              BoxShadow(
                color: shadowMedium,
                blurRadius: 30,
                offset: Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.embeddedInShell
                    ? 'Escolher paciente do prontuário'
                    : 'Selecionar paciente',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.embeddedInShell
                    ? 'Selecione o paciente para abrir o núcleo clínico. Agenda e fotos gerais continuam acessíveis sem esse contexto.'
                    : 'Escolha o paciente que vai orientar a navegação clínica desta sessão. As buscas e os módulos seguintes passam a operar sobre esse contexto.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: nudeTextMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Buscar paciente',
                  hintText: 'Digite nome, telefone ou observação',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: FutureBuilder<List<PatientContext>>(
                  future: _patientsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return _PatientSelectionError(
                        message: snapshot.error.toString(),
                        onRetry: _reloadPatients,
                      );
                    }

                    final query = _searchController.text.trim().toLowerCase();
                    final patients = snapshot.data ?? const <PatientContext>[];
                    final filtered = query.isEmpty
                        ? patients
                        : patients.where((patient) {
                            final haystack = [
                              patient.name,
                              patient.phone,
                              patient.gender,
                            ].whereType<String>().join(' ').toLowerCase();
                            return haystack.contains(query);
                          }).toList();

                    if (filtered.isEmpty) {
                      return _PatientSelectionEmpty(hasQuery: query.isNotEmpty);
                    }

                    return ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final patient = filtered[index];
                        return _PatientTile(
                          patient: patient,
                          onTap: () => _selectPatient(patient),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: widget.embeddedInShell
                    ? TextButton.icon(
                        onPressed: () {
                          context.go('/agenda/semanal');
                        },
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: const Text('Ir para agenda'),
                      )
                    : TextButton.icon(
                        onPressed: () async {
                          await widget.sessionController.logout();
                          if (context.mounted) {
                            context.go('/login');
                          }
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Sair da sessão'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.embeddedInShell) {
      return Padding(padding: const EdgeInsets.all(28), child: content);
    }

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [nudeSurface, nudeAccentSoft],
          ),
        ),
        child: SafeArea(
          child: Padding(padding: const EdgeInsets.all(24), child: content),
        ),
      ),
    );
  }

  void _reloadPatients() {
    setState(() {
      _patientsFuture = widget.sessionController.fetchPatients();
    });
  }

  Future<void> _selectPatient(PatientContext patient) async {
    await widget.sessionController.selectPatient(patient);
    if (!mounted) {
      return;
    }
    context.go(
      widget.onPatientSelectedRoute ??
          widget.sessionController.initialModuleRoute,
    );
  }
}

class _PatientTile extends StatelessWidget {
  const _PatientTile({required this.patient, required this.onTap});

  final PatientContext patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: nudeAccentSoft,
                child: Icon(Icons.person_outline, color: primaryBrown),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _subtitle(),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              FilledButton(onPressed: onTap, child: const Text('Selecionar')),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle() {
    final pieces = <String>[];
    if (patient.phone != null && patient.phone!.isNotEmpty) {
      pieces.add(patient.phone!);
    }
    if (patient.gender != null && patient.gender!.isNotEmpty) {
      pieces.add(patient.gender!);
    }
    if (pieces.isEmpty) {
      return 'Pronto para abrir o contexto clínico.';
    }
    return pieces.join(' • ');
  }
}

class _PatientSelectionError extends StatelessWidget {
  const _PatientSelectionError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Não foi possível carregar os pacientes.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: errorText,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: nudeTextMuted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientSelectionEmpty extends StatelessWidget {
  const _PatientSelectionEmpty({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              hasQuery
                  ? 'Nenhum paciente encontrado.'
                  : 'Nenhum paciente disponível.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasQuery
                  ? 'Ajuste o termo de busca para encontrar outro paciente.'
                  : 'Quando houver pacientes cadastrados, eles aparecerão aqui para seleção.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: nudeTextMuted,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
