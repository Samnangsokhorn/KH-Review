import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class UsernameSuggestionWidget extends StatelessWidget {
  const UsernameSuggestionWidget({
    super.key,
    this.listUserNameSuggestion,
    this.index = 1000,
    this.onSelectedUsername,
    this.showListUsername = false,
  });

  final List<String>? listUserNameSuggestion;
  final bool showListUsername;
  final int index;
  final Function(int)? onSelectedUsername;

  @override
  Widget build(BuildContext context) {
    if (!showListUsername || listUserNameSuggestion == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: .infinity,
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          const SizedBox(height: 2),
          Flexible(
            child: AppText(
              text: checkNull(
                listUserNameSuggestion != null || listUserNameSuggestion != []
                    ? LocaleKeys.usernameAlreadyTaken
                    : null,
              ),
              fontSize: 10,
              // color: AppColors.whiteDarker,
              color: AppColors.red,
              enableElipsis: false,
              maxLine: 2,
              textAlign: .start,
            ),
          ),
          const SizedBox(height: 10),
          const AppText(
            text: LocaleKeys.usernameSuggestion,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 10),
          _buildUsernameWidget(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildUsernameWidget() => Wrap(
    runSpacing: 8,
    spacing: 8,
    children: [
      for (int i = 0; i < listUserNameSuggestion!.length; i++)
        GestureDetector(
          onTap: () {
            if (onSelectedUsername != null) onSelectedUsername!(i);
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: i == index ? AppColors.white : AppColors.lightBlue,
              borderRadius: .circular(69),
            ),
            child: Padding(
              padding: const .symmetric(vertical: 6, horizontal: 13),
              child: AppText(
                text: checkNull(listUserNameSuggestion?[i]),
                fontSize: 11,
                color: i == index ? AppColors.blueDarker : AppColors.black,
              ),
            ),
          ),
        ),
    ],
  );
}
