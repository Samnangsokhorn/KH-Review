import 'package:get/get.dart';
import 'package:travel_project/features/app/base/view_models/base_controller.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/services/authentication_service.dart';

class BaseBinding implements Bindings {
  @override
  void dependencies() {
    final auth = Get.find<AuthenticationService>();
    Get.put(BaseController(), tag: auth.currentSessionTag);
    Get.put(HomeController(), tag: auth.currentSessionTag);
    Get.lazyPut(() => MlMapController(), tag: auth.currentSessionTag);
  }
}
