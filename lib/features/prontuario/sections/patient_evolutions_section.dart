import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../controllers/patient_evolutions_controller.dart';
import '../models/clinical_evolution.dart';

class PatientEvolutionsSection extends StatefulWidget {
  const PatientEvolutionsSection({
    super.key,
    required this.sessionController,
    required this.patientId,
    this.initialEvolutionId,
    this.controller,
  });

  final AppSessionController sessionController;
  final String patientId;
  final String? initialEvolutionId;
  final PatientEvolutionsController? controller;

  @override
  State<PatientEvolutionsSection> createState() => _PatientEvolutionsSectionState();
}

class _PatientEvolutionsSectionState extends State<PatientEvolutionsSection> {
  late final PatientEvolutionsController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        PatientEvolutionsController(sessionController: widget.sessionController);
    _controller.initializeForPatient(widget.patientId);
    _openInitialEvolutionIfNeeded();
  }

  @override
  void didUpdateWidget(covariant PatientEvolutionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) {
      _controller.initializeForPatient(widget.patientId);
    }
    if (oldWidget.initialEvolutionId != widget.initialEvolutionId) {
      _openInitialEvolutionIfNeeded();
    }
  }

  @override
  void dispose() {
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
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HistoryPane(
                    controller: _controller,
                    onCreate: () => _handleCreate(context),
                    onSelect: (id) => _handleSelect(context, id),
                    height: 480,
                  ),
                  const SizedBox(height: 18),
                  _MainPane(controller: _controller),
                  const SizedBox(height: 18),
                  _ComparisonPane(controller: _controller, compact: true),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 360,
                      child: _HistoryPane(
                        controller: _controller,
                        onCreate: () => _handleCreate(context),
                        onSelect: (id) => _handleSelect(context, id),
                        height: 640,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(child: _MainPane(controller: _controller)),
                  ],
                ),
                const SizedBox(height: 18),
                _ComparisonPane(controller: _controller, compact: false),
              ],
            );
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

  Future<void> _handleSelect(BuildContext context, String evolutionId) async {
    if (!await _confirmDiscardIfNeeded(context)) {
      return;
    }
    await _controller.selectEvolution(evolutionId);
  }

  Future<bool> _confirmDiscardIfNeeded(BuildContext context) async {
    if (!_controller.isDirty) {
      return true;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text(
          'Existem alterações não salvas nesta evolução clínica.',
        ),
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

  void _openInitialEvolutionIfNeeded() {
    final initialEvolutionId = widget.initialEvolutionId;
    if (initialEvolutionId == null || initialEvolutionId.isEmpty) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await _controller.selectEvolution(initialEvolutionId);
    });
  }
}

class _HistoryPane extends StatelessWidget {
  const _HistoryPane({
    required this.controller,
    required this.onCreate,
    required this.onSelect,
    this.height = 560,
  });

  final PatientEvolutionsController controller;
  final VoidCallback onCreate;
  final ValueChanged<String> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Histórico de evoluções',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add),
                  label: const Text('Nova evolução'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: _HistoryPaneBody(
                controller: controller,
                onSelect: onSelect,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryPaneBody extends StatelessWidget {
  const _HistoryPaneBody({
    required this.controller,
    required this.onSelect,
  });

  final PatientEvolutionsController controller;
  final ValueChanged<String> onSelect;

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
        title: 'Nenhuma evolução clínica registrada',
        body: 'Crie a primeira evolução para iniciar o histórico longitudinal.',
      );
    }

    return Scrollbar(
      child: ListView(
        children: [
          for (final item in controller.items) ...[
            _EvolutionHistoryTile(
              evolution: item,
              isActive: controller.activeEvolution?.id == item.id &&
                  controller.mode == PatientEvolutionViewMode.reading,
              isCompared: controller.isSelectedForComparison(item.id),
              onOpen: () => onSelect(item.id),
              onToggleCompare: () => controller.toggleComparison(item.id),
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
                onPressed: controller.isLoadingMore ? null : controller.loadMore,
                child: controller.isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Carregar mais'),
              ),
            ),
        ],
      ),
    );
  }
}

class _MainPane extends StatefulWidget {
  const _MainPane({required this.controller});

  final PatientEvolutionsController controller;

  @override
  State<_MainPane> createState() => _MainPaneState();
}

class _MainPaneState extends State<_MainPane> {
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant _MainPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newValue = widget.controller.content;
    if (_contentController.text != newValue) {
      _contentController.value = TextEditingValue(
        text: newValue,
        selection: TextSelection.collapsed(offset: newValue.length),
      );
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final mode = controller.mode;
    final isReadOnly = mode == PatientEvolutionViewMode.reading;
    final active = controller.activeEvolution;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  switch (mode) {
                    PatientEvolutionViewMode.creating => 'Nova evolução clínica',
                    PatientEvolutionViewMode.editing => 'Editar evolução clínica',
                    PatientEvolutionViewMode.reading => 'Detalhe da evolução clínica',
                  },
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isReadOnly && active != null)
                FilledButton.icon(
                  onPressed: controller.startEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (controller.detailError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                controller.detailError!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: errorText,
                ),
              ),
            ),
          if (isReadOnly && active == null)
            const _EmptyState(
              title: 'Selecione uma evolução clínica',
              body: 'Ao abrir uma evolução, os detalhes completos aparecem aqui.',
            )
          else if (isReadOnly && active != null)
            _EvolutionReadOnlyView(
              evolution: active,
              consultationLabel: _consultationLabel(controller, active.consultationId),
            )
          else
            Column(
              children: [
                _DateTimeField(
                  label: 'Data e hora da ocorrência',
                  value: controller.occurredAt,
                  onChanged: controller.updateOccurredAt,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: controller.originType,
                  decoration: const InputDecoration(labelText: 'Origem clínica'),
                  items: [
                    for (final key in clinicalEvolutionOriginTypes)
                      DropdownMenuItem<String>(
                        value: key,
                        child: Text(clinicalEvolutionOriginLabels[key]!),
                      ),
                  ],
                  onChanged: controller.isSubmitting ? null : controller.updateOriginType,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String?>(
                  initialValue: controller.consultationId,
                  decoration: InputDecoration(
                    labelText: 'Consulta vinculada (opcional)',
                    helperText: controller.isConsultationsLoading
                        ? 'Carregando consultas...'
                        : null,
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Sem vínculo com consulta'),
                    ),
                    for (final item in controller.consultations)
                      DropdownMenuItem<String?>(
                        value: item.id,
                        child: Text(item.label),
                      ),
                  ],
                  onChanged: controller.isSubmitting
                      ? null
                      : controller.updateConsultationId,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _contentController,
                  enabled: !controller.isSubmitting,
                  maxLines: 12,
                  onChanged: controller.updateContent,
                  decoration: const InputDecoration(
                    labelText: 'Conteúdo clínico',
                    alignLabelWithHint: true,
                  ),
                ),
                if (controller.submitError != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      controller.submitError!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: errorText,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    FilledButton(
                      onPressed: controller.isSubmitting
                          ? null
                          : () => controller.submit(),
                      child: controller.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Salvar'),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: controller.isSubmitting
                          ? null
                          : controller.cancelEditing,
                      child: const Text('Cancelar'),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  String? _consultationLabel(
    PatientEvolutionsController controller,
    String? consultationId,
  ) {
    if (consultationId == null) {
      return null;
    }
    for (final item in controller.consultations) {
      if (item.id == consultationId) {
        return item.label;
      }
    }
    return 'Consulta vinculada';
  }
}

class _ComparisonPane extends StatelessWidget {
  const _ComparisonPane({required this.controller, required this.compact});

  final PatientEvolutionsController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Comparação de evoluções',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selecione até 3 evoluções no histórico lateral para comparar.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
          ),
          const SizedBox(height: 18),
          if (controller.comparisonItems.isEmpty)
            const _EmptyState(
              title: 'Nenhuma evolução em comparação',
              body: 'Use o controle "Comparar" em cada item do histórico.',
            )
          else if (compact)
            SizedBox(
              height: 320,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: controller.comparisonItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = controller.comparisonItems[index];
                  return SizedBox(
                    width: 320,
                    child: _EvolutionComparisonCard(
                      evolution: item,
                      onRemove: () => controller.toggleComparison(item.id),
                    ),
                  );
                },
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in controller.comparisonItems) ...[
                  Expanded(
                    child: _EvolutionComparisonCard(
                      evolution: item,
                      onRemove: () => controller.toggleComparison(item.id),
                    ),
                  ),
                  if (item.id != controller.comparisonItems.last.id)
                    const SizedBox(width: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _EvolutionHistoryTile extends StatelessWidget {
  const _EvolutionHistoryTile({
    required this.evolution,
    required this.isActive,
    required this.isCompared,
    required this.onOpen,
    required this.onToggleCompare,
  });

  final ClinicalEvolution evolution;
  final bool isActive;
  final bool isCompared;
  final VoidCallback onOpen;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? successSurface : nudeAccentSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive ? primaryBrown : nudeAccent,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDateTime(evolution.occurredAt.toLocal()),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilterChip(
                  label: Text(isCompared ? 'Na comparação' : 'Comparar'),
                  selected: isCompared,
                  onSelected: (_) => onToggleCompare(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              evolution.originLabel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: nudeTextMuted,
              ),
            ),
            if (evolution.hasLinkedConsultation) ...[
              const SizedBox(height: 4),
              Text(
                'Consulta vinculada',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: primaryBrown,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _excerpt(evolution.content),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: primaryBrownDark,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvolutionReadOnlyView extends StatelessWidget {
  const _EvolutionReadOnlyView({
    required this.evolution,
    required this.consultationLabel,
  });

  final ClinicalEvolution evolution;
  final String? consultationLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _MetaChip(label: _formatDateTime(evolution.occurredAt.toLocal())),
            _MetaChip(label: evolution.originLabel),
            if (consultationLabel != null)
              _MetaChip(label: consultationLabel!, highlighted: true),
          ],
        ),
        const SizedBox(height: 18),
        SelectableText(
          evolution.content,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: primaryBrownDark,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

class _EvolutionComparisonCard extends StatelessWidget {
  const _EvolutionComparisonCard({
    required this.evolution,
    required this.onRemove,
  });

  final ClinicalEvolution evolution;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: nudeAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatDateTime(evolution.occurredAt.toLocal()),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: primaryBrownDark,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remover da comparação',
                onPressed: onRemove,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _MetaChip(label: evolution.originLabel),
          if (evolution.hasLinkedConsultation) ...[
            const SizedBox(height: 8),
            const _MetaChip(label: 'Consulta vinculada', highlighted: true),
          ],
          const SizedBox(height: 14),
          SelectableText(
            evolution.content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: primaryBrownDark,
              height: 1.55,
            ),
          ),
        ],
      ),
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

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted ? successSurface : nudeAccentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: highlighted ? successBorder : nudeAccent),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: primaryBrownDark,
          fontWeight: FontWeight.w700,
        ),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: nudeAccentSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
          ),
        ],
      ),
    );
  }
}

class _InlineErrorState extends StatelessWidget {
  const _InlineErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: errorText),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onRetry,
          child: const Text('Tentar novamente'),
        ),
      ],
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final now = value ?? DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: now,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (date == null || !context.mounted) {
          return;
        }
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(now),
        );
        if (time == null) {
          return;
        }
        onChanged(
          DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value == null ? 'Selecionar data e hora' : _formatDateTime(value!),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: value == null ? nudeTextMuted : primaryBrownDark,
          ),
        ),
      ),
    );
  }
}

String _excerpt(String value) {
  final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized.length <= 140) {
    return normalized;
  }
  return '${normalized.substring(0, 140)}...';
}

String _formatDateTime(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$day/$month/${value.year} às $hour:$minute';
}
