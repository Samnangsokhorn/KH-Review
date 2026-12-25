import 'package:get/get.dart';
import 'package:travel_project/features/app/explore/view_models/explore_controller.dart';
import 'package:travel_project/features/app/explore/view_models/people_review_controller.dart';
import 'package:travel_project/features/app/explore/view_models/trending_places_controller.dart';

class ExploreBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<ExploreController>(ExploreController());
  }
}

class PeopleReviewBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PeopleReviewController>(() => PeopleReviewController());
  }
}

class TrendingPlacesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TrendingPlacesController>(() => TrendingPlacesController());
  }
}
