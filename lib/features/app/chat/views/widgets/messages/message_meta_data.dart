import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:travel_project/features/app/chat/chat.dart';
import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

class MessageMetadata extends StatelessWidget {
  const MessageMetadata({
    super.key,
    required this.time,
    required this.isMine,
    required this.isEdited,
    required this.sendingStatus,
    this.color,
  });

  final DateTime time;
  final bool isMine;
  final bool isEdited;
  final SendingStatus sendingStatus;
  final Color? color;

  String _formatTime(DateTime time) {
    // final controller = AppTranslationController.find;

    // if (controller.isENG) {
    //   return DateFormat('h:mm a', 'en_US').format(time);
    // }

    // final formattedTime = DateFormat('h:mm', 'km_KH').format(time);

    // final period = switch (time.hour) {
    //   < 12 => LocaleKeys.morning.tr,
    //   < 18 => LocaleKeys.afternoon.tr,
    //   < 21 => LocaleKeys.evening.tr,
    //   _ => LocaleKeys.night.tr,
    // };

    // return '$formattedTime $period';

    // dynamic based on the locale
    // return DateFormat.jm().format(time);
    return _timeFormatFor(Intl.getCurrentLocale()).format(time);
  }

  // Built for every bubble; parsing the pattern each build is wasted work.
  static final Map<String, DateFormat> _timeFormats = {};

  static DateFormat _timeFormatFor(String locale) =>
      _timeFormats.putIfAbsent(locale, () => DateFormat('hh:mm a'));

  @override
  Widget build(BuildContext context) {
    final Color sentColor =
        color ??
        Theme.of(
          context,
        ).textTheme.displayMedium?.color?.withValues(alpha: 0.4) ??
        AppColors.whiteF1.withValues(alpha: 0.4);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isEdited) ...[
          AppText(text: LocaleKeys.chatEdited, fontSize: 9, color: sentColor),
          const Gap(3),
        ],
        AppText(text: _formatTime(time), fontSize: 9, color: sentColor),
        const Gap(3),
        if (isMine)
          Icon(
            switch (sendingStatus) {
              SendingStatus.sending => Icons.schedule_rounded,
              SendingStatus.failed => Icons.error_outline_rounded,
              SendingStatus.delivered => Icons.done_rounded,
            },
            size: 14,
            color: sentColor,
          ),
      ],
    );
  }
}
