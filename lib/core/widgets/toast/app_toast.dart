import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

enum ToastType { normal, warning, error }

mixin AppToast {
  static void show(String? msg, {ToastType type = .normal}) {
    try {
      Color bgColor;

      switch (type) {
        case .normal:
          bgColor = HexColor.fromHex('#250647');
          break;
        case .error:
          bgColor = AppColors.red;
          break;
        case .warning:
          bgColor = Colors.orange;
          break;
      }

      Fluttertoast.cancel();
      Fluttertoast.showToast(
        backgroundColor: bgColor,
        msg: checkNull(msg),
        timeInSecForIosWeb: 2,
      );
    } catch (_) {}
  }
}
