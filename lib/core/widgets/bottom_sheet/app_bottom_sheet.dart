import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class AppBottomSheet<T> {
  final Widget? child;
  final VoidCallback? onShow;
  final VoidCallback? onClose;
  final bool isScrollable;
  final double? maxTopMargin;

  const AppBottomSheet({
    this.child,
    this.onShow,
    this.onClose,
    this.isScrollable = true,
    this.maxTopMargin,
  });

  Future<T?> show() async {
    onShow?.call();

    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: isScrollable,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,

      elevation: 0,
      builder: (context) {
        final theme = Theme.of(context); // live, rebuilds on theme change

        return Container(
          decoration: BoxDecoration(
            color:
                theme.bottomSheetTheme.backgroundColor ??
                theme.colorScheme.surface,
            borderRadius: bottomSheetRadius,
          ),
          margin: .only(top: maxTopMargin ?? AppSize.st),
          child: GestureDetector(
            onTap: dismissKeyboard,
            child: Padding(
              padding: const .all(8),
              child: SafeArea(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 55,
                        height: 4,
                        margin: const .only(bottom: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(27),
                          color: AppColors.whiteDarker.withValues(alpha: 0.25),
                        ),
                      ),
                      if (child != null) child!,
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(() => onClose?.call());
  }
}
