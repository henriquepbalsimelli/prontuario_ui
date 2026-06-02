import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../app/navigation/app_module_config.dart';
import '../../app/session/app_session_controller.dart';
import '../../app/session/patient_context.dart';
import 'widgets/prontuario_patient_list.dart';
import 'widgets/prontuario_patient_search.dart';

class ProntuarioHomePage extends StatefulWidget {
  const ProntuarioHomePage({super.key, required this.sessionController});

  final AppSessionController sessionController;

  @override
  State<ProntuarioHomePage> createState() => _ProntuarioHomePageState();
}

class _ProntuarioHomePageState extends State<ProntuarioHomePage> {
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
    return FutureBuilder<List<PatientContext>>(
      future: _patientsFuture,
      builder: (context, snapshot) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Prontuário',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: nudeTextMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Abrir contexto clínico',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  'O prontuário é o núcleo clínico. Selecione um paciente para abrir resumo, evoluções, documentos, linha do tempo e registros fotográficos do caso.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: nudeTextMuted,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 1040;
                  if (compact) {
                    return Column(
                      children: [
                        _ProntuarioIntroCard(
                          activePatient:
                              widget.sessionController.selectedPatient,
                          onClearPatient: _clearPatient,
                        ),
                        const SizedBox(height: 18),
                        _PatientLookupCard(
                          searchController: _searchController,
                          snapshot: snapshot,
                          activePatientId:
                              widget.sessionController.selectedPatient?.id,
                          onChanged: (_) => setState(() {}),
                          onRetry: _reloadPatients,
                          onSelectPatient: _selectPatient,
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 320,
                        child: _ProntuarioIntroCard(
                          activePatient:
                              widget.sessionController.selectedPatient,
                          onClearPatient: _clearPatient,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _PatientLookupCard(
                          searchController: _searchController,
                          snapshot: snapshot,
                          activePatientId:
                              widget.sessionController.selectedPatient?.id,
                          onChanged: (_) => setState(() {}),
                          onRetry: _reloadPatients,
                          onSelectPatient: _selectPatient,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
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
    context.go(prontuarioSummaryRoute);
  }

  Future<void> _clearPatient() async {
    await widget.sessionController.clearSelectedPatient();
    if (!mounted) {
      return;
    }
    setState(() {});
  }
}

class _ProntuarioIntroCard extends StatelessWidget {
  const _ProntuarioIntroCard({
    required this.activePatient,
    required this.onClearPatient,
  });

  final PatientContext? activePatient;
  final Future<void> Function() onClearPatient;

  @override
  Widget build(BuildContext context) {
    final highlights = <String>[
      'Resumo clínico e dados cadastrais',
      'Evoluções por data com comparação',
      'Documentos, linha do tempo e fotos',
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: nudeAccentSoft,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              activePatient == null ? 'Sem paciente ativo' : 'Paciente ativo',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            activePatient?.name ?? 'Selecione um paciente para iniciar',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            activePatient == null
                ? 'Agenda e fotos gerais continuam disponíveis sem esse contexto. O prontuário entra no detalhe clínico quando um paciente é escolhido.'
                : 'Retome o caso atual ou escolha outro paciente na lista ao lado para abrir o prontuário.',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: nudeTextMuted, height: 1.45),
          ),
          const SizedBox(height: 24),
          for (final item in highlights) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: primaryBrown,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: primaryBrownDark,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (activePatient != null)
                FilledButton.icon(
                  onPressed: () => context.go(prontuarioSummaryRoute),
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Continuar prontuário'),
                ),
              if (activePatient != null)
                OutlinedButton.icon(
                  onPressed: onClearPatient,
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Trocar paciente'),
                ),
              OutlinedButton.icon(
                onPressed: () => context.go('/agenda/semanal'),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Ver agenda'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/fotos-gerais/galeria'),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Ver fotos gerais'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PatientLookupCard extends StatelessWidget {
  const _PatientLookupCard({
    required this.searchController,
    required this.snapshot,
    required this.activePatientId,
    required this.onChanged,
    required this.onRetry,
    required this.onSelectPatient,
  });

  final TextEditingController searchController;
  final AsyncSnapshot<List<PatientContext>> snapshot;
  final String? activePatientId;
  final ValueChanged<String> onChanged;
  final VoidCallback onRetry;
  final ValueChanged<PatientContext> onSelectPatient;

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim().toLowerCase();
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

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pacientes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${filtered.length} resultado(s)',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ProntuarioPatientSearch(
            controller: searchController,
            onChanged: onChanged,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 560,
            child: Builder(
              builder: (context) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _ProntuarioLoadError(
                    message: snapshot.error.toString(),
                    onRetry: onRetry,
                  );
                }

                return ProntuarioPatientList(
                  patients: filtered,
                  activePatientId: activePatientId,
                  onSelectPatient: onSelectPatient,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProntuarioLoadError extends StatelessWidget {
  const _ProntuarioLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: errorSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: errorBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.warning_amber_rounded, color: errorText, size: 34),
          const SizedBox(height: 12),
          Text(
            'Falha ao carregar pacientes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: errorText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: errorText, height: 1.4),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
