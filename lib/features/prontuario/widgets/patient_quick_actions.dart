import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../../../app/session/patient_context.dart';
import '../controllers/continuous_medications_api.dart';
import '../controllers/continuous_medications_controller.dart';
import '../models/continuous_medication.dart';

class PatientQuickActionsRow extends StatelessWidget {
  const PatientQuickActionsRow({
    super.key,
    required this.sessionController,
    required this.patient,
    this.compact = false,
    this.iconOnly = false,
  });

  final AppSessionController sessionController;
  final PatientContext patient;
  final bool compact;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final children = [
      if (iconOnly)
        Tooltip(
          message: 'Antecedentes',
          child: OutlinedButton(
            onPressed: () => openAntecedentsDialog(
              context: context,
              sessionController: sessionController,
              patient: patient,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(12),
              minimumSize: const Size(44, 44),
            ),
            child: const Icon(Icons.history_edu_outlined),
          ),
        )
      else
        OutlinedButton.icon(
          onPressed: () => openAntecedentsDialog(
            context: context,
            sessionController: sessionController,
            patient: patient,
          ),
          icon: const Icon(Icons.history_edu_outlined),
          label: const Text('Antecedentes'),
        ),
      if (iconOnly)
        Tooltip(
          message: 'Uso contínuo',
          child: OutlinedButton(
            onPressed: () => openContinuousMedicationsDialog(
              context: context,
              sessionController: sessionController,
              patient: patient,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(12),
              minimumSize: const Size(44, 44),
            ),
            child: const Icon(Icons.medication_outlined),
          ),
        )
      else
        OutlinedButton.icon(
          onPressed: () => openContinuousMedicationsDialog(
            context: context,
            sessionController: sessionController,
            patient: patient,
          ),
          icon: const Icon(Icons.medication_outlined),
          label: const Text('Uso contínuo'),
        ),
    ];
    if (compact) {
      return Wrap(spacing: 10, runSpacing: 10, children: children);
    }
    return Row(children: [for (final child in children) ...[child, const SizedBox(width: 10)]]);
  }
}

Future<void> openAntecedentsDialog({
  required BuildContext context,
  required AppSessionController sessionController,
  required PatientContext patient,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => _AntecedentsDialog(
      sessionController: sessionController,
      patient: patient,
    ),
  );
}

Future<void> openContinuousMedicationsDialog({
  required BuildContext context,
  required AppSessionController sessionController,
  required PatientContext patient,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => _ContinuousMedicationsDialog(
      sessionController: sessionController,
      patient: patient,
    ),
  );
}

class _AntecedentsDialog extends StatefulWidget {
  const _AntecedentsDialog({
    required this.sessionController,
    required this.patient,
  });

  final AppSessionController sessionController;
  final PatientContext patient;

  @override
  State<_AntecedentsDialog> createState() => _AntecedentsDialogState();
}

class _AntecedentsDialogState extends State<_AntecedentsDialog> {
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.patient.medicalHistory ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Antecedentes do paciente'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.patient.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              minLines: 8,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Antecedentes / histórico médico',
                alignLabelWithHint: true,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: errorText),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? 'Salvando...' : 'Salvar'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.sessionController.updatePatient(
        patientId: widget.patient.id,
        name: widget.patient.name,
        birthDate: widget.patient.birthDate,
        gender: widget.patient.gender,
        phone: widget.patient.phone,
        medicalHistory: _controller.text,
        notes: widget.patient.notes,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Antecedentes atualizados.')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

class _ContinuousMedicationsDialog extends StatefulWidget {
  const _ContinuousMedicationsDialog({
    required this.sessionController,
    required this.patient,
  });

  final AppSessionController sessionController;
  final PatientContext patient;

  @override
  State<_ContinuousMedicationsDialog> createState() =>
      _ContinuousMedicationsDialogState();
}

class _ContinuousMedicationsDialogState extends State<_ContinuousMedicationsDialog> {
  late final ContinuousMedicationsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ContinuousMedicationsController(
      api: DioContinuousMedicationsApi(sessionController: widget.sessionController),
    );
    _controller.initialize(widget.patient.id);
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

        return AlertDialog(
          title: const Text('Medicações de uso contínuo'),
          content: SizedBox(
            width: 720,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.patient.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: primaryBrownDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openMedicationForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_controller.errorMessage != null)
                  Text(
                    _controller.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: errorText),
                  )
                else if (_controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_controller.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Nenhuma medicação contínua cadastrada.'),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _controller.items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _controller.items[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.name),
                          subtitle: Text(
                            [
                              if ((item.dosage ?? '').trim().isNotEmpty) item.dosage!.trim(),
                              item.isActive ? 'Ativo' : 'Inativo',
                            ].join(' • '),
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                tooltip: item.isActive ? 'Inativar' : 'Ativar',
                                onPressed: () => _controller.toggleStatus(item),
                                icon: Icon(
                                  item.isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Editar',
                                onPressed: () => _openMedicationForm(item: item),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Excluir',
                                onPressed: () => _delete(item),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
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

  Future<void> _delete(ContinuousMedication item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir medicação?'),
        content: Text('Remover "${item.name}" da lista de uso contínuo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _controller.delete(item.id);
    }
  }

  Future<void> _openMedicationForm({ContinuousMedication? item}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _MedicationFormDialog(
        initialItem: item,
        onSubmit: (name, dosage, notes, active) {
          return _controller.save(
            medicationId: item?.id,
            name: name,
            dosage: dosage,
            notes: notes,
            active: active,
          );
        },
      ),
    );
  }
}

class _MedicationFormDialog extends StatefulWidget {
  const _MedicationFormDialog({
    required this.onSubmit,
    this.initialItem,
  });

  final ContinuousMedication? initialItem;
  final Future<bool> Function(
    String name,
    String? dosage,
    String? notes,
    bool active,
  )
  onSubmit;

  @override
  State<_MedicationFormDialog> createState() => _MedicationFormDialogState();
}

class _MedicationFormDialogState extends State<_MedicationFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _notesController;
  late bool _active;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialItem?.name ?? '');
    _dosageController = TextEditingController(text: widget.initialItem?.dosage ?? '');
    _notesController = TextEditingController(text: widget.initialItem?.notes ?? '');
    _active = widget.initialItem?.isActive ?? true;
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
      title: Text(widget.initialItem == null ? 'Nova medicação' : 'Editar medicação'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dosageController,
              decoration: const InputDecoration(labelText: 'Dose / posologia'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Observação',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: const Text('Medicação ativa'),
            ),
            if (_errorMessage != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: errorText),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: Text(_isSaving ? 'Salvando...' : 'Salvar'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorMessage = 'Informe o nome da medicação.';
      });
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSubmit(
      name,
      _dosageController.text,
      _notesController.text,
      _active,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = saved ? null : 'Não foi possível salvar a medicação.';
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }
}
