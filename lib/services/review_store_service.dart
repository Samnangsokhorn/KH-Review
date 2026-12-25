import 'package:get/get.dart';
import 'package:travel_project/features/review/models/review_model.dart';

class ReviewStoreService extends GetxService {
  static ReviewStoreService get instance => Get.find<ReviewStoreService>();

  final Map<String, ReviewModel> _reviews = <String, ReviewModel>{}.obs;

  ReviewModel get(String placeId) {
    return _reviews[placeId] ?? ReviewModel();
  }

  void set(String placeId, ReviewModel review) {
    _reviews[placeId] = review;
  }

  void remove(String placeId) {
    _reviews.remove(placeId);
  }

  void clear() {
    _reviews.clear();
  }
}
