import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/core/widgets/loader/loading_with_logo.dart';

class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.offsetToArmed = 150,
    this.notificationPredicate,
    this.refreshTopPosition = 1,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final double offsetToArmed;
  final bool Function(ScrollNotification)? notificationPredicate;
  final double refreshTopPosition;

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      onRefresh: () async {
        await onRefresh.call();
      },
      offsetToArmed: offsetToArmed,
      notificationPredicate:
          notificationPredicate ??
          (notification) {
            return notification.metrics.axisDirection == .down ||
                notification.metrics.axisDirection == .up &&
                    notification.depth == 0;
          },
      durations: RefreshIndicatorDurations(
        finalizeDuration: Duration(milliseconds: 350),
      ),
      builder: (context, child, indicatorController) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Transform.translate(
              offset: Offset(0, 80.0 * indicatorController.value),
              child: child,
            ),
            Positioned(
              top: refreshTopPosition * indicatorController.value,
              height: 75 * indicatorController.value,
              width: AppSize.appWidth,
              child: AnimatedScale(
                duration: Duration(milliseconds: 100),
                scale: indicatorController.value,
                child: FittedBox(
                  child: LoadingWithLogo(
                    value: indicatorController.isLoading
                        ? null
                        : indicatorController.value.clamp(0.0, 1.0),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: child,
    );
  }
}
