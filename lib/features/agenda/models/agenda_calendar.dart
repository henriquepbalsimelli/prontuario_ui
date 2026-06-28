import 'package:flutter/foundation.dart';

const agendaStartHour = 8;
const agendaEndHour = 18;
const agendaSlotMinutes = 30;
const agendaDefaultViewportWidth = 1080.0;
const agendaTimeRailWidth = 82.0;
const agendaDayGap = 12.0;
const agendaMonthGap = 14.0;
const agendaSlotHeight = 44.0;

enum AgendaViewMode { year, month, day }

@immutable
class AgendaCalendarInterval {
  const AgendaCalendarInterval({
    required this.mode,
    required this.anchorDate,
    required this.focusedDate,
    required this.visibleDays,
    required this.visibleMonths,
    required this.startAt,
    required this.endAt,
  });

  final AgendaViewMode mode;
  final DateTime anchorDate;
  final DateTime focusedDate;
  final List<DateTime> visibleDays;
  final List<DateTime> visibleMonths;
  final DateTime startAt;
  final DateTime endAt;

  int get dayCount => visibleDays.length;
  int get monthCount => visibleMonths.length;
  bool get isYear => mode == AgendaViewMode.year;
  bool get isMonth => mode == AgendaViewMode.month;
  bool get isDay => mode == AgendaViewMode.day;
}

@immutable
class AgendaViewportLayout {
  const AgendaViewportLayout({
    required this.mode,
    required this.viewportWidth,
    required this.yearColumns,
    required this.dayWidth,
    required this.slotHeight,
    required this.showExtendedDetails,
  });

  final AgendaViewMode mode;
  final double viewportWidth;
  final int yearColumns;
  final double dayWidth;
  final double slotHeight;
  final bool showExtendedDetails;
}

AgendaCalendarInterval buildAgendaInterval({
  required AgendaViewMode mode,
  required DateTime anchorDate,
  DateTime? focusedDate,
}) {
  final focus = normalizeAgendaDate(focusedDate ?? anchorDate);

  switch (mode) {
    case AgendaViewMode.year:
      final normalizedAnchor = normalizeAgendaYear(anchorDate);
      return AgendaCalendarInterval(
        mode: mode,
        anchorDate: normalizedAnchor,
        focusedDate: focus,
        visibleDays: const <DateTime>[],
        visibleMonths: List<DateTime>.generate(
          12,
          (index) => DateTime(normalizedAnchor.year, index + 1),
        ),
        startAt: normalizedAnchor,
        endAt: DateTime(normalizedAnchor.year + 1),
      );
    case AgendaViewMode.month:
      final normalizedAnchor = normalizeAgendaMonth(anchorDate);
      final firstDay = normalizedAnchor;
      final lastDay = DateTime(
        normalizedAnchor.year,
        normalizedAnchor.month + 1,
        0,
      );
      final gridStart = startOfAgendaWeek(firstDay);
      final gridEnd = endOfAgendaWeek(lastDay);
      final totalDays = gridEnd.difference(gridStart).inDays + 1;
      return AgendaCalendarInterval(
        mode: mode,
        anchorDate: normalizedAnchor,
        focusedDate: focus,
        visibleDays: List<DateTime>.generate(
          totalDays,
          (index) => gridStart.add(Duration(days: index)),
        ),
        visibleMonths: const <DateTime>[],
        startAt: firstDay,
        endAt: DateTime(normalizedAnchor.year, normalizedAnchor.month + 1),
      );
    case AgendaViewMode.day:
      final normalizedAnchor = normalizeAgendaDate(anchorDate);
      return AgendaCalendarInterval(
        mode: mode,
        anchorDate: normalizedAnchor,
        focusedDate: focus,
        visibleDays: <DateTime>[normalizedAnchor],
        visibleMonths: const <DateTime>[],
        startAt: normalizedAnchor,
        endAt: normalizedAnchor.add(const Duration(days: 1)),
      );
  }
}

AgendaViewportLayout buildAgendaViewportLayout({
  required double viewportWidth,
  required AgendaViewMode mode,
}) {
  final safeViewportWidth = viewportWidth.isFinite && viewportWidth > 0
      ? viewportWidth
      : agendaDefaultViewportWidth;
  final yearColumns = safeViewportWidth >= 1320
      ? 4
      : safeViewportWidth >= 900
      ? 3
      : safeViewportWidth >= 560
      ? 2
      : 1;
  final usableWidth = (safeViewportWidth - agendaTimeRailWidth - 10).clamp(
    220.0,
    double.infinity,
  );
  final dayWidth = mode == AgendaViewMode.day ? usableWidth.toDouble() : 0.0;

  return AgendaViewportLayout(
    mode: mode,
    viewportWidth: safeViewportWidth,
    yearColumns: yearColumns,
    dayWidth: dayWidth,
    slotHeight: agendaSlotHeight,
    showExtendedDetails: usableWidth >= 360,
  );
}

DateTime shiftAgendaFocus({
  required DateTime value,
  required AgendaViewMode mode,
  required int offset,
}) {
  final local = value.toLocal();
  return switch (mode) {
    AgendaViewMode.day => normalizeAgendaDate(
      local.add(Duration(days: offset)),
    ),
    AgendaViewMode.month => _addMonthsKeepingDay(local, offset),
    AgendaViewMode.year => _addYearsKeepingDay(local, offset),
  };
}

DateTime normalizeAgendaDate(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

DateTime normalizeAgendaMonth(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month);
}

DateTime normalizeAgendaYear(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year);
}

DateTime startOfAgendaWeek(DateTime value) {
  final normalized = normalizeAgendaDate(value);
  return normalized.subtract(Duration(days: normalized.weekday - 1));
}

DateTime endOfAgendaWeek(DateTime value) {
  final normalized = normalizeAgendaDate(value);
  return normalized.add(Duration(days: DateTime.daysPerWeek - normalized.weekday));
}

int agendaDaysInMonth(DateTime value) {
  return DateTime(value.year, value.month + 1, 0).day;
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

String formatAgendaMonthName(DateTime value) {
  return formatAgendaMonthYear(value).split(' ').first;
}

String formatAgendaFullDate(DateTime value) {
  const weekDays = <String>[
    'Segunda',
    'Terca',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sabado',
    'Domingo',
  ];
  final dayLabel = weekDays[value.weekday - 1];
  final monthYear = formatAgendaMonthYear(value);
  return '$dayLabel, ${value.day} de ${monthYear.split(' ').first} de ${value.year}';
}

String formatAgendaTime(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

DateTime _addMonthsKeepingDay(DateTime value, int offset) {
  final targetMonth = DateTime(value.year, value.month + offset);
  final maxDay = agendaDaysInMonth(targetMonth);
  return DateTime(
    targetMonth.year,
    targetMonth.month,
    value.day.clamp(1, maxDay),
  );
}

DateTime _addYearsKeepingDay(DateTime value, int offset) {
  final targetYear = DateTime(value.year + offset, value.month);
  final maxDay = agendaDaysInMonth(targetYear);
  return DateTime(
    targetYear.year,
    targetYear.month,
    value.day.clamp(1, maxDay),
  );
}
