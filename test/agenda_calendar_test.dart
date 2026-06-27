import 'package:flutter_test/flutter_test.dart';
import 'package:prontuario_ui/features/agenda/models/agenda_calendar.dart';

void main() {
  test('builds visible days and interval bounds correctly', () {
    final layout = buildAgendaViewportLayout(
      viewportWidth: 980,
      density: AgendaDensity.padrao,
    );
    final interval = buildAgendaInterval(
      anchorDate: DateTime(2026, 6, 24, 14, 30),
      layout: layout,
    );

    expect(interval.dayCount, 5);
    expect(interval.anchorDate, DateTime(2026, 6, 24));
    expect(interval.visibleDays, <DateTime>[
      DateTime(2026, 6, 24),
      DateTime(2026, 6, 25),
      DateTime(2026, 6, 26),
      DateTime(2026, 6, 27),
      DateTime(2026, 6, 28),
    ]);
    expect(interval.startAt, DateTime(2026, 6, 24));
    expect(interval.endAt, DateTime(2026, 6, 29));
  });

  test('moves forward backward and supports all slot boundaries', () {
    final layout = buildAgendaViewportLayout(
      viewportWidth: 660,
      density: AgendaDensity.padrao,
    );
    final interval = buildAgendaInterval(
      anchorDate: DateTime(2026, 6, 24),
      layout: layout,
    );

    expect(nextAgendaInterval(interval).anchorDate, DateTime(2026, 6, 27));
    expect(previousAgendaInterval(interval).anchorDate, DateTime(2026, 6, 21));

    final slots = agendaTimeSlots();
    expect(slots.first.hour, agendaStartHour);
    expect(slots.first.minute, 0);
    expect(slots.last.hour, 17);
    expect(slots.last.minute, 30);
    expect(slots, hasLength(20));
  });

  test('calculates more visible days in compact density than detailed', () {
    final compact = buildAgendaViewportLayout(
      viewportWidth: 980,
      density: AgendaDensity.compacta,
    );
    final standard = buildAgendaViewportLayout(
      viewportWidth: 980,
      density: AgendaDensity.padrao,
    );
    final detailed = buildAgendaViewportLayout(
      viewportWidth: 980,
      density: AgendaDensity.detalhada,
    );

    expect(compact.dayCount, greaterThan(standard.dayCount));
    expect(standard.dayCount, greaterThan(detailed.dayCount));
  });

  test('clamps visible day count to supported range', () {
    expect(
      calculateAgendaVisibleDayCount(
        viewportWidth: 240,
        density: AgendaDensity.detalhada,
      ),
      1,
    );
    expect(
      calculateAgendaVisibleDayCount(
        viewportWidth: 5000,
        density: AgendaDensity.compacta,
      ),
      14,
    );
  });

  test('calculates visible months and monthly interval correctly', () {
    final layout = buildAgendaViewportLayout(
      viewportWidth: 980,
      density: AgendaDensity.meses,
    );
    final interval = buildAgendaInterval(
      anchorDate: DateTime(2026, 6, 24),
      layout: layout,
    );

    expect(layout.monthCount, greaterThanOrEqualTo(4));
    expect(interval.isMonthly, isTrue);
    expect(interval.visibleMonths.first, DateTime(2026, 6));
    expect(interval.visibleMonths.length, layout.monthCount);
    expect(interval.startAt, DateTime(2026, 6));
    expect(interval.endAt, DateTime(2026, 6 + layout.monthCount));
  });
}
