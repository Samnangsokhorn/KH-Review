import '../../base.dart';

class BaseNavigationBar extends StatelessWidget {
  const BaseNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationBarHeight =
        kToolbarHeight + MediaQuery.of(context).viewPadding.bottom + 15;
    return GetBuilder<BaseController>(
      tag: appSessionTag,
      builder: (con) {
        return SizedBox(
          height: navigationBarHeight + (con.isAuthenticated ? 0 : 80),
          child: Stack(
            alignment: .bottomCenter,
            children: [
              if (!con.isAuthenticated)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 120,
                  child: _buildNotAuthenticatedBar(context),
                ),
              Stack(
                alignment: .topCenter,
                children: [
                  CustomPaint(
                    size: Size(double.infinity, navigationBarHeight),
                    painter: _BottomNavCurvePainter(
                      color: Theme.of(
                        context,
                      ).bottomNavigationBarTheme.backgroundColor,
                    ),
                  ),
                  Container(
                    height: navigationBarHeight,
                    padding: .only(
                      bottom: MediaQuery.of(context).viewPadding.bottom,
                    ),
                    child: Column(
                      children: [
                        TabBar(
                          indicatorPadding: .zero,
                          labelPadding: .zero,
                          padding: .zero,
                          labelStyle: AppTextStyle(
                            fontSize: 10,
                            fontWeight: .w600,
                            color: Theme.of(context).primaryColor,
                          ),
                          onTap: con.animateToTab,
                          controller: con.tabController,
                          indicator: const BoxDecoration(),
                          tabs: List.generate(con.listBaseMenu.length, (idx) {
                            if (idx == 2) {
                              return Tab(child: const SizedBox.shrink());
                            }
                            bool isSVG = con.listBaseMenu[idx].icon.contains(
                              '.svg',
                            );
                            final paddings = [
                              EdgeInsets.only(bottom: 10),
                              EdgeInsets.only(bottom: 8, top: 5),
                              EdgeInsets.only(bottom: 10),
                              EdgeInsets.only(left: 8, bottom: 7),
                              EdgeInsets.only(top: 9, bottom: 8),
                            ];
                            return _childBuilder(
                              context: context,
                              label: con.listBaseMenu[idx].label,
                              isSelected: idx == con.currentIndex,
                              icon: Container(
                                width: 48,
                                height: 45,
                                padding: paddings[idx],
                                child: isSVG
                                    ? Padding(
                                        padding: const .all(1.0),
                                        child: SvgWidget(
                                          svg: idx == con.currentIndex
                                              ? AssetSVG.testSave2
                                              : AssetSVG.testSave1,
                                          color: idx == con.currentIndex
                                              ? AppColors.primary
                                              : null,
                                        ),
                                      )
                                    : Lottie.asset(
                                        con.listBaseMenu[idx].icon,
                                        controller:
                                            con.listAnimationController[idx],
                                        repeat: false,
                                        onLoaded: (composition) {
                                          con
                                                  .listAnimationController[idx]
                                                  .duration =
                                              composition.duration;
                                        },
                                      ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    child: GestureDetector(
                      onTap: () {
                        con.animateToTab(2);
                      },
                      child: Container(
                        width: 58,
                        height: 58,
                        alignment: .topCenter,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).bottomNavigationBarTheme.backgroundColor,
                          borderRadius: .vertical(top: .circular(30)),
                        ),
                        child: Lottie.asset(
                          con.listBaseMenu[2].icon,
                          controller: con.listAnimationController[2],
                          repeat: false,
                          onLoaded: (composition) {
                            con.listAnimationController[2].duration =
                                composition.duration;
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Tab _childBuilder({
    required Widget icon,
    required String label,
    bool isSelected = false,
    required BuildContext context,
  }) {
    return Tab(
      height: 68,
      child: SizedBox(
        height: 68,
        child: Stack(
          alignment: .center,
          children: [
            icon,
            Positioned(
              bottom: 0,
              child: AppText(
                text: label.tr,
                fontSize: 11.7,
                enableResponsive: false,
                fontWeight: .w500,
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Theme.brightnessOf(context) == .dark
                    ? AppColors.white
                    : AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotAuthenticatedBar(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Padding(
          padding: const .only(top: 30),
          child: ClipRect(
            child: BackdropFilter(
              filter: .blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: .only(top: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .bottomNavigationBarTheme
                      .backgroundColor
                      ?.withValues(alpha: 0.6),
                  border: .all(
                    width: 1,
                    color:
                        Theme.of(
                          context,
                        ).bottomNavigationBarTheme.backgroundColor ??
                        AppColors.white,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: .start,
                  children: [
                    Gap(100),
                    Expanded(
                      child: AppText(
                        text: 'សូមចូលប្រើ\nឬចុះឈ្មោះក្នុងកម្មវិធីរបស់យើង!',
                        fontSize: 11.5,
                        fontWeight: .w500,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        GoRoutes(
                          routeName: RouteName.loginRegisterScreen,
                        ).toNamed();
                      },
                      child: Container(
                        margin: .only(top: 10, right: 10),
                        padding: .symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.blueDarker,
                          borderRadius: .circular(30),
                        ),
                        child: AppText(
                          text: LocaleKeys.logIn,
                          color: AppColors.white,
                          fontSize: 13,
                          enableResponsive: false,
                          fontWeight: .w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: 10,
        top: 2.5,
        child: Image.asset(AssetImages.notAuthenticated, width: 90),
      ),
    ],
  );
}

class _BottomNavCurvePainter extends CustomPainter {
  final Color? color;
  _BottomNavCurvePainter({this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color ?? Colors.white
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final path = Path();

    final w = size.width;
    final h = size.height;

    final centerX = w / 2;

    // Curve settings
    const bumpWidth = 58.0;
    const bumpHeight = 16.5;

    final leftCurveStart = centerX - bumpWidth / 2;
    final rightCurveEnd = centerX + bumpWidth / 2;

    path.moveTo(0, bumpHeight);

    // Left flat section
    path.lineTo(leftCurveStart - 18, bumpHeight);

    // Smooth rise into center bump
    path.cubicTo(leftCurveStart - 6, bumpHeight, leftCurveStart, 0, centerX, 0);

    // Smooth fall out of center bump
    path.cubicTo(
      rightCurveEnd,
      0,
      rightCurveEnd + 6,
      bumpHeight,
      rightCurveEnd + 18,
      bumpHeight,
    );

    // Right flat section
    path.lineTo(w, bumpHeight);
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
