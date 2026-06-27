import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../app/app_theme.dart';
import '../../app/navigation/app_module_config.dart';
import '../../app/session/app_session_controller.dart';
import '../../app/session/patient_context.dart';
import '../agenda/sections/agenda_section.dart';
import '../prontuario/controllers/patient_evolutions_api.dart';
import '../prontuario/models/clinical_evolution.dart';
import '../prontuario/sections/patient_consultations_section.dart';
import '../prontuario/sections/patient_documents_section.dart';
import '../prontuario/sections/patient_exams_section.dart';
import '../prontuario/sections/patient_summary_section.dart';
import '../prontuario/sections/patient_timeline_section.dart';

class ModuleSectionPage extends StatefulWidget {
  const ModuleSectionPage({
    super.key,
    required this.sessionController,
    required this.module,
    required this.section,
    this.initialEvolutionId,
  });

  final AppSessionController sessionController;
  final AppModuleDefinition module;
  final AppSectionDefinition section;
  final String? initialEvolutionId;

  @override
  State<ModuleSectionPage> createState() => _ModuleSectionPageState();
}

class _ModuleSectionPageState extends State<ModuleSectionPage> {
  late Future<_SectionRealtimeData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  @override
  void didUpdateWidget(covariant ModuleSectionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section.id != widget.section.id ||
        oldWidget.module.id != widget.module.id ||
        oldWidget.sessionController.selectedPatient?.id !=
            widget.sessionController.selectedPatient?.id) {
      _dataFuture = _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.sessionController.selectedPatient;
    final hideSectionChrome = widget.section.id == 'evolucoes';
    final isAgendaModule = widget.module.id == 'agenda';
    final isGeneralPhotosModule = widget.module.id == 'fotos-gerais';
    final hidePatientBanner =
        const {
          'resumo',
          'dados',
          'consultas',
          'documentos',
          'linha-do-tempo',
          'registros-fotograficos',
        }.contains(widget.section.id) ||
        isAgendaModule ||
        isGeneralPhotosModule;
    final hideMetricsRow =
        const {
          'resumo',
          'dados',
          'consultas',
          'documentos',
          'linha-do-tempo',
          'registros-fotograficos',
        }.contains(widget.section.id) ||
        isAgendaModule ||
        isGeneralPhotosModule;

    return FutureBuilder<_SectionRealtimeData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!hideSectionChrome &&
                  !hidePatientBanner &&
                  patient != null) ...[
                _PatientBanner(patient: patient),
                const SizedBox(height: 20),
              ],
              if (snapshot.connectionState != ConnectionState.done)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                _LoadErrorCard(
                  message: snapshot.error.toString(),
                  onRetry: _reload,
                )
              else ...[
                if (!hideMetricsRow && !hideSectionChrome) ...[
                  _MetricsRow(
                    data: snapshot.data ?? const _SectionRealtimeData.empty(),
                  ),
                  const SizedBox(height: 20),
                ],
                _SectionContent(
                  sessionController: widget.sessionController,
                  module: widget.module,
                  section: widget.section,
                  patient: patient,
                  data: snapshot.data ?? const _SectionRealtimeData.empty(),
                  onPatientUpdated: _reload,
                  initialEvolutionId: widget.initialEvolutionId,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<_SectionRealtimeData> _loadData() async {
    final needConsultations = _needsConsultations();
    final needEvolutions = _needsEvolutions();
    final needImages = _needsImages();
    final needLesions = _needsLesions();

    final consultationsFuture =
        needConsultations && widget.sessionController.selectedPatient != null
        ? widget.sessionController.fetchConsultationsForSelectedPatient()
        : Future.value(const <ConsultationResponse>[]);
    final evolutionsFuture =
        needEvolutions && widget.sessionController.selectedPatient != null
        ? DioPatientEvolutionsApi(
            sessionController: widget.sessionController,
          ).listEvolutions(
            patientId: widget.sessionController.selectedPatient!.id,
            page: 1,
            pageSize: 20,
          )
        : Future.value(const <ClinicalEvolution>[]);
    final imagesFuture = needImages
        ? widget.sessionController.fetchImagesForSelectedPatient()
        : Future.value(const <ImageResponse>[]);
    final lesionsFuture = needLesions
        ? widget.sessionController.fetchLesionsForSelectedPatient()
        : Future.value(const <LesionResponse>[]);
    final patientDetailsFuture =
        widget.section.id == 'dados' &&
            widget.sessionController.selectedPatient != null
        ? widget.sessionController.fetchSelectedPatientDetails()
        : Future<PatientContext?>.value(
            widget.sessionController.selectedPatient,
          );

    final results = await Future.wait<dynamic>([
      consultationsFuture,
      evolutionsFuture,
      imagesFuture,
      lesionsFuture,
      patientDetailsFuture,
    ]);

    return _SectionRealtimeData(
      consultations: results[0] as List<ConsultationResponse>,
      evolutions: results[1] as List<ClinicalEvolution>,
      images: results[2] as List<ImageResponse>,
      lesions: results[3] as List<LesionResponse>,
      patient: results[4] as PatientContext?,
    );
  }

  bool _needsConsultations() {
    return const {
      'resumo',
      'dados',
      'consultas',
      'evolucoes',
      'documentos',
      'linha-do-tempo',
    }.contains(widget.section.id);
  }

  bool _needsEvolutions() {
    return const {'resumo', 'evolucoes'}.contains(widget.section.id);
  }

  bool _needsImages() {
    return widget.module.id == 'fotos-gerais' ||
        const {'resumo', 'registros-fotograficos'}.contains(widget.section.id);
  }

  bool _needsLesions() {
    return const {
      'resumo',
      'linha-do-tempo',
      'registros-fotograficos',
    }.contains(widget.section.id);
  }

  void _reload() {
    setState(() {
      _dataFuture = _loadData();
    });
  }
}

class _SectionContent extends StatelessWidget {
  const _SectionContent({
    required this.sessionController,
    required this.module,
    required this.section,
    required this.patient,
    required this.data,
    required this.onPatientUpdated,
    required this.initialEvolutionId,
  });

  final AppSessionController sessionController;
  final AppModuleDefinition module;
  final AppSectionDefinition section;
  final PatientContext? patient;
  final _SectionRealtimeData data;
  final VoidCallback onPatientUpdated;
  final String? initialEvolutionId;

  @override
  Widget build(BuildContext context) {
    if (module.id == 'agenda') {
      return AgendaSection(sessionController: sessionController);
    }

    if (module.id == 'fotos-gerais') {
      return const SizedBox.shrink();
    }

    if (section.id == 'resumo' && patient != null) {
      return PatientSummarySection(
        patient: patient!,
        evolutions: data.evolutions,
        consultations: data.consultations,
        images: data.images,
        lesions: data.lesions,
      );
    }

    if (section.id == 'consultas' && patient != null) {
      final currentPatient = patient!;
      return PatientConsultationsSection(
        key: ValueKey<String>('patient-consultations-${currentPatient.id}'),
        sessionController: sessionController,
        patientId: currentPatient.id,
      );
    }

    if (section.id == 'dados' && data.patient != null) {
      return _PatientDetailsCard(
        sessionController: sessionController,
        patient: data.patient!,
        onUpdated: onPatientUpdated,
      );
    }

    if (section.id == 'exames' && patient != null) {
      final currentPatient = patient!;
      return PatientExamsSection(
        key: ValueKey<String>('patient-exams-${currentPatient.id}'),
        sessionController: sessionController,
        patientId: currentPatient.id,
        consultations: data.consultations,
      );
    }

    if (section.id == 'documentos' && patient != null) {
      final currentPatient = patient!;
      return PatientDocumentsSection(
        key: ValueKey<String>('patient-documents-${currentPatient.id}'),
        sessionController: sessionController,
        patientId: currentPatient.id,
        consultations: data.consultations,
      );
    }

    if (section.id == 'linha-do-tempo' && patient != null) {
      final currentPatient = patient!;
      return PatientTimelineSection(
        key: ValueKey<String>('patient-timeline-${currentPatient.id}'),
        sessionController: sessionController,
        patientId: currentPatient.id,
        consultations: data.consultations,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 980;
        if (compact) {
          return Column(
            children: [
              _FeatureCard(
                title: section.panelTitle,
                items: section.panelItems,
              ),
              const SizedBox(height: 18),
              _RealtimeDataCard(data: data),
              const SizedBox(height: 18),
              _InsightCard(
                title: section.insightTitle,
                body: section.insightBody,
                summary: module.summary,
              ),
            ],
          );
        }

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _FeatureCard(
                    title: section.panelTitle,
                    items: section.panelItems,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  flex: 2,
                  child: _InsightCard(
                    title: section.insightTitle,
                    body: section.insightBody,
                    summary: module.summary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _RealtimeDataCard(data: data),
          ],
        );
      },
    );
  }
}

class _PatientBanner extends StatelessWidget {
  const _PatientBanner({required this.patient});

  final PatientContext patient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: nudeAccentSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: nudeAccent),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Icon(Icons.person_outline, color: primaryBrown),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Paciente ativo',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: nudeTextMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  patient.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                [patient.phone, patient.gender]
                    .whereType<String>()
                    .where((item) => item.isNotEmpty)
                    .join(' • '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientDetailsCard extends StatelessWidget {
  const _PatientDetailsCard({
    required this.sessionController,
    required this.patient,
    required this.onUpdated,
  });

  final AppSessionController sessionController;
  final PatientContext patient;
  final VoidCallback onUpdated;

  @override
  Widget build(BuildContext context) {
    final details = [
      _PatientDetailItem('Nome', patient.name),
      _PatientDetailItem(
        'Data de nascimento',
        patient.birthDate == null ? null : _formatDate(patient.birthDate!),
      ),
      _PatientDetailItem('Gênero', patient.gender),
      _PatientDetailItem('Telefone', patient.phone),
    ];

    return Container(
      width: double.infinity,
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
                  'Dados cadastrais',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openEditDialog(context),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 720;
              final children = [
                for (final detail in details)
                  _PatientDetailTile(label: detail.label, value: detail.value),
              ];

              if (compact) {
                return Column(children: children);
              }

              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final detail in details)
                    SizedBox(
                      width: (constraints.maxWidth - 14) / 2,
                      child: _PatientDetailTile(
                        label: detail.label,
                        value: detail.value,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            'Observações',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: nudeTextMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            patient.notes?.trim().isNotEmpty == true
                ? patient.notes!.trim()
                : 'Sem observações cadastradas.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: patient.notes?.trim().isNotEmpty == true
                  ? primaryBrownDark
                  : nudeTextMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditDialog(BuildContext context) async {
    final updated = await showDialog<PatientContext>(
      context: context,
      builder: (context) => _EditPatientDialog(
        sessionController: sessionController,
        patient: patient,
      ),
    );

    if (updated != null) {
      onUpdated();
    }
  }
}

class _PatientDetailItem {
  const _PatientDetailItem(this.label, this.value);

  final String label;
  final String? value;
}

class _PatientDetailTile extends StatelessWidget {
  const _PatientDetailTile({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final hasValue = value?.trim().isNotEmpty == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: nudeAccentSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: nudeTextMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasValue ? value!.trim() : 'Não informado',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: hasValue ? primaryBrownDark : nudeTextMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditPatientDialog extends StatefulWidget {
  const _EditPatientDialog({
    required this.sessionController,
    required this.patient,
  });

  final AppSessionController sessionController;
  final PatientContext patient;

  @override
  State<_EditPatientDialog> createState() => _EditPatientDialogState();
}

class _EditPatientDialogState extends State<_EditPatientDialog> {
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
  void initState() {
    super.initState();
    _birthDate = widget.patient.birthDate;
    _nameController.text = widget.patient.name;
    _birthDateController.text = _birthDate == null
        ? ''
        : _formatDate(_birthDate!);
    _genderController.text = widget.patient.gender ?? '';
    _phoneController.text = widget.patient.phone ?? '';
    _medicalHistoryController.text = widget.patient.medicalHistory ?? '';
    _notesController.text = widget.patient.notes ?? '';
  }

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
                        'Editar paciente',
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
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_birthDate != null)
                          IconButton(
                            tooltip: 'Limpar data',
                            onPressed: _isSaving ? null : _clearBirthDate,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        IconButton(
                          tooltip: 'Selecionar data',
                          onPressed: _isSaving ? null : _pickBirthDate,
                          icon: const Icon(Icons.calendar_month_outlined),
                        ),
                      ],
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

  void _clearBirthDate() {
    setState(() {
      _birthDate = null;
      _birthDateController.clear();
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
      final patient = await widget.sessionController.updatePatient(
        patientId: widget.patient.id,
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
}

String _formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.data});

  final _SectionRealtimeData data;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _MetricItem('Evoluções', data.evolutions.length.toString()),
      _MetricItem('Consultas', data.consultations.length.toString()),
      _MetricItem('Imagens', data.images.length.toString()),
      _MetricItem('Lesões', data.lesions.length.toString()),
    ];

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        for (final metric in metrics)
          _MetricCard(label: metric.label, value: metric.value),
      ],
    );
  }
}

class _MetricItem {
  const _MetricItem(this.label, this.value);

  final String label;
  final String value;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: nudeTextMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 7),
                  decoration: const BoxDecoration(
                    color: primaryBrown,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: nudeTextMuted,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.title,
    required this.body,
    required this.summary,
  });

  final String title;
  final String body;
  final String summary;

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            body,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: nudeTextMuted, height: 1.55),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              summary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RealtimeDataCard extends StatelessWidget {
  const _RealtimeDataCard({required this.data});

  final _SectionRealtimeData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dados reais vinculados ao paciente',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          if (data.isEmpty)
            Text(
              'Ainda não há registros retornados pela API para este paciente nesta combinação de módulo e seção.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: nudeTextMuted,
                height: 1.5,
              ),
            )
          else ...[
            if (data.consultations.isNotEmpty) ...[
              _DataGroup<ConsultationResponse>(
                title: 'Consultas',
                items: data.consultations.take(3).toList(),
                titleBuilder: (item) =>
                    item.chiefComplaint?.trim().isNotEmpty == true
                    ? item.chiefComplaint!.trim()
                    : 'Consulta sem queixa principal',
                subtitleBuilder: (item) {
                  final details =
                      [item.consultationDate?.toString(), item.conduct]
                          .whereType<String>()
                          .where((value) => value.isNotEmpty)
                          .join(' • ');
                  return details.isEmpty ? 'Sem detalhes adicionais.' : details;
                },
              ),
              const SizedBox(height: 18),
            ],
            if (data.images.isNotEmpty) ...[
              _DataGroup<ImageResponse>(
                title: 'Imagens',
                items: data.images.take(3).toList(),
                titleBuilder: (item) =>
                    item.bodyRegion?.trim().isNotEmpty == true
                    ? item.bodyRegion!.trim()
                    : item.type?.trim().isNotEmpty == true
                    ? item.type!.trim()
                    : 'Imagem sem região definida',
                subtitleBuilder: (item) {
                  final details =
                      [
                            item.type,
                            item.uploadStatus,
                            item.createdAt?.toIso8601String().split('T').first,
                          ]
                          .whereType<String>()
                          .where((value) => value.isNotEmpty)
                          .join(' • ');
                  return details.isEmpty ? item.s3Key : details;
                },
              ),
              const SizedBox(height: 18),
            ],
            if (data.lesions.isNotEmpty)
              _DataGroup<LesionResponse>(
                title: 'Lesões',
                items: data.lesions.take(3).toList(),
                titleBuilder: (item) => item.label?.trim().isNotEmpty == true
                    ? item.label!.trim()
                    : 'Lesão sem rótulo',
                subtitleBuilder: (item) {
                  final details =
                      [
                            item.bodyRegion,
                            item.status,
                            item.createdAt?.toIso8601String().split('T').first,
                          ]
                          .whereType<String>()
                          .where((value) => value.isNotEmpty)
                          .join(' • ');
                  return details.isEmpty ? 'Sem detalhes adicionais.' : details;
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _DataGroup<T> extends StatelessWidget {
  const _DataGroup({
    required this.title,
    required this.items,
    required this.titleBuilder,
    required this.subtitleBuilder,
  });

  final String title;
  final List<T> items;
  final String Function(T item) titleBuilder;
  final String Function(T item) subtitleBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (final item in items) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.circle, size: 12, color: primaryBrown),
            title: Text(
              titleBuilder(item),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              subtitleBuilder(item),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
            ),
          ),
          if (item != items.last) const Divider(height: 10),
        ],
      ],
    );
  }
}

class _LoadErrorCard extends StatelessWidget {
  const _LoadErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: errorSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: errorBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Falha ao carregar dados do paciente',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: errorText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: nudeTextMuted, height: 1.45),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _SectionRealtimeData {
  const _SectionRealtimeData({
    required this.consultations,
    required this.evolutions,
    required this.images,
    required this.lesions,
    required this.patient,
  });

  const _SectionRealtimeData.empty()
    : consultations = const [],
      evolutions = const [],
      images = const [],
      lesions = const [],
      patient = null;

  final List<ConsultationResponse> consultations;
  final List<ClinicalEvolution> evolutions;
  final List<ImageResponse> images;
  final List<LesionResponse> lesions;
  final PatientContext? patient;

  bool get isEmpty =>
      consultations.isEmpty &&
      evolutions.isEmpty &&
      images.isEmpty &&
      lesions.isEmpty;
}
