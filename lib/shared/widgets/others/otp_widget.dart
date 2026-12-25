import 'package:flutter_animate/flutter_animate.dart';
import 'package:travel_project/features/auth/auth.dart';
import 'package:travel_project/core/utils/extension/duration_extension.dart';
import 'dart:math' as math;

//  Note: otpExpired (5 minutes)  -> This expire means OTP is no longer useable. so user must resend OTP.
//  isExpired (2 minutes) -> This expire means OTP still can be used under 5 munutes. or user can resend OTP.
class OTPWidget extends StatefulWidget {
  const OTPWidget({
    super.key,
    required this.animationController,
    required this.timeRamaining,
    this.focusNode,
    this.isExpired = false,
    this.onCompleted,
    this.onResendOTP,
    this.isLoading = false,
    this.isSuccess = false,
    this.showResponsedIcon = false,
    this.tooManyAttempts = false,
    this.wrongVerify = false,
    this.otpExpired = false,
    this.lastRequestAt,
  });
  final AnimationController animationController;
  final Duration timeRamaining;
  final bool isExpired;
  final FocusNode? focusNode;
  final void Function(String otpCode)? onCompleted;
  final void Function()? onResendOTP;
  final bool isLoading;
  final bool isSuccess;
  final bool showResponsedIcon;

  //  validator
  final bool tooManyAttempts;
  final bool wrongVerify;
  final bool otpExpired;
  final DateTime? lastRequestAt;

  @override
  State<OTPWidget> createState() => _OTPWidgetState();
}

class _OTPWidgetState extends State<OTPWidget> {
  late AnimationController _controller;

  final themeCtl = AppThemeController.find;

  // static const int count = 6;
  static const double pinputChildSize = 56;
  // static const double padH = 0;

  @override
  void initState() {
    super.initState();
    _controller = widget.animationController;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        Center(
          child: SizedBox(
            width: 400,
            height: 85,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // final double center = (constraints.maxWidth / 2) - 28;
                // final W = constraints.maxWidth;
                // const pl = padH, pr = padH;

                // final available = W - pl - pr;
                // final rawGap =
                //     (available - count * pinputChildSize) / (count - 1);
                // final gap = math.max(0.0, rawGap);

                // final lefts = List<double>.generate(
                //   count,
                //   (i) => pl + i * (pinputChildSize + gap),
                // );
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // SizedBox(
                    //   width: W,
                    //   height: 85,
                    //   child: Center(
                    //     child: Stack(
                    //       alignment: Alignment.center,
                    //       children: List.generate(6, (index) {
                    //         return AnimatedPositioned(
                    //           left: widget.isLoading ? center : lefts[index],
                    //           duration: Duration(milliseconds: 500),
                    //           curve: Curves.fastOutSlowIn,
                    //           child: AnimatedBuilder(
                    //             animation: _controller,
                    //             builder: (context, child) {
                    //               return CustomPaint(
                    //                 painter: PinPutChildPainter(
                    //                   progress: _controller.value,
                    //                   isCollapsed: widget.isLoading,
                    //                   context: context,
                    //                 ),
                    //                 child: Container(
                    //                   width: pinputChildSize,
                    //                   height: pinputChildSize,
                    //                   alignment: Alignment.center,
                    //                 ),
                    //               );
                    //             },
                    //           ),
                    //         );
                    //       }),
                    //     ),
                    //   ),
                    // ),
                    // // if (!widget.isLoading)
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return SizedBox(
                          width: constraints.maxWidth,
                          height: 85,
                          child: Pinput(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            focusNode: widget.focusNode,
                            length: 6,
                            validator: (v) => ValidatorUtil.otp(
                              v,
                              toManyAttempts: widget.tooManyAttempts,
                              wrongVerify: widget.wrongVerify,
                              otpExpired: widget.otpExpired,
                            ),
                            onCompleted: (otpCode) {
                              if (widget.onCompleted != null) {
                                widget.onCompleted!(otpCode);
                              }
                            },

                            errorPinTheme: PinTheme(
                              width: pinputChildSize,
                              height: pinputChildSize,
                              textStyle: AppTextStyle(
                                fontSize: 20,
                                color: AppColors.red,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.red,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            errorTextStyle: AppTextStyle(
                              fontSize: 13.5,
                              color: AppColors.red,
                            ),
                            focusedPinTheme: PinTheme(
                              width: pinputChildSize,
                              height: pinputChildSize,
                              textStyle: AppTextStyle(
                                fontSize: 20,
                                color: AppColors.black,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Theme.of(context).primaryColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            showCursor: false,
                            defaultPinTheme: PinTheme(
                              width: pinputChildSize,
                              height: pinputChildSize,
                              textStyle: AppTextStyle(
                                fontSize: 20,
                                // color: AppColors.black,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration:
                                  // !(widget.isLoading) && _controller.value == 0
                                  // ?
                                  BoxDecoration(
                                    color: Theme.brightnessOf(context) == .dark
                                        ? AppColors.primaryDark
                                        : AppColors.lightBlue,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color:
                                          Theme.brightnessOf(context) == .dark
                                          ? HexColor.fromHex(
                                              '#CDDFF3',
                                            ).withValues(alpha: 0.4)
                                          : Theme.of(context).primaryColor
                                                .withValues(alpha: 0.1),
                                      width: 1.5,
                                    ),
                                  ),
                              // : null,
                            ),
                          ),
                        );
                      },
                    ),
                    if (widget.showResponsedIcon)
                      Icon(
                          widget.isSuccess ? Icons.check : Icons.error_outline,
                          size: 45,
                          color: Theme.of(context).primaryColor,
                        ).animate(autoPlay: true)
                        ..shake(duration: Duration(milliseconds: 300)),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 30),
        GestureDetector(
          onTap: () async {
            if (widget.lastRequestAt != null) {
              bool isExpiredValidToken = DateUtil.isExpired(
                widget.lastRequestAt!,
                expiredIn: Duration(minutes: 5),
              );
              if (isExpiredValidToken) {
                widget.onResendOTP?.call();
                return;
              }
            }

            if (widget.isExpired) {
              final result = await ConfirmDialog(
                title: 'OTP may take a moment',
                description:
                    'Your OTP may take a little time to arrive. You can still use your current OTP within 5 minutes before it expires.',
                labelOkay: LocaleKeys.resendCode,
                labelCancel: LocaleKeys.cancel,
                onCancel: routeBack,
                onOkay: () {
                  routeBack(result: 1);
                },
              ).show();
              if (result != null) widget.onResendOTP?.call();
            }
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.isExpired
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              child: widget.isExpired
                  ? AppText(text: LocaleKeys.requestOTP, color: AppColors.white)
                  : AppRichText(
                      leftTextModel: RichTextModel(
                        label: LocaleKeys.resendCode,
                        color: Theme.of(context).primaryColor,
                        fontSize: 13,
                      ),
                      rightTextModel: RichTextModel(
                        label: widget.timeRamaining.formattedTime,
                        fontSize: 13,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class PinPutChildPainter extends CustomPainter {
  final double progress;
  final BuildContext context;
  PinPutChildPainter({
    required this.progress,
    this.isCollapsed = false,
    required this.context,
  });
  final bool isCollapsed;
  @override
  void paint(Canvas canvas, Size size) {
    final neon = Theme.of(context).primaryColor;
    final rect = Offset.zero & size;
    const radius = 8.0;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    if (progress > 0 || isCollapsed) {
      final gradient = SweepGradient(
        startAngle: 0.0,
        endAngle: math.pi * 2,
        transform: GradientRotation(progress * math.pi * 2),
        colors: [Colors.white, neon, Colors.white],
        stops: const [0.0, 0.5, 1.0],
      );

      final paint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      canvas.drawRRect(rrect, paint);
      if (progress < 1) {
        final glow = Paint()
          ..color = Theme.of(context).primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

        canvas.drawRRect(rrect, glow);
      }
    }
  }

  @override
  bool shouldRepaint(PinPutChildPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
