import 'package:get/get.dart';

class GoRoutes<T> {
  String routeName;
  dynamic arguments;
  bool preventDuplicates;

  GoRoutes({
    required this.routeName,
    this.arguments,
    this.preventDuplicates = true,
  });

  Future<T?>? toNamed() => Get.toNamed(
    routeName,
    arguments: arguments,
    preventDuplicates: preventDuplicates,
  );

  Future<T?>? offAllNamed() => Get.offAllNamed(routeName, arguments: arguments);
}

void routeBack({result}) => Get.back(result: result);
