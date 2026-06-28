import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../controllers/consultation_medications_draft_controller.dart';
import '../controllers/doctor_templates_api.dart';
import '../controllers/doctor_templates_controller.dart';
import '../models/continuous_medication.dart';
import '../models/doctor_template.dart';
import '../controllers/patient_consultations_controller.dart';
import '../widgets/consultation_continuous_medications_editor.dart';

class PatientConsultationsSection extends StatefulWidget {
  const PatientConsultationsSection({
    super.key,
    required this.sessionController,
    required this.patientId,
    this.controller,
  });

  final AppSessionController sessionController;
  final String patientId;
  final PatientConsultationsController? controller;

  @override
  State<PatientConsultationsSection> createState() =>
      _PatientConsultationsSectionState();
}

class _PatientConsultationsSectionState
    extends State<PatientConsultationsSection> {
  late final PatientConsultationsController _controller;
  final ScrollController _listScrollController = ScrollController();
  final GlobalKey<_ConsultationMainPaneState> _mainPaneKey =
      GlobalKey<_ConsultationMainPaneState>();

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        PatientConsultationsController(
          sessionController: widget.sessionController,
        );
    _controller.initializeForPatient(widget.patientId);
  }

  @override
  void didUpdateWidget(covariant PatientConsultationsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) {
      _controller.initializeForPatient(widget.patientId);
    }
  }

  @override
  void dispose() {
    _listScrollController.dispose();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final feedback = _controller.feedbackMessage;
        if (feedback != null && feedback.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(feedback)));
            _controller.clearFeedbackMessage();
          });
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 1100;
            final content = compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ConsultationsListPane(
                        controller: _controller,
                        scrollController: _listScrollController,
                        onCreate: () => _handleCreate(context),
                        onCopyLatest: () => _handleCopyLatest(context),
                        onSelect: (id) => _handleSelect(context, id),
                        onToggleComparison: _controller.toggleComparison,
                      ),
                      const SizedBox(height: 18),
                      _ConsultationMainPane(
                        key: _mainPaneKey,
                        controller: _controller,
                      ),
                      const SizedBox(height: 18),
                      _ConsultationComparisonBlock(
                        controller: _controller,
                        compact: true,
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 360,
                            child: _ConsultationsListPane(
                              controller: _controller,
                              scrollController: _listScrollController,
                              onCreate: () => _handleCreate(context),
                              onCopyLatest: () => _handleCopyLatest(context),
                              onSelect: (id) => _handleSelect(context, id),
                              onToggleComparison: _controller.toggleComparison,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: _ConsultationMainPane(
                              key: _mainPaneKey,
                              controller: _controller,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _ConsultationComparisonBlock(
                        controller: _controller,
                        compact: false,
                      ),
                    ],
                  );

            return content;
          },
        );
      },
    );
  }

  Future<void> _handleCreate(BuildContext context) async {
    if (!await _confirmDiscardIfNeeded(context)) {
      return;
    }
    _controller.startCreate();
  }

  Future<void> _handleSelect(
    BuildContext context,
    String consultationId,
  ) async {
    if (!await _confirmDiscardIfNeeded(context)) {
      return;
    }
    await _controller.selectConsultation(consultationId);
  }

  Future<void> _handleCopyLatest(BuildContext context) async {
    if (!await _confirmDiscardIfNeeded(context)) {
      return;
    }
    final copied = await _controller.copyLatest();
    if (!copied || !_listScrollController.hasClients) {
      return;
    }
    await _listScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeInOutCubic,
    );
    if (!mounted) {
      return;
    }
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) {
        return;
      }
      _controller.clearHighlightedConsultation();
    });
  }

  Future<bool> _confirmDiscardIfNeeded(BuildContext context) async {
    final hasPendingLocalChanges =
        _mainPaneKey.currentState?.hasPendingLocalChanges ?? false;
    if (!_controller.isDirty && !hasPendingLocalChanges) {
      return true;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('Existem alterações não salvas nesta consulta.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar editando'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}

class _ConsultationsListPane extends StatelessWidget {
  const _ConsultationsListPane({
    required this.controller,
    required this.scrollController,
    required this.onCreate,
    required this.onCopyLatest,
    required this.onSelect,
    required this.onToggleComparison,
  });

  final PatientConsultationsController controller;
  final ScrollController scrollController;
  final VoidCallback onCreate;
  final VoidCallback onCopyLatest;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onToggleComparison;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: SizedBox(
        height: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Consultas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'copy') {
                      onCopyLatest();
                      return;
                    }
                    onCreate();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'copy',
                      child: Text('Copiar anterior'),
                    ),
                    PopupMenuItem(
                      value: 'blank',
                      child: Text('Nova em branco'),
                    ),
                  ],
                  child: const _NewConsultationButton(),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: _ConsultationsListBody(
                controller: controller,
                scrollController: scrollController,
                onSelect: onSelect,
                onToggleComparison: onToggleComparison,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsultationsListBody extends StatelessWidget {
  const _ConsultationsListBody({
    required this.controller,
    required this.scrollController,
    required this.onSelect,
    required this.onToggleComparison,
  });

  final PatientConsultationsController controller;
  final ScrollController scrollController;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onToggleComparison;

  @override
  Widget build(BuildContext context) {
    if (controller.isListLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.listError != null && controller.items.isEmpty) {
      return _InlineErrorState(
        message: controller.listError!,
        onRetry: controller.retryList,
      );
    }
    if (controller.items.isEmpty) {
      return const _EmptyState(
        title: 'Nenhuma consulta registrada',
        body:
            'Crie a primeira consulta para iniciar o histórico de atendimentos.',
      );
    }

    return Scrollbar(
      controller: scrollController,
      child: ListView(
        controller: scrollController,
        children: [
          for (final item in controller.items) ...[
            _ConsultationHistoryTile(
              consultation: item,
              isHighlighted: controller.highlightedConsultationId == item.id,
              isActive:
                  controller.activeConsultation?.id == item.id &&
                  controller.mode == PatientConsultationViewMode.reading,
              isSelectedForComparison: controller.isSelectedForComparison(
                item.id,
              ),
              onTap: () => onSelect(item.id),
              onToggleComparison: () => onToggleComparison(item.id),
            ),
            const SizedBox(height: 12),
          ],
          if (controller.listError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                controller.listError!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: errorText),
              ),
            ),
          if (controller.hasMore)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: controller.isLoadingMore
                    ? null
                    : controller.loadMore,
                child: Text(
                  controller.isLoadingMore ? 'Carregando...' : 'Carregar mais',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NewConsultationButton extends StatelessWidget {
  const _NewConsultationButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: primaryBrown,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            'Nova consulta',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ConsultationHistoryTile extends StatelessWidget {
  const _ConsultationHistoryTile({
    required this.consultation,
    required this.isHighlighted,
    required this.isActive,
    required this.isSelectedForComparison,
    required this.onTap,
    required this.onToggleComparison,
  });

  final ConsultationResponse consultation;
  final bool isHighlighted;
  final bool isActive;
  final bool isSelectedForComparison;
  final VoidCallback onTap;
  final VoidCallback onToggleComparison;

  @override
  Widget build(BuildContext context) {
    final date = consultation.consultationDate?.toDateTime();
    final complaint = (consultation.chiefComplaint ?? '').trim();
    final conduct = (consultation.conduct ?? '').trim();
    final exam = (consultation.physicalExam ?? '').trim();
    return Material(
      color: isActive ? nudeAccentSoft : Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 850),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isHighlighted ? nudeAccentSoft : null,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isHighlighted
                  ? primaryBrownDark
                  : isActive
                  ? primaryBrown
                  : isSelectedForComparison
                  ? successBorder
                  : nudeAccent,
              width: isHighlighted
                  ? 2
                  : isActive
                  ? 1.5
                  : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date == null ? 'Consulta sem data' : _formatDate(date),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: primaryBrown,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      complaint.isEmpty
                          ? 'Consulta sem queixa principal'
                          : complaint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: onToggleComparison,
                    child: Text(
                      isSelectedForComparison ? 'Remover' : 'Comparar',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                conduct.isNotEmpty
                    ? conduct
                    : exam.isNotEmpty
                    ? exam
                    : 'Sem resumo clínico disponível.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: nudeTextMuted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsultationMainPane extends StatefulWidget {
  const _ConsultationMainPane({super.key, required this.controller});

  final PatientConsultationsController controller;

  @override
  State<_ConsultationMainPane> createState() => _ConsultationMainPaneState();
}

class _ConsultationMainPaneState extends State<_ConsultationMainPane> {
  late final TextEditingController _diagnosisController;
  late final TextEditingController _notesController;
  late final TextEditingController _chiefComplaintController;
  late final TextEditingController _physicalExamController;
  late final TextEditingController _conductController;
  late final TextEditingController _antecedentsController;
  late final ConsultationMedicationsDraftController _medicationsDraftController;
  bool _isSyncingTextControllers = false;
  int _lastMedicationSnapshotVersion = -1;
  List<ContinuousMedicationDraft> _baselineMedicationDrafts =
      const <ContinuousMedicationDraft>[];

  bool get hasPendingLocalChanges => !_areDraftListsEqual(
    _medicationsDraftController.drafts,
    _baselineMedicationDrafts,
  );

  @override
  void initState() {
    super.initState();
    _diagnosisController = TextEditingController();
    _notesController = TextEditingController();
    _chiefComplaintController = TextEditingController();
    _physicalExamController = TextEditingController();
    _conductController = TextEditingController();
    _antecedentsController = TextEditingController();
    _medicationsDraftController = ConsultationMedicationsDraftController(
      initialDrafts: widget.controller.continuousMedicationDrafts,
    );
    _baselineMedicationDrafts = widget.controller.continuousMedicationDrafts;
    _lastMedicationSnapshotVersion =
        widget.controller.medicationSnapshotVersion;
    widget.controller.addListener(_handleControllerChanged);
    _diagnosisController.addListener(_handleDiagnosisChanged);
    _notesController.addListener(_handleNotesChanged);
    _chiefComplaintController.addListener(_handleChiefComplaintChanged);
    _physicalExamController.addListener(_handlePhysicalExamChanged);
    _conductController.addListener(_handleConductChanged);
    _antecedentsController.addListener(_handleAntecedentsChanged);
    _syncFromController();
  }

  @override
  void didUpdateWidget(covariant _ConsultationMainPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) {
      return;
    }
    oldWidget.controller.removeListener(_handleControllerChanged);
    widget.controller.addListener(_handleControllerChanged);
    _baselineMedicationDrafts = widget.controller.continuousMedicationDrafts;
    _lastMedicationSnapshotVersion =
        widget.controller.medicationSnapshotVersion;
    _medicationsDraftController.setDrafts(
      _baselineMedicationDrafts,
      notify: false,
    );
    _syncFromController();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _diagnosisController.removeListener(_handleDiagnosisChanged);
    _notesController.removeListener(_handleNotesChanged);
    _chiefComplaintController.removeListener(_handleChiefComplaintChanged);
    _physicalExamController.removeListener(_handlePhysicalExamChanged);
    _conductController.removeListener(_handleConductChanged);
    _antecedentsController.removeListener(_handleAntecedentsChanged);
    _diagnosisController.dispose();
    _notesController.dispose();
    _chiefComplaintController.dispose();
    _physicalExamController.dispose();
    _conductController.dispose();
    _antecedentsController.dispose();
    _medicationsDraftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final editable = controller.mode != PatientConsultationViewMode.reading;
    final active = controller.activeConsultation;

    return KeyedSubtree(
      key: const ValueKey<String>('consultation-main-pane'),
      child: _CardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    controller.mode == PatientConsultationViewMode.creating
                        ? 'Nova consulta'
                        : 'Detalhe da consulta',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (controller.mode == PatientConsultationViewMode.reading)
                  FilledButton.icon(
                    onPressed: active == null ? null : controller.startEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar'),
                  ),
                if (editable) ...[
                  TextButton(
                    onPressed: controller.isSubmitting
                        ? null
                        : controller.cancelEditing,
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: controller.isSubmitting ? null : _handleSubmit,
                    child: Text(
                      controller.isSubmitting ? 'Salvando...' : 'Salvar',
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            if (controller.detailError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  controller.detailError!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: errorText),
                ),
              ),
            if (controller.submitError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  controller.submitError!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: errorText),
                ),
              ),
            if (controller.isDetailLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (active == null &&
                controller.mode == PatientConsultationViewMode.reading)
              const _EmptyState(
                title: 'Selecione uma consulta',
                body: 'Abra um item da lista ou crie uma nova consulta.',
              )
            else ...[
              _ConsultationDateField(
                value: controller.consultationDate,
                readOnly: !editable,
                onChanged: controller.updateConsultationDate,
              ),
              const SizedBox(height: 16),
              _TextAreaField(
                label: 'Diagnóstico',
                controller: _diagnosisController,
                readOnly: !editable,
                minLines: 2,
              ),
              const SizedBox(height: 16),
              _TextAreaField(
                label: 'Observações da consulta/agendamento',
                controller: _notesController,
                readOnly: !editable,
                minLines: 2,
              ),
              const SizedBox(height: 16),
              _TextAreaField(
                label: 'Queixa principal',
                controller: _chiefComplaintController,
                readOnly: !editable,
                minLines: 2,
              ),
              const SizedBox(height: 16),
              _TextAreaField(
                label: 'Exame físico',
                controller: _physicalExamController,
                readOnly: !editable,
                minLines: 4,
              ),
              const SizedBox(height: 16),
              _TextAreaField(
                label: 'Conduta',
                controller: _conductController,
                readOnly: !editable,
                minLines: 4,
              ),
              const SizedBox(height: 16),
              _TextAreaField(
                label: 'Antecedentes da consulta',
                controller: _antecedentsController,
                readOnly: !editable || controller.isSnapshotsLoading,
                minLines: 5,
              ),
              const SizedBox(height: 16),
              ConsultationContinuousMedicationsEditor(
                controller: _medicationsDraftController,
                readOnly: !editable,
                isLoading: controller.isSnapshotsLoading,
              ),
              if (editable) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _openConductTemplateDialog(context),
                    icon: const Icon(Icons.auto_stories_outlined),
                    label: const Text('Carregar modelo na conduta'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  void _handleControllerChanged() {
    if (!mounted) {
      return;
    }
    _syncFromController();
  }

  void _syncFromController() {
    _isSyncingTextControllers = true;
    try {
      _syncTextController(_diagnosisController, widget.controller.diagnosis);
      _syncTextController(_notesController, widget.controller.notes);
      _syncTextController(
        _chiefComplaintController,
        widget.controller.chiefComplaint,
      );
      _syncTextController(
        _physicalExamController,
        widget.controller.physicalExam,
      );
      _syncTextController(_conductController, widget.controller.conduct);
      _syncTextController(
        _antecedentsController,
        widget.controller.antecedents,
      );
      if (_lastMedicationSnapshotVersion !=
          widget.controller.medicationSnapshotVersion) {
        _lastMedicationSnapshotVersion =
            widget.controller.medicationSnapshotVersion;
        _baselineMedicationDrafts =
            widget.controller.continuousMedicationDrafts;
        _medicationsDraftController.setDrafts(
          _baselineMedicationDrafts,
          notify: false,
        );
      }
    } finally {
      _isSyncingTextControllers = false;
    }
  }

  void _syncTextController(TextEditingController controller, String value) {
    if (controller.text == value) {
      return;
    }
    controller.text = value;
    controller.selection = TextSelection.collapsed(offset: value.length);
  }

  void _handleDiagnosisChanged() {
    if (_isSyncingTextControllers) {
      return;
    }
    widget.controller.updateDiagnosis(_diagnosisController.text, notify: false);
  }

  void _handleNotesChanged() {
    if (_isSyncingTextControllers) {
      return;
    }
    widget.controller.updateNotes(_notesController.text, notify: false);
  }

  void _handleChiefComplaintChanged() {
    if (_isSyncingTextControllers) {
      return;
    }
    widget.controller.updateChiefComplaint(
      _chiefComplaintController.text,
      notify: false,
    );
  }

  void _handlePhysicalExamChanged() {
    if (_isSyncingTextControllers) {
      return;
    }
    widget.controller.updatePhysicalExam(
      _physicalExamController.text,
      notify: false,
    );
  }

  void _handleConductChanged() {
    if (_isSyncingTextControllers) {
      return;
    }
    widget.controller.updateConduct(_conductController.text, notify: false);
  }

  void _handleAntecedentsChanged() {
    if (_isSyncingTextControllers) {
      return;
    }
    widget.controller.updateAntecedents(
      _antecedentsController.text,
      notify: false,
    );
  }

  Future<void> _handleSubmit() async {
    await widget.controller.submit(
      medicationDrafts: _medicationsDraftController.drafts,
    );
  }

  bool _areDraftListsEqual(
    List<ContinuousMedicationDraft> left,
    List<ContinuousMedicationDraft> right,
  ) {
    if (left.length != right.length) {
      return false;
    }
    for (var index = 0; index < left.length; index++) {
      final a = left[index];
      final b = right[index];
      if (a.draftKey != b.draftKey ||
          a.id != b.id ||
          a.name != b.name ||
          a.dosage != b.dosage ||
          a.notes != b.notes ||
          a.active != b.active) {
        return false;
      }
    }
    return true;
  }

  Future<void> _openConductTemplateDialog(BuildContext context) async {
    final selectedTemplate = await showDialog<DoctorTemplate>(
      context: context,
      builder: (context) => _ConductTemplatePickerDialog(
        sessionController: widget.controller.sessionController,
      ),
    );
    if (!context.mounted || selectedTemplate == null) {
      return;
    }
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aplicar modelo'),
        content: Text(
          'Como deseja aplicar "${selectedTemplate.title}" na conduta?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('append'),
            child: const Text('Anexar ao final'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('replace'),
            child: const Text('Substituir'),
          ),
        ],
      ),
    );
    if (action == null) {
      return;
    }
    final current = widget.controller.conduct.trim();
    final templateBody = selectedTemplate.body.trim();
    final nextValue = action == 'replace' || current.isEmpty
        ? templateBody
        : '$current\n\n$templateBody';
    widget.controller.updateConduct(nextValue);
  }
}

class _ConductTemplatePickerDialog extends StatefulWidget {
  const _ConductTemplatePickerDialog({required this.sessionController});

  final AppSessionController sessionController;

  @override
  State<_ConductTemplatePickerDialog> createState() =>
      _ConductTemplatePickerDialogState();
}

class _ConductTemplatePickerDialogState
    extends State<_ConductTemplatePickerDialog> {
  late final DoctorTemplatesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DoctorTemplatesController(
      api: DioDoctorTemplatesApi(sessionController: widget.sessionController),
    );
    _controller.load(type: 'conduct');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return AlertDialog(
          title: const Text('Modelos de conduta'),
          content: SizedBox(
            width: 560,
            child: _controller.errorMessage != null
                ? Text(
                    _controller.errorMessage!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: errorText),
                  )
                : _controller.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _controller.items.isEmpty
                ? const Text('Nenhum modelo de conduta cadastrado.')
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _controller.items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _controller.items[index];
                        return ListTile(
                          title: Text(item.title),
                          subtitle: Text(
                            item.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }
}

class _ConsultationComparisonBlock extends StatelessWidget {
  const _ConsultationComparisonBlock({
    required this.controller,
    required this.compact,
  });

  final PatientConsultationsController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final items = controller.comparisonItems;
    return KeyedSubtree(
      key: const ValueKey<String>('consultation-comparison-pane'),
      child: _CardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comparação de consultas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Selecione até 3 consultas na lista lateral para comparar.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
            ),
            const SizedBox(height: 18),
            if (items.isEmpty)
              const _EmptyState(
                title: 'Nenhuma consulta em comparação',
                body: 'Use o controle "Comparar" em cada item da lista.',
              )
            else if (compact)
              SizedBox(
                height: 320,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: 320,
                    child: _ComparisonCard(
                      consultation: items[index],
                      onRemove: () =>
                          controller.toggleComparison(items[index].id),
                    ),
                  ),
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < items.length; index++) ...[
                    Expanded(
                      child: _ComparisonCard(
                        consultation: items[index],
                        onRemove: () =>
                            controller.toggleComparison(items[index].id),
                      ),
                    ),
                    if (index < items.length - 1) const SizedBox(width: 12),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.consultation, required this.onRemove});

  final ConsultationResponse consultation;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final date = consultation.consultationDate?.toDateTime();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF8F2),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  date == null ? 'Consulta sem data' : _formatDate(date),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: primaryBrown,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(onPressed: onRemove, child: const Text('Remover')),
            ],
          ),
          const SizedBox(height: 12),
          _ComparisonField(
            label: 'Queixa principal',
            value: consultation.chiefComplaint,
            emptyText: 'Queixa principal não informada.',
          ),
          const SizedBox(height: 12),
          _ComparisonField(
            label: 'Exame físico',
            value: consultation.physicalExam,
            emptyText: 'Exame físico não informado.',
          ),
          const SizedBox(height: 12),
          _ComparisonField(
            label: 'Conduta',
            value: consultation.conduct,
            emptyText: 'Conduta não informada.',
          ),
        ],
      ),
    );
  }
}

class _ComparisonField extends StatelessWidget {
  const _ComparisonField({
    required this.label,
    required this.value,
    required this.emptyText,
  });

  final String label;
  final String? value;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final normalized = value?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          normalized.isEmpty ? emptyText : normalized,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted, height: 1.45),
        ),
      ],
    );
  }
}

class _ConsultationDateField extends StatelessWidget {
  const _ConsultationDateField({
    required this.value,
    required this.readOnly,
    required this.onChanged,
  });

  final DateTime? value;
  final bool readOnly;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: readOnly
          ? null
          : () async {
              final now = value ?? DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                onChanged(picked);
              }
            },
      child: InputDecorator(
        decoration: const InputDecoration(labelText: 'Data da consulta'),
        child: Text(value == null ? 'Não informada' : _formatDate(value!)),
      ),
    );
  }
}

class _TextAreaField extends StatelessWidget {
  const _TextAreaField({
    required this.label,
    required this.controller,
    required this.readOnly,
    this.minLines = 3,
  });

  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      minLines: minLines,
      maxLines: null,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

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
      child: child,
    );
  }
}

class _InlineErrorState extends StatelessWidget {
  const _InlineErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: errorText),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
