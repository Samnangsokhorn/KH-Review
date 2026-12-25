import 'package:get/get.dart';
import 'package:travel_project/features/review/models/individual_review_model.dart';
import 'package:travel_project/core/utils/helper.dart';

class IndividualReviewStoreService extends GetxService {
  static IndividualReviewStoreService get instance =>
      Get.find<IndividualReviewStoreService>();

  final Map<String, IndividualReviewModel> _individualReviews =
      <String, IndividualReviewModel>{}.obs;

  IndividualReviewModel get(String individualReviewId) {
    return _individualReviews[individualReviewId] ?? IndividualReviewModel();
  }

  void set(IndividualReviewModel individualReviewModel) {
    final individualReviewId = checkNull(individualReviewModel.id);
    _individualReviews[individualReviewId] = individualReviewModel;
  }

  void remove(String individualReviewId) {
    _individualReviews.remove(individualReviewId);
  }

  void clear() {
    _individualReviews.clear();
  }
}
