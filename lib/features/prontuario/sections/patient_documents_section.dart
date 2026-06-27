import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../controllers/doctor_templates_api.dart';
import '../controllers/doctor_templates_controller.dart';
import '../controllers/text_documents_api.dart';
import '../controllers/text_documents_controller.dart';
import '../models/doctor_template.dart';
import '../models/text_document.dart';

class PatientDocumentsSection extends StatefulWidget {
  const PatientDocumentsSection({
    super.key,
    required this.sessionController,
    required this.patientId,
    required this.consultations,
  });

  final AppSessionController sessionController;
  final String patientId;
  final List<ConsultationResponse> consultations;

  @override
  State<PatientDocumentsSection> createState() => _PatientDocumentsSectionState();
}

class _PatientDocumentsSectionState extends State<PatientDocumentsSection> {
  late final DoctorTemplatesController _templatesController;
  late final TextDocumentsController _documentsController;

  @override
  void initState() {
    super.initState();
    _templatesController = DoctorTemplatesController(
      api: DioDoctorTemplatesApi(sessionController: widget.sessionController),
    );
    _documentsController = TextDocumentsController(
      api: DioTextDocumentsApi(sessionController: widget.sessionController),
    );
    _templatesController.load();
    _documentsController.initialize(widget.patientId);
  }

  @override
  void didUpdateWidget(covariant PatientDocumentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) {
      _documentsController.initialize(widget.patientId);
    }
  }

  @override
  void dispose() {
    _templatesController.dispose();
    _documentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_templatesController, _documentsController]),
      builder: (context, _) {
        final feedback =
            _templatesController.feedbackMessage ?? _documentsController.feedbackMessage;
        if (feedback != null && feedback.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(feedback)));
            _templatesController.clearFeedbackMessage();
            _documentsController.clearFeedbackMessage();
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
                          'Modelos do médico',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: primaryBrownDark,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      DropdownButton<String>(
                        value: _templatesController.activeFilter.isEmpty
                            ? 'all'
                            : _templatesController.activeFilter,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('Todos')),
                          DropdownMenuItem(value: 'conduct', child: Text('Conduta')),
                          DropdownMenuItem(value: 'prescription', child: Text('Receituário')),
                          DropdownMenuItem(value: 'general', child: Text('Geral')),
                        ],
                        onChanged: (value) {
                          _templatesController.load(
                            type: value == null || value == 'all' ? null : value,
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: () => _openTemplateForm(),
                        icon: const Icon(Icons.add),
                        label: const Text('Novo modelo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (_templatesController.errorMessage != null)
                    _DocumentsError(message: _templatesController.errorMessage!)
                  else if (_templatesController.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_templatesController.items.isEmpty)
                    const _DocumentsEmpty(
                      title: 'Nenhum modelo cadastrado',
                      body: 'Crie modelos de conduta, receituário ou uso geral.',
                    )
                  else
                    Column(
                      children: _templatesController.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _TemplateCard(
                            item: item,
                            onEdit: () => _openTemplateForm(item: item),
                            onDelete: () => _deleteTemplate(item),
                            onGenerate: () => _openGenerateDocument(item),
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
                  Text(
                    'Documentos textuais',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_documentsController.errorMessage != null)
                    _DocumentsError(message: _documentsController.errorMessage!)
                  else if (_documentsController.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_documentsController.items.isEmpty)
                    const _DocumentsEmpty(
                      title: 'Nenhum documento gerado',
                      body: 'Use um modelo acima para criar o primeiro documento textual do paciente.',
                    )
                  else
                    Column(
                      children: _documentsController.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _DocumentCard(
                            item: item,
                            consultationLabel: _consultationLabel(item.consultationId),
                            onEdit: () => _openDocumentEditor(item),
                            onDelete: () => _deleteDocument(item),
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

  Future<void> _deleteTemplate(DoctorTemplate item) async {
    final confirmed = await _confirm('Excluir modelo?', 'Remover "${item.title}"?');
    if (confirmed == true) {
      await _templatesController.delete(item.id);
    }
  }

  Future<void> _deleteDocument(TextDocument item) async {
    final confirmed = await _confirm('Excluir documento?', 'Remover "${item.title}"?');
    if (confirmed == true) {
      await _documentsController.delete(item.id);
    }
  }

  Future<bool?> _confirm(String title, String body) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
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
  }

  Future<void> _openTemplateForm({DoctorTemplate? item}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _TemplateFormDialog(
        item: item,
        onSubmit: ({
          required String title,
          required String type,
          required String body,
        }) {
          return _templatesController.save(
            templateId: item?.id,
            title: title,
            type: type,
            body: body,
          );
        },
      ),
    );
  }

  Future<void> _openGenerateDocument(DoctorTemplate template) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _GenerateDocumentDialog(
        template: template,
        consultations: widget.consultations,
        onSubmit: ({String? title, String? body, String? consultationId}) {
          return _documentsController.createFromTemplate(
            templateId: template.id,
            title: title,
            body: body,
            consultationId: consultationId,
          );
        },
      ),
    );
  }

  Future<void> _openDocumentEditor(TextDocument item) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _DocumentEditorDialog(
        item: item,
        consultations: widget.consultations,
        onSubmit: ({required String title, required String body, String? consultationId}) {
          return _documentsController.update(
            documentId: item.id,
            type: item.type,
            title: title,
            body: body,
            consultationId: consultationId,
          );
        },
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onGenerate,
  });

  final DoctorTemplate item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onGenerate;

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
                _TypeTag(label: _templateTypeLabel(item.type)),
                const SizedBox(height: 10),
                Text(
                  item.body,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              IconButton(
                tooltip: 'Gerar documento',
                onPressed: onGenerate,
                icon: const Icon(Icons.note_add_outlined),
              ),
              IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
              IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.consultationLabel,
  });

  final TextDocument item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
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
                    _TypeTag(label: _templateTypeLabel(item.type)),
                    _TypeTag(label: 'v${item.version}'),
                    if (consultationLabel != null) _TypeTag(label: consultationLabel!),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.body,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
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

class _TemplateFormDialog extends StatefulWidget {
  const _TemplateFormDialog({required this.onSubmit, this.item});

  final DoctorTemplate? item;
  final Future<bool> Function({
    required String title,
    required String type,
    required String body,
  })
  onSubmit;

  @override
  State<_TemplateFormDialog> createState() => _TemplateFormDialogState();
}

class _TemplateFormDialogState extends State<_TemplateFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late String _type;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    _bodyController = TextEditingController(text: widget.item?.body ?? '');
    _type = widget.item?.type ?? 'general';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Novo modelo' : 'Editar modelo'),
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
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(value: 'conduct', child: Text('Conduta')),
                DropdownMenuItem(value: 'prescription', child: Text('Receituário')),
                DropdownMenuItem(value: 'general', child: Text('Geral')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _type = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              minLines: 6,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Texto do modelo',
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

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.isEmpty || body.isEmpty) {
      setState(() {
        _errorMessage = 'Preencha título e conteúdo do modelo.';
      });
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSubmit(title: title, type: _type, body: body);
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = saved ? null : 'Não foi possível salvar o modelo.';
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }
}

class _GenerateDocumentDialog extends StatefulWidget {
  const _GenerateDocumentDialog({
    required this.template,
    required this.consultations,
    required this.onSubmit,
  });

  final DoctorTemplate template;
  final List<ConsultationResponse> consultations;
  final Future<bool> Function({
    String? title,
    String? body,
    String? consultationId,
  })
  onSubmit;

  @override
  State<_GenerateDocumentDialog> createState() => _GenerateDocumentDialogState();
}

class _GenerateDocumentDialogState extends State<_GenerateDocumentDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  String? _consultationId;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.template.title);
    _bodyController = TextEditingController(text: widget.template.body);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gerar documento'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título do documento'),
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
              controller: _bodyController,
              minLines: 8,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Conteúdo inicial',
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
          child: Text(_isSaving ? 'Gerando...' : 'Gerar'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSubmit(
      title: _titleController.text,
      body: _bodyController.text,
      consultationId: _consultationId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = saved ? null : 'Não foi possível gerar o documento.';
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }
}

class _DocumentEditorDialog extends StatefulWidget {
  const _DocumentEditorDialog({
    required this.item,
    required this.consultations,
    required this.onSubmit,
  });

  final TextDocument item;
  final List<ConsultationResponse> consultations;
  final Future<bool> Function({
    required String title,
    required String body,
    String? consultationId,
  })
  onSubmit;

  @override
  State<_DocumentEditorDialog> createState() => _DocumentEditorDialogState();
}

class _DocumentEditorDialogState extends State<_DocumentEditorDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late String? _consultationId;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title);
    _bodyController = TextEditingController(text: widget.item.body);
    _consultationId = widget.item.consultationId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar documento'),
      content: SizedBox(
        width: 620,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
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
              controller: _bodyController,
              minLines: 10,
              maxLines: 16,
              decoration: const InputDecoration(
                labelText: 'Conteúdo',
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

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.isEmpty || body.isEmpty) {
      setState(() {
        _errorMessage = 'Preencha título e conteúdo do documento.';
      });
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSubmit(
      title: title,
      body: body,
      consultationId: _consultationId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = saved ? null : 'Não foi possível salvar o documento.';
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }
}

class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.label});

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

class _DocumentsError extends StatelessWidget {
  const _DocumentsError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: errorText),
    );
  }
}

class _DocumentsEmpty extends StatelessWidget {
  const _DocumentsEmpty({required this.title, required this.body});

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

String _templateTypeLabel(String type) {
  return switch (type) {
    'conduct' => 'Conduta',
    'prescription' => 'Receituário',
    _ => 'Geral',
  };
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
