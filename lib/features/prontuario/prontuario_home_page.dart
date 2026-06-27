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
              const SizedBox(height: 12),
              _PatientLookupCard(
                searchController: _searchController,
                snapshot: snapshot,
                activePatientId: widget.sessionController.selectedPatient?.id,
                onChanged: (_) => setState(() {}),
                onCreatePatient: _openCreatePatientDialog,
                onRetry: _reloadPatients,
                onSelectPatient: _selectPatient,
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

  Future<void> _openCreatePatientDialog() async {
    final patient = await showDialog<PatientContext>(
      context: context,
      builder: (context) =>
          _CreatePatientDialog(sessionController: widget.sessionController),
    );

    if (patient == null || !mounted) {
      return;
    }

    setState(() {
      _patientsFuture = widget.sessionController.fetchPatients();
    });
    context.go(prontuarioSummaryRoute);
  }

  Future<void> _selectPatient(PatientContext patient) async {
    await widget.sessionController.selectPatient(patient);
    if (!mounted) {
      return;
    }
    context.go(prontuarioSummaryRoute);
  }
}

class _PatientLookupCard extends StatelessWidget {
  const _PatientLookupCard({
    required this.searchController,
    required this.snapshot,
    required this.activePatientId,
    required this.onChanged,
    required this.onCreatePatient,
    required this.onRetry,
    required this.onSelectPatient,
  });

  final TextEditingController searchController;
  final AsyncSnapshot<List<PatientContext>> snapshot;
  final String? activePatientId;
  final ValueChanged<String> onChanged;
  final VoidCallback onCreatePatient;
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
              Text(
                'Pacientes',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Novo paciente',
                onPressed: onCreatePatient,
                icon: const Icon(Icons.add),
              ),
              const Spacer(),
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

class _CreatePatientDialog extends StatefulWidget {
  const _CreatePatientDialog({required this.sessionController});

  final AppSessionController sessionController;

  @override
  State<_CreatePatientDialog> createState() => _CreatePatientDialogState();
}

class _CreatePatientDialogState extends State<_CreatePatientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _genderController = TextEditingController();
  final _phoneController = TextEditingController();
  final _medicalHistoryController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _birthDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _genderController.dispose();
    _phoneController.dispose();
    _medicalHistoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Novo paciente',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: primaryBrownDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fechar',
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    hintText: 'Nome completo do paciente',
                  ),
                  maxLength: 255,
                  validator: (value) {
                    final name = value?.trim() ?? '';
                    if (name.isEmpty) {
                      return 'Informe o nome do paciente.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  readOnly: true,
                  enabled: !_isSaving,
                  controller: _birthDateController,
                  decoration: InputDecoration(
                    labelText: 'Data de nascimento',
                    hintText: 'Opcional',
                    suffixIcon: IconButton(
                      tooltip: 'Selecionar data',
                      onPressed: _isSaving ? null : _pickBirthDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                  ),
                  onTap: _isSaving ? null : _pickBirthDate,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _genderController,
                        enabled: !_isSaving,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Gênero',
                          hintText: 'Opcional',
                        ),
                        maxLength: 30,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        enabled: !_isSaving,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Telefone',
                          hintText: 'Opcional',
                        ),
                        maxLength: 40,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _medicalHistoryController,
                  enabled: !_isSaving,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Antecedentes',
                    hintText: 'Opcional',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  enabled: !_isSaving,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Observações',
                    hintText: 'Opcional',
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: errorSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: errorBorder),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: errorText,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _submit,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? 'Salvando' : 'Salvar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (selected == null || !mounted) {
      return;
    }

    setState(() {
      _birthDate = selected;
      _birthDateController.text = _formatDate(selected);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final patient = await widget.sessionController.createPatient(
        name: _nameController.text.trim(),
        birthDate: _birthDate,
        gender: _emptyToNull(_genderController.text),
        phone: _emptyToNull(_phoneController.text),
        medicalHistory: _emptyToNull(_medicalHistoryController.text),
        notes: _emptyToNull(_notesController.text),
      );

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(patient);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
        _isSaving = false;
      });
    }
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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
