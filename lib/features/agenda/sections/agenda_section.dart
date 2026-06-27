import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_theme.dart';
import '../../../app/navigation/app_module_config.dart';
import '../../../app/session/app_session_controller.dart';
import '../controllers/agenda_controller.dart';
import '../models/agenda_calendar.dart';
import '../models/agenda_consultation.dart';

class AgendaSection extends StatefulWidget {
  const AgendaSection({
    super.key,
    required this.sessionController,
    this.controller,
  });

  final AppSessionController sessionController;
  final AgendaController? controller;

  @override
  State<AgendaSection> createState() => _AgendaSectionState();
}

class _AgendaSectionState extends State<AgendaSection> {
  late final AgendaController _controller;
  final ScrollController _scrollController = ScrollController();
  bool _isScalingBoard = false;
  final List<ScrollHoldController> _scrollHolds = <ScrollHoldController>[];

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        AgendaController(sessionController: widget.sessionController);
    _controller.initialize();
  }

  @override
  void dispose() {
    _releaseScrollHolds();
    _scrollController.dispose();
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

        return SingleChildScrollView(
          controller: _scrollController,
          physics: _isScalingBoard
              ? const NeverScrollableScrollPhysics()
              : const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AgendaToolbar(
                controller: _controller,
                onCreate: () => _openForm(context),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 1200;
                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _AgendaBoard(
                          controller: _controller,
                          onTapConsultation: (consultation) =>
                              _openConsultationActions(context, consultation),
                          onTapEmptySlot: (dateTime) =>
                              _openForm(context, startAt: dateTime),
                          onTapMonth: _controller.zoomIntoMonth,
                          onScaleStateChanged: _handleBoardScaleStateChanged,
                        ),
                        const SizedBox(height: 18),
                        _AgendaCalendarRail(
                          controller: _controller,
                          onJumpToMonth: _controller.jumpToMonth,
                        ),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _AgendaBoard(
                          controller: _controller,
                          onTapConsultation: (consultation) =>
                              _openConsultationActions(context, consultation),
                          onTapEmptySlot: (dateTime) =>
                              _openForm(context, startAt: dateTime),
                          onTapMonth: _controller.zoomIntoMonth,
                          onScaleStateChanged: _handleBoardScaleStateChanged,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 2,
                        child: _AgendaCalendarRail(
                          controller: _controller,
                          onJumpToMonth: _controller.jumpToMonth,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openForm(BuildContext context, {DateTime? startAt}) async {
    _controller.startCreate(startAt: startAt);
    await showDialog<void>(
      context: context,
      builder: (context) => _AgendaFormDialog(controller: _controller),
    );
  }

  Future<void> _openEdit(
    BuildContext context,
    AgendaConsultation active,
  ) async {
    _controller.startEdit(active);
    await showDialog<void>(
      context: context,
      builder: (context) => _AgendaFormDialog(controller: _controller),
    );
  }

  Future<void> _openConsultationActions(
    BuildContext context,
    AgendaConsultation consultation,
  ) async {
    _controller.selectConsultation(consultation);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => _AgendaConsultationActionsSheet(
        consultation: consultation,
        controller: _controller,
        onEdit: () async {
          Navigator.of(context).pop();
          await _openEdit(this.context, consultation);
        },
        onOpenPatient: () async {
          await _controller.openPatientConsultation();
          if (this.context.mounted) {
            this.context.go('$prontuarioModuleBaseRoute/consultas');
          }
        },
      ),
    );
  }

  void _handleBoardScaleStateChanged(bool isScaling) {
    if (_isScalingBoard == isScaling) {
      return;
    }
    if (isScaling) {
      _acquireScrollHolds();
    } else {
      _releaseScrollHolds();
    }
    setState(() {
      _isScalingBoard = isScaling;
    });
  }

  void _acquireScrollHolds() {
    _releaseScrollHolds();
    if (_scrollController.hasClients) {
      _scrollHolds.add(_scrollController.position.hold(() {}));
    }

    final primaryController = PrimaryScrollController.maybeOf(context);
    if (primaryController != null &&
        primaryController != _scrollController &&
        primaryController.hasClients) {
      for (final position in primaryController.positions) {
        _scrollHolds.add(position.hold(() {}));
      }
    }
  }

  void _releaseScrollHolds() {
    for (final hold in _scrollHolds) {
      hold.cancel();
    }
    _scrollHolds.clear();
  }
}

class _AgendaToolbar extends StatelessWidget {
  const _AgendaToolbar({required this.controller, required this.onCreate});

  final AgendaController controller;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 12,
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Agenda medica',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatAgendaMonthYear(controller.interval.anchorDate),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Novo agendamento'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: 'Periodo anterior',
                onPressed: controller.previousInterval,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              OutlinedButton(
                onPressed: controller.goToToday,
                child: const Text('Hoje'),
              ),
              IconButton(
                tooltip: 'Proximo periodo',
                onPressed: controller.nextInterval,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
              Tooltip(
                message: 'Reduzir densidade',
                child: IconButton(
                  key: const ValueKey<String>('agenda-density-decrease'),
                  onPressed: controller.density.index == 0
                      ? null
                      : () => controller.updateDensity(
                          AgendaDensity.values[controller.density.index - 1],
                        ),
                  icon: const Icon(Icons.zoom_out_rounded),
                ),
              ),
              SizedBox(
                width: 240,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Densidade',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: primaryBrownDark,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          controller.density.label,
                          key: const ValueKey<String>('agenda-density-label'),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: nudeTextMuted),
                        ),
                        TextButton(
                          onPressed: controller.density == AgendaDensity.padrao
                              ? null
                              : controller.resetDensity,
                          child: const Text('Padrao'),
                        ),
                      ],
                    ),
                    Slider(
                      key: const ValueKey<String>('agenda-density-slider'),
                      value: controller.density.index.toDouble(),
                      min: 0,
                      max: (AgendaDensity.values.length - 1).toDouble(),
                      divisions: AgendaDensity.values.length - 1,
                      label: controller.density.label,
                      onChanged: (value) {
                        controller.updateDensity(
                          AgendaDensity.values[value.round()],
                        );
                      },
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: 'Aumentar densidade',
                child: IconButton(
                  key: const ValueKey<String>('agenda-density-increase'),
                  onPressed:
                      controller.density.index ==
                          AgendaDensity.values.length - 1
                      ? null
                      : () => controller.updateDensity(
                          AgendaDensity.values[controller.density.index + 1],
                        ),
                  icon: const Icon(Icons.zoom_in_rounded),
                ),
              ),
              Chip(
                label: Text(
                  controller.interval.isMonthly
                      ? '${controller.interval.monthCount} meses visiveis'
                      : '${controller.interval.dayCount} dias visiveis',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgendaBoard extends StatefulWidget {
  const _AgendaBoard({
    required this.controller,
    required this.onTapConsultation,
    required this.onTapEmptySlot,
    required this.onTapMonth,
    required this.onScaleStateChanged,
  });

  final AgendaController controller;
  final ValueChanged<AgendaConsultation> onTapConsultation;
  final ValueChanged<DateTime> onTapEmptySlot;
  final ValueChanged<DateTime> onTapMonth;
  final ValueChanged<bool> onScaleStateChanged;

  @override
  State<_AgendaBoard> createState() => _AgendaBoardState();
}

class _AgendaBoardState extends State<_AgendaBoard> {
  static const _zoomInThreshold = 1.08;
  static const _zoomOutThreshold = 0.92;

  bool _densityChangedDuringScale = false;

  @override
  Widget build(BuildContext context) {
    if (widget.controller.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.controller.loadError != null &&
        widget.controller.items.isEmpty) {
      return _CardShell(
        child: _InlineErrorState(
          message: widget.controller.loadError!,
          onRetry: widget.controller.retry,
        ),
      );
    }

    return GestureDetector(
      key: const ValueKey<String>('agenda-zoom-surface'),
      behavior: HitTestBehavior.opaque,
      onScaleStart: (_) {
        _densityChangedDuringScale = false;
        widget.onScaleStateChanged(true);
      },
      onScaleUpdate: (details) {
        if (_densityChangedDuringScale) {
          return;
        }
        if (details.scale >= _zoomInThreshold) {
          _densityChangedDuringScale = true;
          widget.controller.zoomInDensity();
          return;
        }
        if (details.scale <= _zoomOutThreshold) {
          _densityChangedDuringScale = true;
          widget.controller.zoomOutDensity();
        }
      },
      onScaleEnd: (_) {
        _densityChangedDuringScale = false;
        widget.onScaleStateChanged(false);
      },
      child: _CardShell(
        child: LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.controller.updateViewportWidth(constraints.maxWidth);
            });
            final layout = widget.controller.viewportLayout;
            if (layout.isMonthly) {
              return _AgendaMonthGrid(
                controller: widget.controller,
                layout: layout,
                onTapMonth: widget.onTapMonth,
              );
            }
            final boardHeight =
                60 + (agendaTimeSlots().length * layout.slotHeight);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Grade de horarios',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Clique em um horario vazio para criar um novo agendamento.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
                ),
                if (widget.controller.items.isEmpty) ...[
                  const SizedBox(height: 18),
                  const _EmptyState(
                    title: 'Nenhum agendamento no periodo',
                    body:
                        'Use o botao de novo agendamento ou clique em um horario livre.',
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: boardHeight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      key: const ValueKey<String>('agenda-grid'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: agendaTimeRailWidth,
                          child: Column(
                            children: [
                              const SizedBox(height: 50),
                              for (final slot in agendaTimeSlots())
                                SizedBox(
                                  height: layout.slotHeight,
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      formatAgendaTime(slot),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        for (final day
                            in widget.controller.interval.visibleDays) ...[
                          _AgendaDayColumn(
                            day: day,
                            consultations: _consultationsForDay(
                              widget.controller.items,
                              day,
                            ),
                            activeConsultationId:
                                widget.controller.activeConsultation?.id,
                            layout: layout,
                            onTapConsultation: widget.onTapConsultation,
                            onTapEmptySlot: widget.onTapEmptySlot,
                          ),
                          const SizedBox(width: agendaDayGap),
                        ],
                      ],
                    ),
                  ),
                ),
                if (widget.controller.loadError != null &&
                    widget.controller.items.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    widget.controller.loadError!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: errorText),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<AgendaConsultation> _consultationsForDay(
    List<AgendaConsultation> items,
    DateTime day,
  ) {
    return items.where((item) {
      final start = item.effectiveStartAt;
      if (start == null) {
        return false;
      }
      return start.year == day.year &&
          start.month == day.month &&
          start.day == day.day;
    }).toList();
  }
}

class _AgendaMonthGrid extends StatelessWidget {
  const _AgendaMonthGrid({
    required this.controller,
    required this.layout,
    required this.onTapMonth,
  });

  final AgendaController controller;
  final AgendaViewportLayout layout;
  final ValueChanged<DateTime> onTapMonth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Visao mensal',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Selecione um mes para aproximar e voltar aos dias.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
        ),
        const SizedBox(height: 18),
        Wrap(
          key: const ValueKey<String>('agenda-month-grid'),
          spacing: agendaMonthGap,
          runSpacing: agendaMonthGap,
          children: [
            for (final month in controller.interval.visibleMonths)
              _AgendaMonthCard(
                month: month,
                width: layout.monthWidth,
                consultations: _consultationsForMonth(controller.items, month),
                onTap: () => onTapMonth(month),
              ),
          ],
        ),
      ],
    );
  }

  List<AgendaConsultation> _consultationsForMonth(
    List<AgendaConsultation> items,
    DateTime month,
  ) {
    return items.where((item) {
      final start = item.effectiveStartAt;
      return start != null &&
          start.year == month.year &&
          start.month == month.month;
    }).toList();
  }
}

class _AgendaMonthCard extends StatelessWidget {
  const _AgendaMonthCard({
    required this.month,
    required this.width,
    required this.consultations,
    required this.onTap,
  });

  final DateTime month;
  final double width;
  final List<AgendaConsultation> consultations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFCFCFC),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey<String>('agenda-month-${month.toIso8601String()}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: nudeAccent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatAgendaMonthShort(month),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                consultations.isEmpty
                    ? 'Sem agendamentos'
                    : '${consultations.length} agendamento(s)',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: bodyText),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: consultations.take(3).map((consultation) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: successSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      formatAgendaTime(consultation.effectiveStartAt!),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgendaDayColumn extends StatelessWidget {
  const _AgendaDayColumn({
    required this.day,
    required this.consultations,
    required this.activeConsultationId,
    required this.layout,
    required this.onTapConsultation,
    required this.onTapEmptySlot,
  });

  final DateTime day;
  final List<AgendaConsultation> consultations;
  final String? activeConsultationId;
  final AgendaViewportLayout layout;
  final ValueChanged<AgendaConsultation> onTapConsultation;
  final ValueChanged<DateTime> onTapEmptySlot;

  @override
  Widget build(BuildContext context) {
    final slots = agendaTimeSlots();

    return SizedBox(
      key: ValueKey<String>('agenda-day-${day.toIso8601String()}'),
      width: layout.dayWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 42,
            child: Text(
              formatAgendaDayLabel(day),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            height: slots.length * layout.slotHeight,
            decoration: BoxDecoration(
              color: const Color(0xFFFCFCFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: nudeAccent),
            ),
            child: Stack(
              children: [
                for (var index = 0; index < slots.length; index++)
                  Positioned(
                    top: index * layout.slotHeight,
                    left: 0,
                    right: 0,
                    child: InkWell(
                      key: ValueKey<String>(
                        'agenda-slot-${day.toIso8601String()}-$index',
                      ),
                      onTap: () => onTapEmptySlot(
                        DateTime(
                          day.year,
                          day.month,
                          day.day,
                          slots[index].hour,
                          slots[index].minute,
                        ),
                      ),
                      child: Container(
                        height: layout.slotHeight,
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: index == 0
                                  ? Colors.transparent
                                  : nudeAccentSoft,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                for (final consultation in consultations)
                  _AgendaConsultationCard(
                    consultation: consultation,
                    layout: layout,
                    isActive: consultation.id == activeConsultationId,
                    onTap: () => onTapConsultation(consultation),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AgendaConsultationCard extends StatelessWidget {
  const _AgendaConsultationCard({
    required this.consultation,
    required this.layout,
    required this.isActive,
    required this.onTap,
  });

  final AgendaConsultation consultation;
  final AgendaViewportLayout layout;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final start = consultation.effectiveStartAt;
    final end = consultation.effectiveEndAt;
    if (start == null || end == null) {
      return const SizedBox.shrink();
    }

    final topMinutes = ((start.hour - agendaStartHour) * 60) + start.minute;
    final top = (topMinutes / agendaSlotMinutes) * layout.slotHeight;
    final durationMinutes = end.difference(start).inMinutes.clamp(30, 24 * 60);
    final height = ((durationMinutes / agendaSlotMinutes) * layout.slotHeight)
        .toDouble()
        .clamp(72.0, 240.0);
    final palette = _statusPalette(consultation.status);
    final compact = height < 96 || layout.dayWidth < 150;
    final detailed = layout.showExtendedDetails && height >= 110;

    return Positioned(
      top: top,
      left: 6,
      right: 6,
      child: Material(
        color: palette.$1,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey<String>('agenda-card-${consultation.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: height,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isActive ? primaryBrownDark : palette.$2,
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatAgendaTime(start)} - ${formatAgendaTime(end)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: primaryBrownDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          '${consultation.displayPatientName} · ${agendaStatusLabel(consultation.status)}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: primaryBrownDark,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatAgendaTime(start)} - ${formatAgendaTime(end)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: primaryBrownDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        consultation.displayPatientName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: primaryBrownDark,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: detailed
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    consultation.displayTitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: bodyText),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${durationMinutes.toInt()} min · ${agendaStatusLabel(consultation.status)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: nudeTextMuted),
                                  ),
                                  if ((consultation.notes?.trim().isNotEmpty ??
                                      false)) ...[
                                    const SizedBox(height: 4),
                                    Expanded(
                                      child: Text(
                                        consultation.notes!.trim(),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: bodyText),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            : Text(
                                consultation.displayTitle,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: bodyText),
                              ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _AgendaCalendarRail extends StatelessWidget {
  const _AgendaCalendarRail({
    required this.controller,
    required this.onJumpToMonth,
  });

  final AgendaController controller;
  final ValueChanged<int> onJumpToMonth;

  @override
  Widget build(BuildContext context) {
    final currentMonth = controller.interval.anchorDate.month;
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Navegacao mensal',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ano ${controller.interval.anchorDate.year}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var month = 1; month <= 12; month++)
                ChoiceChip(
                  label: Text(_monthShortLabel(month)),
                  selected: month == currentMonth,
                  onSelected: (_) => onJumpToMonth(month),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgendaConsultationActionsSheet extends StatelessWidget {
  const _AgendaConsultationActionsSheet({
    required this.consultation,
    required this.controller,
    required this.onEdit,
    required this.onOpenPatient,
  });

  final AgendaConsultation consultation;
  final AgendaController controller;
  final Future<void> Function() onEdit;
  final Future<void> Function() onOpenPatient;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              consultation.displayPatientName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              consultation.displayTitle,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: bodyText),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    await controller.markCompleted();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Marcar realizada'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    await controller.markCancelled();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await onOpenPatient();
                  },
                  child: const Text('Abrir prontuario/consulta'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaFormDialog extends StatefulWidget {
  const _AgendaFormDialog({required this.controller});

  final AgendaController controller;

  @override
  State<_AgendaFormDialog> createState() => _AgendaFormDialogState();
}

class _AgendaFormDialogState extends State<_AgendaFormDialog> {
  late final TextEditingController _patientSearchController;
  late final TextEditingController _notesController;
  late final TextEditingController _chiefComplaintController;
  late final TextEditingController _physicalExamController;
  late final TextEditingController _conductController;
  bool _showClinicalFields = false;

  @override
  void initState() {
    super.initState();
    _patientSearchController = TextEditingController();
    _notesController = TextEditingController(text: widget.controller.notes);
    _chiefComplaintController = TextEditingController(
      text: widget.controller.chiefComplaint,
    );
    _physicalExamController = TextEditingController(
      text: widget.controller.physicalExam,
    );
    _conductController = TextEditingController(text: widget.controller.conduct);
  }

  @override
  void dispose() {
    _patientSearchController.dispose();
    _notesController.dispose();
    _chiefComplaintController.dispose();
    _physicalExamController.dispose();
    _conductController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        _syncControllers();
        return AlertDialog(
          title: Text(
            widget.controller.formMode == AgendaFormMode.creating
                ? 'Novo agendamento'
                : 'Editar agendamento',
          ),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    key: const ValueKey<String>('agenda-patient-search'),
                    controller: _patientSearchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: widget.controller.searchPatients,
                    decoration: InputDecoration(
                      labelText: 'Buscar paciente',
                      suffixIcon: IconButton(
                        tooltip: 'Buscar paciente',
                        onPressed: () => widget.controller.searchPatients(
                          _patientSearchController.text,
                        ),
                        icon: const Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.controller.selectedPatient != null)
                    Text(
                      'Paciente selecionado: ${widget.controller.selectedPatient!.name}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (widget.controller.isSearchingPatients)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (widget.controller.patientSearchError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        widget.controller.patientSearchError!,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: errorText),
                      ),
                    )
                  else if (widget.controller.patientResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      constraints: const BoxConstraints(maxHeight: 180),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: nudeAccent),
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final patient
                              in widget.controller.patientResults)
                            ListTile(
                              title: Text(patient.name),
                              subtitle: patient.phone == null
                                  ? null
                                  : Text(patient.phone!),
                              onTap: () =>
                                  widget.controller.selectFormPatient(patient),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  _DateTimePickerField(
                    label: 'Data e hora inicial',
                    value: widget.controller.scheduledStartAt,
                    onChanged: widget.controller.updateScheduledStartAt,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: widget.controller.durationMinutes,
                    decoration: const InputDecoration(labelText: 'Duracao'),
                    items: const <int>[30, 60, 90, 120]
                        .map(
                          (value) => DropdownMenuItem<int>(
                            value: value,
                            child: Text('$value minutos'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.controller.updateDurationMinutes(value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<AgendaConsultationStatus>(
                    initialValue: widget.controller.status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: AgendaConsultationStatus.values
                        .map(
                          (value) => DropdownMenuItem<AgendaConsultationStatus>(
                            value: value,
                            child: Text(agendaStatusLabel(value)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.controller.updateStatus(value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey<String>('agenda-notes'),
                    controller: _notesController,
                    minLines: 3,
                    maxLines: null,
                    onChanged: widget.controller.updateNotes,
                    decoration: const InputDecoration(
                      labelText: 'Observacoes',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ExpansionTile(
                    key: const ValueKey<String>('agenda-clinical-optional'),
                    title: const Text('Dados clinicos opcionais'),
                    initiallyExpanded: _showClinicalFields,
                    onExpansionChanged: (value) {
                      setState(() {
                        _showClinicalFields = value;
                      });
                    },
                    children: [
                      TextField(
                        controller: _chiefComplaintController,
                        onChanged: widget.controller.updateChiefComplaint,
                        decoration: const InputDecoration(
                          labelText: 'Queixa principal',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _physicalExamController,
                        minLines: 3,
                        maxLines: null,
                        onChanged: widget.controller.updatePhysicalExam,
                        decoration: const InputDecoration(
                          labelText: 'Exame fisico',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _conductController,
                        minLines: 3,
                        maxLines: null,
                        onChanged: widget.controller.updateConduct,
                        decoration: const InputDecoration(
                          labelText: 'Conduta',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                  if (_showClinicalFields) const SizedBox(height: 16),
                  if (widget.controller.submitError != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      widget.controller.submitError!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: errorText),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: widget.controller.isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
            FilledButton(
              key: const ValueKey<String>('agenda-submit'),
              onPressed: widget.controller.isSubmitting
                  ? null
                  : () async {
                      final saved = await widget.controller.submit();
                      if (saved && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              child: Text(
                widget.controller.isSubmitting ? 'Salvando...' : 'Salvar',
              ),
            ),
          ],
        );
      },
    );
  }

  void _syncControllers() {
    if (_notesController.text != widget.controller.notes) {
      _notesController.text = widget.controller.notes;
      _notesController.selection = TextSelection.collapsed(
        offset: _notesController.text.length,
      );
    }
    if (_chiefComplaintController.text != widget.controller.chiefComplaint) {
      _chiefComplaintController.text = widget.controller.chiefComplaint;
      _chiefComplaintController.selection = TextSelection.collapsed(
        offset: _chiefComplaintController.text.length,
      );
    }
    if (_physicalExamController.text != widget.controller.physicalExam) {
      _physicalExamController.text = widget.controller.physicalExam;
      _physicalExamController.selection = TextSelection.collapsed(
        offset: _physicalExamController.text.length,
      );
    }
    if (_conductController.text != widget.controller.conduct) {
      _conductController.text = widget.controller.conduct;
      _conductController.selection = TextSelection.collapsed(
        offset: _conductController.text.length,
      );
    }
  }
}

class _DateTimePickerField extends StatelessWidget {
  const _DateTimePickerField({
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
          DateTime(date.year, date.month, date.day, time.hour, time.minute),
        );
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value == null ? 'Selecionar data e hora' : _formatFullDateTime(value),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: value == null ? nudeTextMuted : primaryBrownDark,
          ),
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: nudeAccent),
        ),
        child: child,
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
                fontWeight: FontWeight.w700,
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

(Color, Color) _statusPalette(AgendaConsultationStatus status) {
  return switch (status) {
    AgendaConsultationStatus.scheduled => (successSurface, successBorder),
    AgendaConsultationStatus.completed => (
      const Color(0xFFF1F8F2),
      const Color(0xFFB7D9BD),
    ),
    AgendaConsultationStatus.cancelled => (errorSurface, errorBorder),
  };
}

String _formatFullDateTime(DateTime? value) {
  if (value == null) {
    return 'Nao informado';
  }
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day/$month/${value.year} ${formatAgendaTime(value)}';
}

String _monthShortLabel(int month) {
  const labels = <String>[
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];
  return labels[month - 1];
}
