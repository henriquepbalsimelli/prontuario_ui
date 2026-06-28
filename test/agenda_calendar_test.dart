import 'package:flutter_test/flutter_test.dart';
import 'package:prontuario_ui/features/agenda/models/agenda_calendar.dart';

void main() {
  test('builds yearly interval for the full visible year', () {
    final interval = buildAgendaInterval(
      mode: AgendaViewMode.year,
      anchorDate: DateTime(2026, 6, 24, 14, 30),
    );

    expect(interval.mode, AgendaViewMode.year);
    expect(interval.anchorDate, DateTime(2026));
    expect(interval.visibleMonths, hasLength(12));
    expect(interval.visibleMonths.first, DateTime(2026, 1));
    expect(interval.visibleMonths.last, DateTime(2026, 12));
    expect(interval.startAt, DateTime(2026));
    expect(interval.endAt, DateTime(2027));
  });

  test('builds monthly interval with full week grid bounds', () {
    final interval = buildAgendaInterval(
      mode: AgendaViewMode.month,
      anchorDate: DateTime(2026, 6, 24, 9),
    );

    expect(interval.mode, AgendaViewMode.month);
    expect(interval.anchorDate, DateTime(2026, 6));
    expect(interval.startAt, DateTime(2026, 6, 1));
    expect(interval.endAt, DateTime(2026, 7, 1));
    expect(interval.visibleDays.first, DateTime(2026, 6, 1));
    expect(interval.visibleDays.last, DateTime(2026, 7, 5));
    expect(interval.dayCount, 35);
  });

  test('builds daily interval for one day only', () {
    final interval = buildAgendaInterval(
      mode: AgendaViewMode.day,
      anchorDate: DateTime(2026, 6, 24, 18, 45),
    );

    expect(interval.mode, AgendaViewMode.day);
    expect(interval.anchorDate, DateTime(2026, 6, 24));
    expect(interval.visibleDays, <DateTime>[DateTime(2026, 6, 24)]);
    expect(interval.startAt, DateTime(2026, 6, 24));
    expect(interval.endAt, DateTime(2026, 6, 25));
  });

  test('normalizes anchor dates according to current mode', () {
    expect(normalizeAgendaYear(DateTime(2026, 6, 24, 10)), DateTime(2026));
    expect(
      normalizeAgendaMonth(DateTime(2026, 6, 24, 10)),
      DateTime(2026, 6),
    );
    expect(
      normalizeAgendaDate(DateTime(2026, 6, 24, 10, 30)),
      DateTime(2026, 6, 24),
    );
  });

  test('shifts focus preserving mode semantics', () {
    expect(
      shiftAgendaFocus(
        value: DateTime(2026, 6, 24),
        mode: AgendaViewMode.day,
        offset: 1,
      ),
      DateTime(2026, 6, 25),
    );
    expect(
      shiftAgendaFocus(
        value: DateTime(2026, 1, 31),
        mode: AgendaViewMode.month,
        offset: 1,
      ),
      DateTime(2026, 2, 28),
    );
    expect(
      shiftAgendaFocus(
        value: DateTime(2024, 2, 29),
        mode: AgendaViewMode.year,
        offset: 1,
      ),
      DateTime(2025, 2, 28),
    );
  });
}
