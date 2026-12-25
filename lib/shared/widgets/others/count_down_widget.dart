import 'dart:async';
import 'package:flutter/material.dart';

class CountDownWidget extends StatefulWidget {
  const CountDownWidget({
    super.key,
    required this.builder,
    this.expiredInTime = const Duration(seconds: 5),
    this.onExpired,
  });

  final Widget Function(Duration timeLeft) builder;
  final Duration expiredInTime;
  final VoidCallback? onExpired;

  @override
  State<CountDownWidget> createState() => _CountDownWidgetState();
}

class _CountDownWidgetState extends State<CountDownWidget> {
  late Timer timer;
  late Duration tempExpiredInTime;

  @override
  void initState() {
    startTimer();
    super.initState();
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void startTimer() {
    tempExpiredInTime = widget.expiredInTime;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (tempExpiredInTime.inSeconds > 0) {
        tempExpiredInTime = Duration(seconds: tempExpiredInTime.inSeconds - 1);
        setState(() {});
      } else {
        if (widget.onExpired != null) {
          widget.onExpired!();
        }
        t.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(tempExpiredInTime);
  }
}
