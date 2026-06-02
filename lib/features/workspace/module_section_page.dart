import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../app/app_theme.dart';
import '../../app/navigation/app_module_config.dart';
import '../../app/session/app_session_controller.dart';
import '../../app/session/patient_context.dart';
import '../prontuario/sections/patient_summary_section.dart';

class ModuleSectionPage extends StatefulWidget {
  const ModuleSectionPage({
    super.key,
    required this.sessionController,
    required this.module,
    required this.section,
  });

  final AppSessionController sessionController;
  final AppModuleDefinition module;
  final AppSectionDefinition section;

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
    final theme = Theme.of(context);
    final patient = widget.sessionController.selectedPatient;

    return FutureBuilder<_SectionRealtimeData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.module.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: nudeTextMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.section.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  widget.section.description,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: nudeTextMuted,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (patient != null) _PatientBanner(patient: patient),
              const SizedBox(height: 20),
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
                _MetricsRow(
                  data: snapshot.data ?? const _SectionRealtimeData.empty(),
                ),
                const SizedBox(height: 20),
                _SectionContent(
                  module: widget.module,
                  section: widget.section,
                  patient: patient,
                  data: snapshot.data ?? const _SectionRealtimeData.empty(),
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
    final needImages = _needsImages();
    final needLesions = _needsLesions();

    final consultationsFuture = needConsultations
        ? widget.sessionController.fetchConsultationsForSelectedPatient()
        : Future.value(const <ConsultationResponse>[]);
    final imagesFuture = needImages
        ? widget.sessionController.fetchImagesForSelectedPatient()
        : Future.value(const <ImageResponse>[]);
    final lesionsFuture = needLesions
        ? widget.sessionController.fetchLesionsForSelectedPatient()
        : Future.value(const <LesionResponse>[]);

    final results = await Future.wait<dynamic>([
      consultationsFuture,
      imagesFuture,
      lesionsFuture,
    ]);

    return _SectionRealtimeData(
      consultations: results[0] as List<ConsultationResponse>,
      images: results[1] as List<ImageResponse>,
      lesions: results[2] as List<LesionResponse>,
    );
  }

  bool _needsConsultations() {
    return widget.module.id == 'agenda' ||
        const {
          'resumo',
          'dados',
          'evolucoes',
          'documentos',
          'linha-do-tempo',
        }.contains(widget.section.id);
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
    required this.module,
    required this.section,
    required this.patient,
    required this.data,
  });

  final AppModuleDefinition module;
  final AppSectionDefinition section;
  final PatientContext? patient;
  final _SectionRealtimeData data;

  @override
  Widget build(BuildContext context) {
    if (section.id == 'resumo' && patient != null) {
      return PatientSummarySection(
        patient: patient!,
        consultations: data.consultations,
        images: data.images,
        lesions: data.lesions,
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
          Text(
            [
              patient.phone,
              patient.gender,
            ].whereType<String>().where((item) => item.isNotEmpty).join(' • '),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
          ),
        ],
      ),
    );
  }
}

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.data});

  final _SectionRealtimeData data;

  @override
  Widget build(BuildContext context) {
    final metrics = [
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
    required this.images,
    required this.lesions,
  });

  const _SectionRealtimeData.empty()
    : consultations = const [],
      images = const [],
      lesions = const [];

  final List<ConsultationResponse> consultations;
  final List<ImageResponse> images;
  final List<LesionResponse> lesions;

  bool get isEmpty =>
      consultations.isEmpty && images.isEmpty && lesions.isEmpty;
}
