import 'package:flutter/foundation.dart';

const agendaStartHour = 8;
const agendaEndHour = 18;
const agendaSlotMinutes = 30;
const agendaDefaultViewportWidth = 1080.0;
const agendaTimeRailWidth = 82.0;
const agendaDayGap = 12.0;
const agendaMonthGap = 14.0;
const agendaSlotHeight = 44.0;
const agendaCompactSlotHeight = 40.0;
const agendaDetailedSlotHeight = 48.0;

enum AgendaDensity {
  meses(
    label: 'Meses',
    shortLabel: 'M',
    minDayWidth: 0,
    slotHeight: 0,
    detailsThreshold: 0,
    minMonthWidth: 180,
  ),
  compacta(
    label: 'Compacta',
    shortLabel: 'C',
    minDayWidth: 128,
    slotHeight: agendaCompactSlotHeight,
    detailsThreshold: 168,
    minMonthWidth: 0,
  ),
  padrao(
    label: 'Padrao',
    shortLabel: 'P',
    minDayWidth: 170,
    slotHeight: agendaSlotHeight,
    detailsThreshold: 200,
    minMonthWidth: 0,
  ),
  confortavel(
    label: 'Confortavel',
    shortLabel: 'F',
    minDayWidth: 220,
    slotHeight: 46,
    detailsThreshold: 236,
    minMonthWidth: 0,
  ),
  detalhada(
    label: 'Detalhada',
    shortLabel: 'D',
    minDayWidth: 300,
    slotHeight: agendaDetailedSlotHeight,
    detailsThreshold: 276,
    minMonthWidth: 0,
  );

  const AgendaDensity({
    required this.label,
    required this.shortLabel,
    required this.minDayWidth,
    required this.slotHeight,
    required this.detailsThreshold,
    required this.minMonthWidth,
  });

  final String label;
  final String shortLabel;
  final double minDayWidth;
  final double slotHeight;
  final double detailsThreshold;
  final double minMonthWidth;

  bool get isMonthly => this == AgendaDensity.meses;
}

@immutable
class AgendaCalendarInterval {
  const AgendaCalendarInterval({
    required this.anchorDate,
    required this.dayCount,
    required this.monthCount,
    required this.visibleDays,
    required this.visibleMonths,
    required this.startAt,
    required this.endAt,
    required this.isMonthly,
  });

  final DateTime anchorDate;
  final int dayCount;
  final int monthCount;
  final List<DateTime> visibleDays;
  final List<DateTime> visibleMonths;
  final DateTime startAt;
  final DateTime endAt;
  final bool isMonthly;
}

@immutable
class AgendaViewportLayout {
  const AgendaViewportLayout({
    required this.density,
    required this.viewportWidth,
    required this.dayCount,
    required this.dayWidth,
    required this.monthCount,
    required this.monthWidth,
    required this.slotHeight,
    required this.showExtendedDetails,
  });

  final AgendaDensity density;
  final double viewportWidth;
  final int dayCount;
  final double dayWidth;
  final int monthCount;
  final double monthWidth;
  final double slotHeight;
  final bool showExtendedDetails;

  bool get isMonthly => density.isMonthly;
}

AgendaCalendarInterval buildAgendaInterval({
  required DateTime anchorDate,
  required AgendaViewportLayout layout,
}) {
  final normalizedAnchor = layout.isMonthly
      ? normalizeAgendaMonth(anchorDate)
      : normalizeAgendaDate(anchorDate);
  if (layout.isMonthly) {
    final visibleMonths = List<DateTime>.generate(
      layout.monthCount,
      (index) =>
          DateTime(normalizedAnchor.year, normalizedAnchor.month + index),
    );
    return AgendaCalendarInterval(
      anchorDate: normalizedAnchor,
      dayCount: 0,
      monthCount: layout.monthCount,
      visibleDays: const <DateTime>[],
      visibleMonths: visibleMonths,
      startAt: visibleMonths.first,
      endAt: DateTime(visibleMonths.last.year, visibleMonths.last.month + 1),
      isMonthly: true,
    );
  }

  final normalizedDayCount = clampAgendaDayCount(layout.dayCount);
  final visibleDays = List<DateTime>.generate(
    normalizedDayCount,
    (index) => normalizedAnchor.add(Duration(days: index)),
  );
  return AgendaCalendarInterval(
    anchorDate: normalizedAnchor,
    dayCount: normalizedDayCount,
    monthCount: 0,
    visibleDays: visibleDays,
    visibleMonths: const <DateTime>[],
    startAt: normalizedAnchor,
    endAt: normalizedAnchor.add(Duration(days: normalizedDayCount)),
    isMonthly: false,
  );
}

AgendaViewportLayout buildAgendaViewportLayout({
  required double viewportWidth,
  required AgendaDensity density,
}) {
  final safeViewportWidth = viewportWidth.isFinite && viewportWidth > 0
      ? viewportWidth
      : agendaDefaultViewportWidth;
  if (density.isMonthly) {
    final computedMonthCount = clampAgendaMonthCount(
      ((safeViewportWidth + agendaMonthGap) /
              (density.minMonthWidth + agendaMonthGap))
          .floor(),
    );
    final totalGap = agendaMonthGap * (computedMonthCount - 1);
    final monthWidth = ((safeViewportWidth - totalGap) / computedMonthCount)
        .clamp(density.minMonthWidth, density.minMonthWidth + 56);
    return AgendaViewportLayout(
      density: density,
      viewportWidth: safeViewportWidth,
      dayCount: 0,
      dayWidth: 0,
      monthCount: computedMonthCount,
      monthWidth: monthWidth,
      slotHeight: 0,
      showExtendedDetails: false,
    );
  }
  final usableWidth = (safeViewportWidth - agendaTimeRailWidth).clamp(
    density.minDayWidth,
    double.infinity,
  );
  final dayExtent = density.minDayWidth + agendaDayGap;
  final computedDayCount = clampAgendaDayCount(
    ((usableWidth + agendaDayGap) / dayExtent).floor(),
  );
  final totalGap = agendaDayGap * (computedDayCount - 1);
  final computedDayWidth = ((usableWidth - totalGap) / computedDayCount).clamp(
    density.minDayWidth,
    density == AgendaDensity.detalhada
        ? density.minDayWidth + 72
        : density.minDayWidth + 48,
  );
  return AgendaViewportLayout(
    density: density,
    viewportWidth: safeViewportWidth,
    dayCount: computedDayCount,
    dayWidth: computedDayWidth,
    monthCount: 0,
    monthWidth: 0,
    slotHeight: density.slotHeight,
    showExtendedDetails: computedDayWidth >= density.detailsThreshold,
  );
}

int calculateAgendaVisibleDayCount({
  required double viewportWidth,
  required AgendaDensity density,
}) {
  return buildAgendaViewportLayout(
    viewportWidth: viewportWidth,
    density: density,
  ).dayCount;
}

int clampAgendaDayCount(int value) {
  return value.clamp(1, 14);
}

int clampAgendaMonthCount(int value) {
  return value.clamp(1, 12);
}

DateTime normalizeAgendaDate(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

DateTime normalizeAgendaMonth(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month);
}

AgendaCalendarInterval previousAgendaInterval(AgendaCalendarInterval interval) {
  return interval.isMonthly
      ? AgendaCalendarInterval(
          anchorDate: DateTime(
            interval.anchorDate.year,
            interval.anchorDate.month - interval.monthCount,
          ),
          dayCount: 0,
          monthCount: interval.monthCount,
          visibleDays: const <DateTime>[],
          visibleMonths: List<DateTime>.generate(
            interval.monthCount,
            (index) => DateTime(
              interval.anchorDate.year,
              interval.anchorDate.month - interval.monthCount + index,
            ),
          ),
          startAt: DateTime(
            interval.anchorDate.year,
            interval.anchorDate.month - interval.monthCount,
          ),
          endAt: DateTime(interval.anchorDate.year, interval.anchorDate.month),
          isMonthly: true,
        )
      : buildAgendaInterval(
          anchorDate: interval.anchorDate.subtract(
            Duration(days: interval.dayCount),
          ),
          layout: AgendaViewportLayout(
            density: AgendaDensity.padrao,
            viewportWidth: agendaDefaultViewportWidth,
            dayCount: interval.dayCount,
            dayWidth: 0,
            monthCount: 0,
            monthWidth: 0,
            slotHeight: interval.dayCount == 0 ? 0 : agendaSlotHeight,
            showExtendedDetails: false,
          ),
        );
}

AgendaCalendarInterval nextAgendaInterval(AgendaCalendarInterval interval) {
  return interval.isMonthly
      ? AgendaCalendarInterval(
          anchorDate: DateTime(
            interval.anchorDate.year,
            interval.anchorDate.month + interval.monthCount,
          ),
          dayCount: 0,
          monthCount: interval.monthCount,
          visibleDays: const <DateTime>[],
          visibleMonths: List<DateTime>.generate(
            interval.monthCount,
            (index) => DateTime(
              interval.anchorDate.year,
              interval.anchorDate.month + interval.monthCount + index,
            ),
          ),
          startAt: DateTime(
            interval.anchorDate.year,
            interval.anchorDate.month + interval.monthCount,
          ),
          endAt: DateTime(
            interval.anchorDate.year,
            interval.anchorDate.month + (interval.monthCount * 2),
          ),
          isMonthly: true,
        )
      : buildAgendaInterval(
          anchorDate: interval.anchorDate.add(
            Duration(days: interval.dayCount),
          ),
          layout: AgendaViewportLayout(
            density: AgendaDensity.padrao,
            viewportWidth: agendaDefaultViewportWidth,
            dayCount: interval.dayCount,
            dayWidth: 0,
            monthCount: 0,
            monthWidth: 0,
            slotHeight: interval.dayCount == 0 ? 0 : agendaSlotHeight,
            showExtendedDetails: false,
          ),
        );
}

List<DateTime> agendaTimeSlots() {
  const totalMinutes = (agendaEndHour - agendaStartHour) * 60;
  final totalSlots = totalMinutes ~/ agendaSlotMinutes;
  return List<DateTime>.generate(totalSlots, (index) {
    final total = (agendaStartHour * 60) + (index * agendaSlotMinutes);
    return DateTime(2000, 1, 1, total ~/ 60, total % 60);
  });
}

String formatAgendaDayLabel(DateTime value) {
  const weekDays = <String>['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab', 'Dom'];
  final index = value.weekday - 1;
  final label = weekDays[index.clamp(0, weekDays.length - 1)];
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$label $day/$month';
}

String formatAgendaMonthYear(DateTime value) {
  const months = <String>[
    'Janeiro',
    'Fevereiro',
    'Marco',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];
  return '${months[value.month - 1]} ${value.year}';
}

String formatAgendaMonthShort(DateTime value) {
  const months = <String>[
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
  return '${months[value.month - 1]} ${value.year}';
}

String formatAgendaTime(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
