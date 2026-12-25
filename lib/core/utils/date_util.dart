import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:travel_project/core/locale/locale_key.dart';

mixin DateUtil {
  // Apr, 14 2024
  static String formatMDY(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat("MMM, dd yyyy").format(dateTime);
  }

  // 2024-11-27
  static String formatYMD(DateTime? dateTime) {
    if (dateTime == null) return '';
    return '${dateTime.year}-${dateTime.month}-${dateTime.day}';
  }

  static String formatAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s ${LocaleKeys.ago.tr}';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ${LocaleKeys.ago.tr}';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ${LocaleKeys.ago.tr}';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ${LocaleKeys.ago.tr}';
    }
    // else if (diff.inDays < 30) {
    //   return '${(diff.inDays / 7).floor()}w';
    // }
    else if (diff.inDays < 365) {
      return DateFormat('dd MMM').format(dateTime); //   02 Apr
    } else {
      return DateFormat('dd MMM yyyy').format(dateTime); //  02 Apr 2026
    }
  }

  static bool isExpired(
    DateTime createdAt, {
    Duration expiredIn = const Duration(minutes: 5),
  }) {
    final now = DateTime.now();
    final expiredAt = createdAt.add(expiredIn);

    return now.isAfter(expiredAt);
  }
}
