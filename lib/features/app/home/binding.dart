import 'package:get/get.dart';
import 'package:travel_project/features/app/home/view_models/list_moment_controller.dart';
import 'package:travel_project/features/app/home/view_models/list_place_controller.dart';

class ListPlaceBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListPlaceController>(() => ListPlaceController());
  }
}

class ListMomentBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListMomentController>(() => ListMomentController());
  }
}
