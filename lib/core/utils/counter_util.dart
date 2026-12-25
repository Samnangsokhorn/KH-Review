import 'package:travel_project/core/utils/helper.dart';

class CounterUtil {
  static String format(int count) {
    if (count < 1000) return count.toString();

    final units = ['K', 'M', 'B'];
    double value = count.toDouble();
    int unitIndex = -1;

    while (value >= 1000 && unitIndex < units.length - 1) {
      value /= 1000;
      unitIndex++;
    }

    String formatted = value % 1 == 0
        ? value.toInt().toString()
        : stringAsFixed(value, digit: 2);

    return '$formatted${units[unitIndex]}';
  }
}
