import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../../../app/session/patient_context.dart';
import '../controllers/continuous_medications_api.dart';
import '../controllers/continuous_medications_controller.dart';
import '../controllers/medical_histories_api.dart';
import '../controllers/medical_histories_controller.dart';
import '../controllers/patient_consultations_api.dart';
import '../models/continuous_medication.dart';
import '../models/medical_history.dart';

class PatientQuickActionsRow extends StatelessWidget {
  const PatientQuickActionsRow({
    super.key,
    required this.sessionController,
    required this.patient,
    this.compact = false,
    this.iconOnly = false,
    this.medicalHistoriesApi,
    this.continuousMedicationsApi,
    this.consultationsApi,
  });

  final AppSessionController sessionController;
  final PatientContext patient;
  final bool compact;
  final bool iconOnly;
  final MedicalHistoriesApi? medicalHistoriesApi;
  final ContinuousMedicationsApi? continuousMedicationsApi;
  final PatientConsultationsApi? consultationsApi;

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
              medicalHistoriesApi: medicalHistoriesApi,
              consultationsApi: consultationsApi,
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
            medicalHistoriesApi: medicalHistoriesApi,
            consultationsApi: consultationsApi,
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
              continuousMedicationsApi: continuousMedicationsApi,
              consultationsApi: consultationsApi,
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
            continuousMedicationsApi: continuousMedicationsApi,
            consultationsApi: consultationsApi,
          ),
          icon: const Icon(Icons.medication_outlined),
          label: const Text('Uso contínuo'),
        ),
    ];
    if (compact) {
      return Wrap(spacing: 10, runSpacing: 10, children: children);
    }
    return Row(
      children: [
        for (final child in children) ...[child, const SizedBox(width: 10)],
      ],
    );
  }
}

Future<void> openAntecedentsDialog({
  required BuildContext context,
  required AppSessionController sessionController,
  required PatientContext patient,
  MedicalHistoriesApi? medicalHistoriesApi,
  PatientConsultationsApi? consultationsApi,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => _AntecedentsDialog(
      sessionController: sessionController,
      patient: patient,
      medicalHistoriesApi: medicalHistoriesApi,
      consultationsApi: consultationsApi,
    ),
  );
}

Future<void> openContinuousMedicationsDialog({
  required BuildContext context,
  required AppSessionController sessionController,
  required PatientContext patient,
  ContinuousMedicationsApi? continuousMedicationsApi,
  PatientConsultationsApi? consultationsApi,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => _ContinuousMedicationsDialog(
      sessionController: sessionController,
      patient: patient,
      continuousMedicationsApi: continuousMedicationsApi,
      consultationsApi: consultationsApi,
    ),
  );
}

class _AntecedentsDialog extends StatefulWidget {
  const _AntecedentsDialog({
    required this.sessionController,
    required this.patient,
    this.medicalHistoriesApi,
    this.consultationsApi,
  });

  final AppSessionController sessionController;
  final PatientContext patient;
  final MedicalHistoriesApi? medicalHistoriesApi;
  final PatientConsultationsApi? consultationsApi;

  @override
  State<_AntecedentsDialog> createState() => _AntecedentsDialogState();
}

class _AntecedentsDialogState extends State<_AntecedentsDialog> {
  late final MedicalHistoriesController _controller;
  late final PatientConsultationsApi _consultationsApi;
  Map<String, String> _consultationLabels = const <String, String>{};
  String? _selectedHistoryId;

  @override
  void initState() {
    super.initState();
    _controller = MedicalHistoriesController(
      api:
          widget.medicalHistoriesApi ??
          DioMedicalHistoriesApi(sessionController: widget.sessionController),
    );
    _consultationsApi =
        widget.consultationsApi ??
        DioPatientConsultationsApi(sessionController: widget.sessionController);
    _initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _controller.initialize(widget.patient.id);
    final items = _sortedHistories(_controller.items);
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedHistoryId = items.isEmpty ? null : items.first.id;
    });
    await _loadConsultationLabels(
      items
          .map((item) => item.consultationId)
          .whereType<String>()
          .toSet()
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final items = _sortedHistories(_controller.items);
        final latest = items.isEmpty ? null : items.first;
        final selected = items.firstWhere(
          (item) => item.id == _selectedHistoryId,
          orElse: () =>
              latest ??
              const MedicalHistory(
                id: '',
                doctorId: '',
                patientId: '',
                body: '',
              ),
        );
        return AlertDialog(
          title: const Text('Antecedentes por consulta'),
          content: SizedBox(
            width: 760,
            child: SingleChildScrollView(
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
                  const SizedBox(height: 16),
                  if (_controller.errorMessage != null)
                    Text(
                      _controller.errorMessage!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: errorText),
                    )
                  else if (_controller.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Nenhum antecedente em snapshot foi encontrado.',
                      ),
                    )
                  else ...[
                    _SnapshotSummaryCard(
                      title: 'Último snapshot disponível',
                      label: _consultationLabel(items.first.consultationId),
                      body: items.first.body,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Histórico por consulta',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final isSelected = item.id == selected.id;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            selected: isSelected,
                            title: Text(
                              _consultationLabel(item.consultationId),
                            ),
                            subtitle: Text(
                              _preview(item.body),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              setState(() {
                                _selectedHistoryId = item.id;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SnapshotSummaryCard(
                      title: 'Snapshot selecionado',
                      label: _consultationLabel(selected.consultationId),
                      body: selected.body,
                    ),
                  ],
                ],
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

  Future<void> _loadConsultationLabels(List<String> consultationIds) async {
    final labels = <String, String>{};
    for (final consultationId in consultationIds) {
      try {
        final detail = await _consultationsApi.getConsultation(consultationId);
        final date = detail.consultationDate?.toDateTime();
        final complaint = (detail.chiefComplaint ?? '').trim();
        labels[consultationId] = [
          if (date != null) _formatDate(date),
          if (complaint.isNotEmpty) complaint,
        ].join(' • ');
      } catch (_) {}
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _consultationLabels = labels;
    });
  }

  List<MedicalHistory> _sortedHistories(List<MedicalHistory> items) {
    final sorted = [...items];
    sorted.sort((a, b) {
      return (b.updatedAt ??
              b.createdAt ??
              DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(
            a.updatedAt ??
                a.createdAt ??
                DateTime.fromMillisecondsSinceEpoch(0),
          );
    });
    return sorted;
  }

  String _consultationLabel(String? consultationId) {
    if (consultationId == null || consultationId.isEmpty) {
      return 'Sem consulta vinculada';
    }
    return _consultationLabels[consultationId] ?? 'Consulta $consultationId';
  }
}

class _ContinuousMedicationsDialog extends StatefulWidget {
  const _ContinuousMedicationsDialog({
    required this.sessionController,
    required this.patient,
    this.continuousMedicationsApi,
    this.consultationsApi,
  });

  final AppSessionController sessionController;
  final PatientContext patient;
  final ContinuousMedicationsApi? continuousMedicationsApi;
  final PatientConsultationsApi? consultationsApi;

  @override
  State<_ContinuousMedicationsDialog> createState() =>
      _ContinuousMedicationsDialogState();
}

class _ContinuousMedicationsDialogState
    extends State<_ContinuousMedicationsDialog> {
  late final ContinuousMedicationsController _controller;
  late final PatientConsultationsApi _consultationsApi;
  Map<String, String> _consultationLabels = const <String, String>{};
  String? _selectedGroupKey;

  @override
  void initState() {
    super.initState();
    _controller = ContinuousMedicationsController(
      api:
          widget.continuousMedicationsApi ??
          DioContinuousMedicationsApi(
            sessionController: widget.sessionController,
          ),
    );
    _consultationsApi =
        widget.consultationsApi ??
        DioPatientConsultationsApi(sessionController: widget.sessionController);
    _initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _controller.initialize(widget.patient.id);
    final groups = _buildGroups(_controller.items);
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedGroupKey = groups.isEmpty ? null : groups.first.key;
    });
    await _loadConsultationLabels(
      groups
          .map((group) => group.consultationId)
          .whereType<String>()
          .toSet()
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final groups = _buildGroups(_controller.items);
        final selected = groups.firstWhere(
          (group) => group.key == _selectedGroupKey,
          orElse: () => groups.isEmpty
              ? const _MedicationSnapshotGroup(
                  key: '',
                  items: <ContinuousMedication>[],
                )
              : groups.first,
        );
        return AlertDialog(
          title: const Text('Uso contínuo por consulta'),
          content: SizedBox(
            width: 820,
            child: SingleChildScrollView(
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
                  const SizedBox(height: 16),
                  if (_controller.errorMessage != null)
                    Text(
                      _controller.errorMessage!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: errorText),
                    )
                  else if (_controller.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (groups.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Nenhuma medicação em snapshot foi encontrada.',
                      ),
                    )
                  else ...[
                    _SnapshotSummaryCard(
                      title: 'Último snapshot disponível',
                      label: _consultationLabel(groups.first.consultationId),
                      body: _medicationsSummary(groups.first.items),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Histórico por consulta',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: groups.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final group = groups[index];
                          final isSelected = group.key == selected.key;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            selected: isSelected,
                            title: Text(
                              _consultationLabel(group.consultationId),
                            ),
                            subtitle: Text(_medicationsSummary(group.items)),
                            trailing: Text('${group.items.length} item(ns)'),
                            onTap: () {
                              setState(() {
                                _selectedGroupKey = group.key;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Snapshot selecionado',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (selected.items.isEmpty)
                      const Text('Nenhuma medicação neste snapshot.')
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: selected.items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = selected.items[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.name),
                              subtitle: Text(
                                [
                                  if ((item.dosage ?? '').trim().isNotEmpty)
                                    item.dosage!.trim(),
                                  if ((item.notes ?? '').trim().isNotEmpty)
                                    item.notes!.trim(),
                                  item.isActive ? 'Ativo' : 'Inativo',
                                ].join(' • '),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ],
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

  Future<void> _loadConsultationLabels(List<String> consultationIds) async {
    final labels = <String, String>{};
    for (final consultationId in consultationIds) {
      try {
        final detail = await _consultationsApi.getConsultation(consultationId);
        final date = detail.consultationDate?.toDateTime();
        final complaint = (detail.chiefComplaint ?? '').trim();
        labels[consultationId] = [
          if (date != null) _formatDate(date),
          if (complaint.isNotEmpty) complaint,
        ].join(' • ');
      } catch (_) {}
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _consultationLabels = labels;
    });
  }

  List<_MedicationSnapshotGroup> _buildGroups(
    List<ContinuousMedication> items,
  ) {
    final grouped = <String, List<ContinuousMedication>>{};
    for (final item in items) {
      final key = item.consultationId == null
          ? 'legacy:${item.id}'
          : 'consultation:${item.consultationId}';
      grouped.putIfAbsent(key, () => <ContinuousMedication>[]).add(item);
    }
    final groups = grouped.entries.map((entry) {
      final medications = [...entry.value];
      medications.sort((a, b) {
        if (a.isActive != b.isActive) {
          return a.isActive ? -1 : 1;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      final first = medications.first;
      final sortDate = medications
          .map((item) => item.updatedAt ?? item.createdAt)
          .whereType<DateTime>()
          .fold<DateTime?>(
            null,
            (current, value) =>
                current == null || value.isAfter(current) ? value : current,
          );
      return _MedicationSnapshotGroup(
        key: entry.key,
        consultationId: first.consultationId,
        items: medications,
        sortDate: sortDate,
      );
    }).toList();
    groups.sort((a, b) {
      return (b.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
        a.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
    });
    return groups;
  }

  String _consultationLabel(String? consultationId) {
    if (consultationId == null || consultationId.isEmpty) {
      return 'Sem consulta vinculada';
    }
    return _consultationLabels[consultationId] ?? 'Consulta $consultationId';
  }
}

class _SnapshotSummaryCard extends StatelessWidget {
  const _SnapshotSummaryCard({
    required this.title,
    required this.label,
    required this.body,
  });

  final String title;
  final String label;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: nudeAccent),
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: primaryBrown),
          ),
          const SizedBox(height: 10),
          Text(
            body.trim().isEmpty ? 'Sem conteúdo registrado.' : body.trim(),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _MedicationSnapshotGroup {
  const _MedicationSnapshotGroup({
    required this.key,
    required this.items,
    this.consultationId,
    this.sortDate,
  });

  final String key;
  final String? consultationId;
  final List<ContinuousMedication> items;
  final DateTime? sortDate;
}

String _medicationsSummary(List<ContinuousMedication> items) {
  if (items.isEmpty) {
    return 'Sem medicações registradas.';
  }
  return items
      .map((item) {
        final details = [
          item.name,
          if ((item.dosage ?? '').trim().isNotEmpty) item.dosage!.trim(),
          item.isActive ? 'Ativo' : 'Inativo',
        ];
        return details.join(' • ');
      })
      .join('\n');
}

String _preview(String value) {
  final normalized = value.trim();
  if (normalized.length <= 140) {
    return normalized;
  }
  return '${normalized.substring(0, 140)}...';
}

String _formatDate(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  final year = value.year.toString().padLeft(4, '0');
  return '$day/$month/$year';
}
