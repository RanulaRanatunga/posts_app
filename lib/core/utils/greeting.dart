

abstract final class Greeting {
  static const String morning = 'Good Morning!';
  static const String afternoon = 'Good Afternoon!';
  static const String evening = 'Good Evening!';

  static String forHour(int hour) {
    if (hour < 0 || hour > 23) return morning;
    if (hour < 12) return morning;
    if (hour < 17) return afternoon;
    return evening;
  }

  static String now([DateTime? clock]) => forHour((clock ?? DateTime.now()).hour);
}
