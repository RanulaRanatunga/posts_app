import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/utils/greeting.dart';

void main() {
  group('Greeting.forHour', () {
    test('forHour_atMidnight_returnsMorning', () {
      expect(Greeting.forHour(0), Greeting.morning);
    });

    test('forHour_beforeNoon_returnsMorning', () {
      expect(Greeting.forHour(11), Greeting.morning);
    });

    test('forHour_atNoon_returnsAfternoon', () {
   
      expect(Greeting.forHour(12), Greeting.afternoon);
    });

    test('forHour_lateAfternoon_returnsAfternoon', () {
      expect(Greeting.forHour(16), Greeting.afternoon);
    });

    test('forHour_atFivePm_returnsEvening', () {
      expect(Greeting.forHour(17), Greeting.evening);
    });

    test('forHour_lateNight_returnsEvening', () {
      expect(Greeting.forHour(23), Greeting.evening);
    });

    test('forHour_withOutOfRangeValue_fallsBackToMorning', () {
      expect(Greeting.forHour(-1), Greeting.morning);
      expect(Greeting.forHour(24), Greeting.morning);
    });

    test('now_withInjectedClock_matchesForHour', () {
      final clock = DateTime(2026, 8, 17, 19, 30);
      expect(Greeting.now(clock), Greeting.evening);
    });
  });
}
