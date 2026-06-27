import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../controllers/patient_exams_api.dart';
import '../controllers/patient_exams_controller.dart';
import '../models/patient_exam.dart';

class PatientExamsSection extends StatefulWidget {
  const PatientExamsSection({
    super.key,
    required this.sessionController,
    required this.patientId,
    required this.consultations,
  });

  final AppSessionController sessionController;
  final String patientId;
  final List<ConsultationResponse> consultations;

  @override
  State<PatientExamsSection> createState() => _PatientExamsSectionState();
}

class _PatientExamsSectionState extends State<PatientExamsSection> {
  late final PatientExamsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PatientExamsController(
      api: DioPatientExamsApi(sessionController: widget.sessionController),
    );
    _controller.initialize(widget.patientId);
  }

  @override
  void didUpdateWidget(covariant PatientExamsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) {
      _controller.initialize(widget.patientId);
    }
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
                      'Exames',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Novo exame'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_controller.errorMessage != null)
                _ErrorText(message: _controller.errorMessage!)
              else if (_controller.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_controller.items.isEmpty)
                const _EmptyState(
                  title: 'Nenhum exame cadastrado',
                  body: 'Cadastre solicitações e resultados vinculados a este paciente.',
                )
              else
                Column(
                  children: _controller.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ExamCard(
                        item: item,
                        consultationLabel: _consultationLabel(item.consultationId),
                        onEdit: () => _openForm(item: item),
                        onDelete: () => _delete(item),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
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
    if (date == null) {
      return 'Consulta vinculada';
    }
    return 'Consulta de ${_formatDate(date)}';
  }

  Future<void> _delete(PatientExam item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir exame?'),
        content: Text('Remover "${item.name}"?'),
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

  Future<void> _openForm({PatientExam? item}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _ExamFormDialog(
        item: item,
        consultations: widget.consultations,
        onSubmit: ({
          required String name,
          required String status,
          String? type,
          DateTime? examDate,
          String? resultNotes,
          String? consultationId,
        }) {
          return _controller.save(
            examId: item?.id,
            name: name,
            type: type,
            examDate: examDate,
            status: status,
            resultNotes: resultNotes,
            consultationId: consultationId,
          );
        },
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.consultationLabel,
  });

  final PatientExam item;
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
                  item.name,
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
                    _Tag(label: _examStatusLabel(item.status)),
                    if ((item.type ?? '').trim().isNotEmpty) _Tag(label: item.type!.trim()),
                    if (item.examDate != null) _Tag(label: _formatDate(item.examDate!)),
                  ],
                ),
                if (consultationLabel != null) ...[
                  const SizedBox(height: 10),
                  Text(consultationLabel!, style: Theme.of(context).textTheme.bodySmall),
                ],
                if ((item.resultNotes ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(item.resultNotes!.trim()),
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

class _ExamFormDialog extends StatefulWidget {
  const _ExamFormDialog({
    required this.consultations,
    required this.onSubmit,
    this.item,
  });

  final PatientExam? item;
  final List<ConsultationResponse> consultations;
  final Future<bool> Function({
    required String name,
    required String status,
    String? type,
    DateTime? examDate,
    String? resultNotes,
    String? consultationId,
  })
  onSubmit;

  @override
  State<_ExamFormDialog> createState() => _ExamFormDialogState();
}

class _ExamFormDialogState extends State<_ExamFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _resultController;
  late final TextEditingController _dateController;
  late String _status;
  String? _consultationId;
  DateTime? _examDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _typeController = TextEditingController(text: widget.item?.type ?? '');
    _resultController = TextEditingController(text: widget.item?.resultNotes ?? '');
    _examDate = widget.item?.examDate;
    _dateController = TextEditingController(
      text: _examDate == null ? '' : _formatDate(_examDate!),
    );
    _status = widget.item?.status ?? 'requested';
    _consultationId = widget.item?.consultationId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _resultController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Novo exame' : 'Editar exame'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome do exame'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _typeController,
              decoration: const InputDecoration(labelText: 'Tipo'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(value: 'requested', child: Text('Solicitado')),
                DropdownMenuItem(value: 'performed', child: Text('Realizado')),
                DropdownMenuItem(value: 'reviewed', child: Text('Revisado')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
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
                  return DropdownMenuItem<String>(
                    value: item.id,
                    child: Text(label),
                  );
                }),
              ],
              onChanged: (value) => setState(() => _consultationId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _resultController,
              minLines: 4,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Resultado / observação',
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
      initialDate: _examDate ?? DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _examDate = picked;
      _dateController.text = _formatDate(picked);
    });
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorMessage = 'Informe o nome do exame.';
      });
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSubmit(
      name: name,
      status: _status,
      type: _typeController.text,
      examDate: _examDate,
      resultNotes: _resultController.text,
      consultationId: _consultationId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = saved ? null : 'Não foi possível salvar o exame.';
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }
}

String _examStatusLabel(String status) {
  return switch (status) {
    'performed' => 'Realizado',
    'reviewed' => 'Revisado',
    _ => 'Solicitado',
  };
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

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

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: errorText),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});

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
