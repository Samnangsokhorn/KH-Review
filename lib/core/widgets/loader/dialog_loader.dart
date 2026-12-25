import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/loader/loading_with_logo.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class DialogLoader {
  DialogLoader._();

  static OverlayEntry? _overlayEntry;

  static bool get isShowing => _overlayEntry != null;

  static void show() {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: const [
            ModalBarrier(color: Colors.black54, dismissible: false),
            Center(
              child: Material(
                color: Colors.transparent,
                child: LoadingWithLogo(),
              ),
            ),
          ],
        );
      },
    );

    final navigatorState = Navigator.of(
      Get.overlayContext!,
      rootNavigator: false,
    );
    final overlayState = navigatorState.overlay!;

    overlayState.insert(_overlayEntry!);
  }

  static void hide() {
    if (isShowing) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
  }

  static void showProgress(Stream<double> percentage) {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            const ModalBarrier(color: Colors.black54, dismissible: false),
            Center(
              child: Material(
                color: Colors.transparent,
                child: StreamBuilder(
                  stream: percentage,
                  builder: (context, snapshot) {
                    final progress = snapshot.data ?? 0.0;
                    return SizedBox(
                      width: 100,
                      height: 100,
                      child: Center(
                        child: Column(
                          mainAxisSize: .min,
                          children: [
                            CircularProgressIndicator(
                              value: progress / 100,
                              color: AppColors.blueDarker,
                              strokeWidth: 1.8,
                              backgroundColor: AppColors.white,
                            ),
                            const SizedBox(height: 3),
                            AppText(
                              text: '${progress.floor()}%',
                              color: AppColors.white,
                              fontSize: 12,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    final navigatorState = Navigator.of(
      Get.overlayContext!,
      rootNavigator: false,
    );
    final overlayState = navigatorState.overlay!;

    overlayState.insert(_overlayEntry!);
  }
}
