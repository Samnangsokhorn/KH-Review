import 'package:fluttertoast/fluttertoast.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

//  this toast is used with server response  (data)
//  {
//    "msg" : ....
//  }

mixin FailedRequestToast {
  static void show(Map<String, dynamic> data, {bool isError = false}) {
    String? errorMessage = data['msg'] ?? data['message'];
    if (errorMessage != null) {
      try {
        Fluttertoast.cancel();
        Fluttertoast.showToast(
          backgroundColor: isError
              ? AppColors.red
              : HexColor.fromHex('#250647'),
          msg: checkNull(errorMessage),
          timeInSecForIosWeb: 2,
        );
      } catch (_) {}
    }
  }
}
