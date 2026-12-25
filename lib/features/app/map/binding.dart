import 'package:get/get.dart';
import 'package:travel_project/features/app/map/view_models/map_search_controller.dart';

class MapSearchBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MapSearchController>(() => MapSearchController());
  }
}
