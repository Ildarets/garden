import 'package:flutter_test/flutter_test.dart';
import 'package:urozhay/features/calendar/application/lunar_calendar_service.dart';
import 'package:urozhay/features/calendar/domain/lunar_day_info.dart';

void main() {
  const LunarCalendarService service = LunarCalendarService();

  test('возвращает новолуние для опорной даты', () {
    final LunarDayInfo result = service.forDate(
      DateTime.utc(2000, 1, 6, 18, 14),
    );

    expect(result.phase, LunarPhase.newMoon);
    expect(result.ageDays, closeTo(0, 0.001));
    expect(result.illumination, closeTo(0, 0.001));
    expect(result.isWaxing, isTrue);
  });

  test('возвращает первую четверть примерно через семь суток', () {
    final LunarDayInfo result = service.forDate(DateTime.utc(2000, 1, 14, 3));

    expect(result.phase, LunarPhase.firstQuarter);
    expect(result.illumination, closeTo(0.5, 0.08));
    expect(result.fertilizerRecommendation, contains('азотной'));
  });

  test('корректно работает с датой до опорного новолуния', () {
    final LunarDayInfo result = service.forDate(DateTime.utc(1999, 12, 1));

    expect(result.ageDays, greaterThanOrEqualTo(0));
    expect(result.ageDays, lessThan(29.531));
    expect(result.illumination, inInclusiveRange(0, 1));
  });
}
