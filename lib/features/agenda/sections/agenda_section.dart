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
              _AgendaCompactHeader(
                controller: _controller,
                onCreate: () => _openForm(context),
              ),
              const SizedBox(height: 16),
              _AgendaBoard(
                controller: _controller,
                onTapConsultation: (consultation) =>
                    _openConsultationActions(context, consultation),
                onTapEmptySlot: (dateTime) => _openForm(context, startAt: dateTime),
                onScaleStateChanged: (value) {
                  if (_isScalingBoard == value) {
                    return;
                  }
                  setState(() {
                    _isScalingBoard = value;
                  });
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
}

class _AgendaCompactHeader extends StatelessWidget {
  const _AgendaCompactHeader({
    required this.controller,
    required this.onCreate,
  });

  final AgendaController controller;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        spacing: 12,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (controller.canGoBackInHierarchy)
                IconButton(
                  key: const ValueKey<String>('agenda-back-button'),
                  tooltip: 'Voltar',
                  onPressed: controller.goBackHierarchy,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
              IconButton(
                tooltip: 'Periodo anterior',
                onPressed: controller.previousInterval,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              _HeaderTitle(controller: controller),
              IconButton(
                tooltip: 'Proximo periodo',
                onPressed: controller.nextInterval,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              IconButton(
                key: const ValueKey<String>('agenda-zoom-out'),
                tooltip: 'Afastar nivel',
                onPressed: controller.canZoomOut ? controller.zoomOut : null,
                icon: const Icon(Icons.zoom_out_rounded),
              ),
              IconButton(
                key: const ValueKey<String>('agenda-zoom-in'),
                tooltip: 'Aproximar nivel',
                onPressed: controller.canZoomIn ? controller.zoomIn : null,
                icon: const Icon(Icons.zoom_in_rounded),
              ),
              OutlinedButton(
                onPressed: controller.goToToday,
                child: const Text('Hoje'),
              ),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Novo agendamento'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.controller});

  final AgendaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = switch (controller.viewMode) {
      AgendaViewMode.year => controller.anchorDate.year.toString(),
      AgendaViewMode.month => formatAgendaMonthYear(controller.anchorDate),
      AgendaViewMode.day => formatAgendaFullDate(controller.focusedDate),
    };
    final subtitle = switch (controller.viewMode) {
      AgendaViewMode.year => 'Visao anual',
      AgendaViewMode.month => 'Visao mensal',
      AgendaViewMode.day => 'Visao diaria',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(color: nudeTextMuted),
        ),
      ],
    );
  }
}

class _AgendaBoard extends StatefulWidget {
  const _AgendaBoard({
    required this.controller,
    required this.onTapConsultation,
    required this.onTapEmptySlot,
    required this.onScaleStateChanged,
  });

  final AgendaController controller;
  final ValueChanged<AgendaConsultation> onTapConsultation;
  final ValueChanged<DateTime> onTapEmptySlot;
  final ValueChanged<bool> onScaleStateChanged;

  @override
  State<_AgendaBoard> createState() => _AgendaBoardState();
}

class _AgendaBoardState extends State<_AgendaBoard> {
  static const _zoomInThreshold = 1.08;
  static const _zoomOutThreshold = 0.92;

  bool _changedDuringScale = false;

  @override
  Widget build(BuildContext context) {
    if (widget.controller.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.controller.loadError != null && widget.controller.items.isEmpty) {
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
        _changedDuringScale = false;
        widget.onScaleStateChanged(true);
      },
      onScaleUpdate: (details) {
        if (_changedDuringScale) {
          return;
        }
        if (details.scale >= _zoomInThreshold && widget.controller.canZoomIn) {
          _changedDuringScale = true;
          widget.controller.zoomIn();
          return;
        }
        if (details.scale <= _zoomOutThreshold && widget.controller.canZoomOut) {
          _changedDuringScale = true;
          widget.controller.zoomOut();
        }
      },
      onScaleEnd: (_) {
        _changedDuringScale = false;
        widget.onScaleStateChanged(false);
      },
      child: _CardShell(
        child: LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.controller.updateViewportWidth(constraints.maxWidth);
            });
            return switch (widget.controller.viewMode) {
              AgendaViewMode.year => _AgendaYearView(controller: widget.controller),
              AgendaViewMode.month => _AgendaMonthView(controller: widget.controller),
              AgendaViewMode.day => _AgendaDayView(
                controller: widget.controller,
                onTapConsultation: widget.onTapConsultation,
                onTapEmptySlot: widget.onTapEmptySlot,
              ),
            };
          },
        ),
      ),
    );
  }
}

class _AgendaYearView extends StatelessWidget {
  const _AgendaYearView({required this.controller});

  final AgendaController controller;

  @override
  Widget build(BuildContext context) {
    final layout = controller.viewportLayout;
    final monthWidth =
        (layout.viewportWidth - ((layout.yearColumns - 1) * agendaMonthGap)) /
        layout.yearColumns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ano completo',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Toque em um mes para abrir o calendario mensal.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: nudeTextMuted,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          key: const ValueKey<String>('agenda-year-grid'),
          spacing: agendaMonthGap,
          runSpacing: agendaMonthGap,
          children: [
            for (final month in controller.interval.visibleMonths)
              SizedBox(
                width: monthWidth.clamp(240.0, 420.0),
                child: _AgendaYearMonthCard(
                  month: month,
                  focusedDate: controller.focusedDate,
                  items: _consultationsForMonth(controller.items, month),
                  onTap: () => controller.openMonth(month),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _AgendaYearMonthCard extends StatelessWidget {
  const _AgendaYearMonthCard({
    required this.month,
    required this.focusedDate,
    required this.items,
    required this.onTap,
  });

  final DateTime month;
  final DateTime focusedDate;
  final List<AgendaConsultation> items;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final gridStart = startOfAgendaWeek(firstDay);
    final monthDays = List<DateTime>.generate(42, (index) {
      return gridStart.add(Duration(days: index));
    });
    final today = normalizeAgendaDate(DateTime.now());
    final counts = _dayCountMap(items);

    return Material(
      color: const Color(0xFFFCFCFC),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey<String>('agenda-year-month-${month.toIso8601String()}'),
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: nudeAccent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatAgendaMonthShort(month),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _MonthMarker(count: items.length),
                ],
              ),
              const SizedBox(height: 12),
              _WeekHeader(compact: true),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: monthDays.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemBuilder: (context, index) {
                  final day = monthDays[index];
                  final isCurrentMonth = day.month == month.month;
                  final isToday = day == today;
                  final isFocused = day == focusedDate;
                  final hasItems = (counts[day] ?? 0) > 0;

                  return Container(
                    decoration: BoxDecoration(
                      color: isFocused
                          ? primaryBrownDark.withValues(alpha: 0.12)
                          : isToday
                          ? successSurface
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isToday ? successBorder : nudeAccentSoft,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Text(
                            '${day.day}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isCurrentMonth ? primaryBrownDark : nudeTextMuted,
                              fontWeight: isToday || isFocused
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (hasItems)
                          Positioned(
                            bottom: 4,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: primaryBrown,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgendaMonthView extends StatelessWidget {
  const _AgendaMonthView({required this.controller});

  final AgendaController controller;

  @override
  Widget build(BuildContext context) {
    final focused = controller.focusedDate;
    final today = normalizeAgendaDate(DateTime.now());
    final counts = _dayCountMap(controller.items);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mes em foco',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Toque em um dia para abrir a grade horaria.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: nudeTextMuted,
          ),
        ),
        const SizedBox(height: 18),
        _WeekHeader(compact: false),
        const SizedBox(height: 10),
        GridView.builder(
          key: const ValueKey<String>('agenda-month-day-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.interval.visibleDays.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.08,
          ),
          itemBuilder: (context, index) {
            final day = controller.interval.visibleDays[index];
            final isCurrentMonth = day.month == controller.anchorDate.month;
            final isToday = day == today;
            final isFocused = day == focused;
            final count = counts[day] ?? 0;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                key: ValueKey<String>('agenda-month-day-${day.toIso8601String()}'),
                onTap: () => controller.openDay(day),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isFocused
                        ? primaryBrownDark.withValues(alpha: 0.1)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isToday ? successBorder : nudeAccent,
                      width: isFocused ? 1.4 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${day.day}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isCurrentMonth ? primaryBrownDark : nudeTextMuted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      if (count > 0) ...[
                        _MonthMarker(count: count),
                        const SizedBox(height: 6),
                        Text(
                          '$count agendamento(s)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: bodyText,
                          ),
                        ),
                      ] else
                        Text(
                          'Livre',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: nudeTextMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AgendaDayView extends StatelessWidget {
  const _AgendaDayView({
    required this.controller,
    required this.onTapConsultation,
    required this.onTapEmptySlot,
  });

  final AgendaController controller;
  final ValueChanged<AgendaConsultation> onTapConsultation;
  final ValueChanged<DateTime> onTapEmptySlot;

  @override
  Widget build(BuildContext context) {
    final day = controller.focusedDate;
    final layout = controller.viewportLayout;
    final slots = agendaTimeSlots();
    final consultations = _consultationsForDay(controller.items, day);
    final boardHeight = slots.length * layout.slotHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DayStrip(
          focusedDate: day,
          onTapDay: controller.openDay,
        ),
        const SizedBox(height: 16),
        Text(
          'Clique em um horario vazio para criar um novo agendamento.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: nudeTextMuted,
          ),
        ),
        if (consultations.isEmpty) ...[
          const SizedBox(height: 16),
          const _EmptyState(
            title: 'Nenhum agendamento no dia',
            body: 'Use um slot vazio para incluir um novo atendimento.',
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          height: boardHeight + 50,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: agendaTimeRailWidth,
                  child: Column(
                    children: [
                      const SizedBox(height: 50),
                      for (final slot in slots)
                        SizedBox(
                          height: layout.slotHeight,
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              formatAgendaTime(slot),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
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
                        height: boardHeight,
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
                                isActive:
                                    consultation.id == controller.activeConsultation?.id,
                                onTap: () => onTapConsultation(consultation),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (controller.loadError != null && controller.items.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            controller.loadError!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: errorText,
            ),
          ),
        ],
      ],
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.focusedDate,
    required this.onTapDay,
  });

  final DateTime focusedDate;
  final ValueChanged<DateTime> onTapDay;

  @override
  Widget build(BuildContext context) {
    final start = focusedDate.subtract(const Duration(days: 3));
    final today = normalizeAgendaDate(DateTime.now());
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List<Widget>.generate(7, (index) {
        final day = start.add(Duration(days: index));
        final isFocused = day == focusedDate;
        final isToday = day == today;
        return ChoiceChip(
          label: Text(formatAgendaDayLabel(day)),
          selected: isFocused,
          side: BorderSide(color: isToday ? successBorder : nudeAccent),
          onSelected: (_) => onTapDay(day),
        );
      }),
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
            child: Column(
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
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: primaryBrownDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    consultation.displayTitle,
                    maxLines: layout.showExtendedDetails ? 4 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: bodyText,
                    ),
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

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    const labels = <String>['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab', 'Dom'];
    return Row(
      children: [
        for (final label in labels)
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: compact ? nudeTextMuted : primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthMarker extends StatelessWidget {
  const _MonthMarker({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F4EF),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          'Livre',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: nudeTextMuted,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: successSurface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count ag.',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: primaryBrownDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Map<DateTime, int> _dayCountMap(List<AgendaConsultation> items) {
  final counts = <DateTime, int>{};
  for (final item in items) {
    final start = item.effectiveStartAt;
    if (start == null) {
      continue;
    }
    final day = normalizeAgendaDate(start);
    counts.update(day, (value) => value + 1, ifAbsent: () => 1);
  }
  return counts;
}

List<AgendaConsultation> _consultationsForMonth(
  List<AgendaConsultation> items,
  DateTime month,
) {
  return items.where((item) {
    final start = item.effectiveStartAt;
    return start != null && start.year == month.year && start.month == month.month;
  }).toList();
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
    return start.year == day.year && start.month == day.month && start.day == day.day;
  }).toList();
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: bodyText),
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
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: errorText,
                        ),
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
                          for (final patient in widget.controller.patientResults)
                            ListTile(
                              title: Text(patient.name),
                              subtitle: patient.phone == null ? null : Text(patient.phone!),
                              onTap: () => widget.controller.selectFormPatient(patient),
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
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: errorText,
                      ),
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
              child: const Text('Cancelar'),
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
              child: widget.controller.isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _syncControllers() {
    if (_notesController.text != widget.controller.notes) {
      _notesController.text = widget.controller.notes;
    }
    if (_chiefComplaintController.text != widget.controller.chiefComplaint) {
      _chiefComplaintController.text = widget.controller.chiefComplaint;
    }
    if (_physicalExamController.text != widget.controller.physicalExam) {
      _physicalExamController.text = widget.controller.physicalExam;
    }
    if (_conductController.text != widget.controller.conduct) {
      _conductController.text = widget.controller.conduct;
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: errorText,
            ),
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: nudeTextMuted,
              ),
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
