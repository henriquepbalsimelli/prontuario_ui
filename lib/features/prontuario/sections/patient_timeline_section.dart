import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../controllers/patient_procedures_api.dart';
import '../controllers/patient_procedures_controller.dart';
import '../controllers/patient_timeline_api.dart';
import '../controllers/patient_timeline_controller.dart';
import '../models/patient_procedure.dart';
import '../models/timeline_event.dart';

class PatientTimelineSection extends StatefulWidget {
  const PatientTimelineSection({
    super.key,
    required this.sessionController,
    required this.patientId,
    required this.consultations,
  });

  final AppSessionController sessionController;
  final String patientId;
  final List<ConsultationResponse> consultations;

  @override
  State<PatientTimelineSection> createState() => _PatientTimelineSectionState();
}

class _PatientTimelineSectionState extends State<PatientTimelineSection> {
  late final PatientTimelineController _timelineController;
  late final PatientProceduresController _proceduresController;

  @override
  void initState() {
    super.initState();
    _timelineController = PatientTimelineController(
      api: DioPatientTimelineApi(sessionController: widget.sessionController),
    );
    _proceduresController = PatientProceduresController(
      api: DioPatientProceduresApi(sessionController: widget.sessionController),
    );
    _initializeControllers();
  }

  @override
  void didUpdateWidget(covariant PatientTimelineSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) {
      _initializeControllers();
    }
  }

  @override
  void dispose() {
    _timelineController.dispose();
    _proceduresController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    _timelineController.initialize(widget.patientId);
    _proceduresController.initialize(widget.patientId);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_timelineController, _proceduresController]),
      builder: (context, _) {
        final feedback = _proceduresController.feedbackMessage;
        if (feedback != null && feedback.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(feedback)));
            _proceduresController.clearFeedbackMessage();
            _timelineController.load();
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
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
                          'Linha do tempo',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: primaryBrownDark,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FilterChip(
                        selected: _timelineController.showConsultations,
                        label: const Text('Consultas'),
                        onSelected: _timelineController.setShowConsultations,
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        selected: _timelineController.showProcedures,
                        label: const Text('Procedimentos'),
                        onSelected: _timelineController.setShowProcedures,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (_timelineController.errorMessage != null)
                    _StatusText(message: _timelineController.errorMessage!, error: true)
                  else if (_timelineController.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_timelineController.visibleItems.isEmpty)
                    const _EmptyPanel(
                      title: 'Nenhum evento encontrado',
                      body: 'Ajuste os filtros ou cadastre procedimentos para montar a timeline.',
                    )
                  else
                    Column(
                      children: _timelineController.visibleItems.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _TimelineCard(
                            event: item,
                            consultationLabel: _consultationLabel(item.consultationId),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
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
                          'Procedimentos',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: primaryBrownDark,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _openProcedureForm(),
                        icon: const Icon(Icons.add),
                        label: const Text('Novo procedimento'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (_proceduresController.errorMessage != null)
                    _StatusText(message: _proceduresController.errorMessage!, error: true)
                  else if (_proceduresController.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_proceduresController.items.isEmpty)
                    const _EmptyPanel(
                      title: 'Nenhum procedimento cadastrado',
                      body: 'Adicione intervenções relevantes para aparecerem também na timeline.',
                    )
                  else
                    Column(
                      children: _proceduresController.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ProcedureCard(
                            item: item,
                            consultationLabel: _consultationLabel(item.consultationId),
                            onEdit: () => _openProcedureForm(item: item),
                            onDelete: () => _delete(item),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String? _consultationLabel(String? consultationId) {
    if (consultationId == null) {
      return null;
    }
    ConsultationResponse? consultation;
    for (final item in widget.consultations) {
      if (item.id == consultationId) {
        consultation = item;
        break;
      }
    }
    final date = consultation?.consultationDate?.toDateTime();
    return date == null ? 'Consulta vinculada' : 'Consulta de ${_formatDate(date)}';
  }

  Future<void> _delete(PatientProcedure item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir procedimento?'),
        content: Text('Remover "${item.title}"?'),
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
    if (confirmed == true && await _proceduresController.delete(item.id)) {
      await _timelineController.load();
    }
  }

  Future<void> _openProcedureForm({PatientProcedure? item}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _ProcedureFormDialog(
        item: item,
        consultations: widget.consultations,
        onSubmit: ({
          required String title,
          DateTime? procedureDate,
          String? description,
          String? notes,
          String? consultationId,
        }) async {
          final saved = await _proceduresController.save(
            procedureId: item?.id,
            title: title,
            procedureDate: procedureDate,
            description: description,
            notes: notes,
            consultationId: consultationId,
          );
          if (saved) {
            await _timelineController.load();
          }
          return saved;
        },
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.event, this.consultationLabel});

  final TimelineEvent event;
  final String? consultationLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF8F2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: nudeAccent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: nudeAccentSoft,
            child: Icon(
              event.isConsultation ? Icons.description_outlined : Icons.medical_services_outlined,
              color: primaryBrown,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _TimelineTag(label: event.isConsultation ? 'Consulta' : 'Procedimento'),
                    if (event.occurredAt != null) _TimelineTag(label: _formatDate(event.occurredAt!)),
                  ],
                ),
                if ((event.summary ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(event.summary!.trim()),
                ],
                if (consultationLabel != null && event.isProcedure) ...[
                  const SizedBox(height: 10),
                  Text(consultationLabel!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcedureCard extends StatelessWidget {
  const _ProcedureCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.consultationLabel,
  });

  final PatientProcedure item;
  final String? consultationLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF8F2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: nudeAccent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (item.procedureDate != null) _TimelineTag(label: _formatDate(item.procedureDate!)),
                    if (consultationLabel != null) _TimelineTag(label: consultationLabel!),
                  ],
                ),
                if ((item.description ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(item.description!.trim()),
                ],
                if ((item.notes ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    item.notes!.trim(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: nudeTextMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
              IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProcedureFormDialog extends StatefulWidget {
  const _ProcedureFormDialog({
    required this.consultations,
    required this.onSubmit,
    this.item,
  });

  final PatientProcedure? item;
  final List<ConsultationResponse> consultations;
  final Future<bool> Function({
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  })
  onSubmit;

  @override
  State<_ProcedureFormDialog> createState() => _ProcedureFormDialogState();
}

class _ProcedureFormDialogState extends State<_ProcedureFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _notesController;
  late final TextEditingController _dateController;
  DateTime? _date;
  String? _consultationId;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    _descriptionController = TextEditingController(text: widget.item?.description ?? '');
    _notesController = TextEditingController(text: widget.item?.notes ?? '');
    _date = widget.item?.procedureDate;
    _dateController = TextEditingController(text: _date == null ? '' : _formatDate(_date!));
    _consultationId = widget.item?.consultationId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Novo procedimento' : 'Editar procedimento'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Data',
                suffixIcon: IconButton(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _consultationId,
              decoration: const InputDecoration(labelText: 'Consulta vinculada'),
              items: [
                const DropdownMenuItem<String>(value: null, child: Text('Sem vínculo')),
                ...widget.consultations.map((item) {
                  final date = item.consultationDate?.toDateTime();
                  final label = date == null ? item.id : _formatDate(date);
                  return DropdownMenuItem<String>(value: item.id, child: Text(label));
                }),
              ],
              onChanged: (value) => setState(() => _consultationId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Observação',
                alignLabelWithHint: true,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: errorText),
                ),
              ),
            ],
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _date ?? DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _date = picked;
      _dateController.text = _formatDate(picked);
    });
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _errorMessage = 'Informe o título do procedimento.';
      });
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSubmit(
      title: title,
      procedureDate: _date,
      description: _descriptionController.text,
      notes: _notesController.text,
      consultationId: _consultationId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = saved ? null : 'Não foi possível salvar o procedimento.';
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }
}

class _TimelineTag extends StatelessWidget {
  const _TimelineTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: nudeAccentSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText({required this.message, this.error = false});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: error ? errorText : nudeTextMuted,
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
