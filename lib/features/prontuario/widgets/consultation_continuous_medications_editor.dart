import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../controllers/consultation_medications_draft_controller.dart';
import '../models/continuous_medication.dart';

class ConsultationContinuousMedicationsEditor extends StatelessWidget {
  const ConsultationContinuousMedicationsEditor({
    super.key,
    required this.controller,
    required this.readOnly,
    required this.isLoading,
  });

  final ConsultationMedicationsDraftController controller;
  final bool readOnly;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final drafts = controller.drafts;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Medicações de uso contínuo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!readOnly)
                  OutlinedButton.icon(
                    onPressed: () => _handleAdd(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              )
            else if (drafts.isEmpty)
              Text(
                readOnly
                    ? 'Nenhuma medicação vinculada a esta consulta.'
                    : 'Adicione as medicações de uso contínuo desta consulta.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
              )
            else
              Column(
                children: [
                  for (var index = 0; index < drafts.length; index++) ...[
                    _MedicationDraftSummaryCard(
                      item: drafts[index],
                      readOnly: readOnly,
                      onEdit: () => _handleEdit(context, index, drafts[index]),
                      onRemove: () => controller.removeDraft(index),
                    ),
                    if (index < drafts.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }

  Future<void> _handleAdd(BuildContext context) async {
    final draft = await showDialog<ContinuousMedicationDraft>(
      context: context,
      builder: (context) => const _MedicationDraftDialog(),
    );
    if (draft == null) {
      return;
    }
    controller.addDraftWithValues(
      id: draft.id,
      name: draft.name,
      dosage: draft.dosage,
      notes: draft.notes,
      active: draft.active,
    );
  }

  Future<void> _handleEdit(
    BuildContext context,
    int index,
    ContinuousMedicationDraft item,
  ) async {
    final draft = await showDialog<ContinuousMedicationDraft>(
      context: context,
      builder: (context) => _MedicationDraftDialog(initialDraft: item),
    );
    if (draft == null) {
      return;
    }
    controller.replaceDraft(
      index,
      draft.copyWith(draftKey: item.draftKey, id: item.id),
    );
  }
}

class _MedicationDraftSummaryCard extends StatelessWidget {
  const _MedicationDraftSummaryCard({
    required this.item,
    required this.readOnly,
    required this.onEdit,
    required this.onRemove,
  });

  final ContinuousMedicationDraft item;
  final bool readOnly;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final title = item.name.trim().isEmpty
        ? 'Nova medicação'
        : item.name.trim();
    final dosage = (item.dosage ?? '').trim();
    final notes = (item.notes ?? '').trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: nudeAccent),
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _MedicationStatusBadge(active: item.active),
              if (!readOnly) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
                IconButton(
                  tooltip: 'Remover',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ],
          ),
          if (dosage.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              dosage,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: primaryBrownDark),
            ),
          ],
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              notes,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
            ),
          ],
          if (dosage.isEmpty && notes.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Sem dose ou observações.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _MedicationStatusBadge extends StatelessWidget {
  const _MedicationStatusBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE8F4EA) : const Color(0xFFF5E9E3),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        active ? 'Ativa' : 'Inativa',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: active ? const Color(0xFF2B6A3E) : primaryBrownDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MedicationDraftDialog extends StatefulWidget {
  const _MedicationDraftDialog({this.initialDraft});

  final ContinuousMedicationDraft? initialDraft;

  @override
  State<_MedicationDraftDialog> createState() => _MedicationDraftDialogState();
}

class _MedicationDraftDialogState extends State<_MedicationDraftDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _notesController;
  late bool _active;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialDraft?.name ?? '',
    );
    _dosageController = TextEditingController(
      text: widget.initialDraft?.dosage ?? '',
    );
    _notesController = TextEditingController(
      text: widget.initialDraft?.notes ?? '',
    );
    _active = widget.initialDraft?.active ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initialDraft == null
            ? 'Adicionar medicação'
            : 'Editar medicação',
      ),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (value) {
                  final normalized = value?.trim() ?? '';
                  if (normalized.isEmpty) {
                    return 'Informe o nome da medicação.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dose / posologia',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Observação',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                onChanged: (value) => setState(() => _active = value),
                title: const Text('Medicação ativa'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _handleSave, child: const Text('Salvar')),
      ],
    );
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      ContinuousMedicationDraft(
        draftKey: widget.initialDraft?.draftKey ?? 'dialog-result',
        id: widget.initialDraft?.id,
        name: _nameController.text.trim(),
        dosage: _normalizeNullable(_dosageController.text),
        notes: _normalizeNullable(_notesController.text),
        active: _active,
      ),
    );
  }

  String? _normalizeNullable(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return null;
    }
    return normalized;
  }
}
