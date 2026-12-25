import 'package:travel_project/core/utils/extension/string_extension.dart';

extension DurationExtension on Duration {
  //  format 01:23:20
  String get formattedTime {
    int sec = inSeconds % 60;
    int min = (inSeconds / 60).floor();
    return "${min.toString().appendZeroPrefix}:${sec.toString().appendZeroPrefix}";
  }
}
