import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/patient_context.dart';

class PatientSummarySection extends StatelessWidget {
  const PatientSummarySection({
    super.key,
    required this.patient,
    required this.consultations,
    required this.images,
    required this.lesions,
  });

  final PatientContext patient;
  final List<ConsultationResponse> consultations;
  final List<ImageResponse> images;
  final List<LesionResponse> lesions;

  @override
  Widget build(BuildContext context) {
    final recentConsultations = [...consultations]
      ..sort(
        (a, b) =>
            _consultationSortValue(b).compareTo(_consultationSortValue(a)),
      );
    final recentImages = [...images]
      ..sort(
        (a, b) => (b.createdAt ?? DateTime(1900)).compareTo(
          a.createdAt ?? DateTime(1900),
        ),
      );
    final recentLesions = [...lesions]
      ..sort(
        (a, b) => (b.createdAt ?? DateTime(1900)).compareTo(
          a.createdAt ?? DateTime(1900),
        ),
      );

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: _SummaryHeroCard(
                patient: patient,
                consultationCount: consultations.length,
                imageCount: images.length,
                lesionCount: lesions.length,
                lastConsultation: recentConsultations.isEmpty
                    ? null
                    : recentConsultations.first,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              flex: 2,
              child: _ClinicalSignalsCard(
                consultations: consultations,
                images: images,
                lesions: lesions,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SummaryListCard<ConsultationResponse>(
                title: 'Últimas evoluções',
                emptyMessage: 'Nenhuma evolução retornada para este paciente.',
                items: recentConsultations.take(3).toList(),
                titleBuilder: (item) =>
                    item.chiefComplaint?.trim().isNotEmpty == true
                    ? item.chiefComplaint!.trim()
                    : 'Consulta sem queixa principal',
                subtitleBuilder: (item) {
                  final pieces =
                      [
                            _formatDate(item.consultationDate?.toString()),
                            _trimOrFallback(item.conduct, null),
                          ]
                          .whereType<String>()
                          .where((item) => item.isNotEmpty)
                          .toList();
                  return pieces.isEmpty
                      ? 'Sem detalhes complementares.'
                      : pieces.join(' • ');
                },
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: _SummaryListCard<ImageResponse>(
                title: 'Fotos recentes',
                emptyMessage: 'Nenhuma imagem retornada para este paciente.',
                items: recentImages.take(4).toList(),
                titleBuilder: (item) => _trimOrFallback(
                  item.bodyRegion,
                  _trimOrFallback(item.type, 'Imagem clínica'),
                ),
                subtitleBuilder: (item) {
                  final pieces =
                      [
                            _trimOrFallback(item.type, null),
                            _formatDateTime(item.createdAt),
                            item.uploadStatus,
                          ]
                          .whereType<String>()
                          .where((item) => item.isNotEmpty)
                          .toList();
                  return pieces.isEmpty ? item.s3Key : pieces.join(' • ');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _SummaryListCard<LesionResponse>(
          title: 'Lesões acompanhadas',
          emptyMessage: 'Nenhuma lesão registrada para este paciente.',
          items: recentLesions.take(4).toList(),
          titleBuilder: (item) =>
              _trimOrFallback(item.label, 'Lesão sem rótulo definido'),
          subtitleBuilder: (item) {
            final pieces = [
              _trimOrFallback(item.bodyRegion, null),
              _trimOrFallback(item.status, null),
              _formatDateTime(item.createdAt),
            ].whereType<String>().where((item) => item.isNotEmpty).toList();
            return pieces.isEmpty
                ? 'Sem detalhes complementares.'
                : pieces.join(' • ');
          },
        ),
      ],
    );
  }

  DateTime _consultationSortValue(ConsultationResponse item) {
    final date = item.consultationDate?.toDateTime();
    return item.createdAt ?? date ?? DateTime(1900);
  }
}

class _SummaryHeroCard extends StatelessWidget {
  const _SummaryHeroCard({
    required this.patient,
    required this.consultationCount,
    required this.imageCount,
    required this.lesionCount,
    required this.lastConsultation,
  });

  final PatientContext patient;
  final int consultationCount;
  final int imageCount;
  final int lesionCount;
  final ConsultationResponse? lastConsultation;

  @override
  Widget build(BuildContext context) {
    final details = [
      patient.phone,
      patient.gender,
    ].whereType<String>().where((item) => item.isNotEmpty).join(' • ');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [nudeAccentSoft, surfaceStrong],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: successBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Visão inicial do caso',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            patient.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              details,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: nudeTextMuted),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            lastConsultation == null
                ? 'Ainda não há evolução registrada via API para este paciente.'
                : 'Última evolução em ${_formatDate(lastConsultation!.consultationDate?.toString())} com foco em ${_trimOrFallback(lastConsultation!.chiefComplaint, 'atualização clínica geral')}.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: primaryBrownDark,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MiniMetric(
                label: 'Consultas',
                value: consultationCount.toString(),
              ),
              _MiniMetric(label: 'Imagens', value: imageCount.toString()),
              _MiniMetric(label: 'Lesões', value: lesionCount.toString()),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(20),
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
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClinicalSignalsCard extends StatelessWidget {
  const _ClinicalSignalsCard({
    required this.consultations,
    required this.images,
    required this.lesions,
  });

  final List<ConsultationResponse> consultations;
  final List<ImageResponse> images;
  final List<LesionResponse> lesions;

  @override
  Widget build(BuildContext context) {
    final activeLesions = lesions
        .where((item) => (item.status ?? '').toLowerCase() == 'active')
        .length;
    final uploadedImages = images
        .where((item) => item.uploadStatus.toLowerCase() == 'uploaded')
        .length;

    final signals = <String>[
      consultations.isEmpty
          ? 'Sem evoluções registradas até agora.'
          : '${consultations.length} evolução(ões) disponível(is) para leitura rápida.',
      images.isEmpty
          ? 'Sem fotos clínicas vinculadas ao caso.'
          : '$uploadedImages imagem(ns) com upload concluído no acervo do paciente.',
      lesions.isEmpty
          ? 'Sem lesões acompanhadas pela API.'
          : '$activeLesions lesão(ões) marcada(s) como ativa(s).',
    ];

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
            'Sinais rápidos do prontuário',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          for (final signal in signals) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(
                    Icons.bolt_outlined,
                    size: 18,
                    color: primaryBrown,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    signal,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: primaryBrownDark,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SummaryListCard<T> extends StatelessWidget {
  const _SummaryListCard({
    required this.title,
    required this.emptyMessage,
    required this.items,
    required this.titleBuilder,
    required this.subtitleBuilder,
  });

  final String title;
  final String emptyMessage;
  final List<T> items;
  final String Function(T item) titleBuilder;
  final String Function(T item) subtitleBuilder;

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
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          if (items.isEmpty)
            Text(
              emptyMessage,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: nudeTextMuted,
                height: 1.45,
              ),
            )
          else
            for (final item in items) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: nudeSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: nudeAccent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleBuilder(item),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitleBuilder(item),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: nudeTextMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

String _trimOrFallback(String? value, String? fallback) {
  final trimmed = value?.trim();
  if (trimmed != null && trimmed.isNotEmpty) {
    return trimmed;
  }
  return fallback ?? '';
}

String _formatDate(String? value) {
  if (value == null || value.isEmpty) {
    return 'data indisponível';
  }

  final parts = value.split('-');
  if (parts.length != 3) {
    return value;
  }
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

String _formatDateTime(DateTime? value) {
  if (value == null) {
    return 'data indisponível';
  }
  final date = value.toLocal();
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString();
  return '$day/$month/$year';
}
