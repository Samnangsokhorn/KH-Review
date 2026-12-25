import 'package:get/get.dart';
import '../explore.dart';

class PeopleReviewController extends GetxController {
  static const int _pageSize = 10;

  final _exploreRepository = ExploreRepository();
  final _reviewRepository = ReviewRepository();

  late final PagingController<int, IndividualReviewModel> pagingController =
      PagingController<int, IndividualReviewModel>(
        getNextPageKey: (state) {
          final lastPage = state.pages?.lastOrNull;
          if (lastPage != null && lastPage.length < _pageSize) return null;
          return state.nextIntPageKey;
        },
        fetchPage: _fetchPage,
      );

  @override
  void onClose() {
    pagingController.dispose();
    super.onClose();
  }

  Future<void> refreshReviews() async => pagingController.refresh();

  Future<List<IndividualReviewModel>> _fetchPage(int page) async {
    final res = await _exploreRepository.getPeopleReviews(
      page: page,
      limit: _pageSize,
      provinceID: Get.find<ExploreController>(
        tag: AuthenticationService.instance.currentSessionTag,
      ).selectedProvince?.provinceId,
    );

    List<IndividualReviewModel> reviews = [];
    String? errorMessage;

    res.handle(
      onSuccess: (data) {
        final rawReviews = data['data']?['reviews'] as List<dynamic>?;
        reviews = (rawReviews ?? [])
            .map((e) => IndividualReviewModel.fromMap(e))
            .toList();
      },
      onFailed: (statusCode, data) {
        errorMessage = 'Failed to load reviews ($statusCode)';
      },
    );

    if (errorMessage != null) throw Exception(errorMessage);

    return reviews;
  }

  Future<void> toggleHelpful(
    String placeID,
    IndividualReviewModel individualReviewModel, {
    bool isHelpful = true,
  }) async {
    try {
      final tempIndividualReviewModel = individualReviewModel.copyWith(
        isHelpful: isHelpful,
        helpfulCount:
            (individualReviewModel.helpfulCount ?? 0) + (isHelpful ? 1 : -1),
      );

      replaceIndividualReview(tempIndividualReviewModel);

      final res = await _reviewRepository.helpfulReview(
        placeID: placeID,
        individualReviewID: checkNull(individualReviewModel.id),
        isHelpful: isHelpful,
      );

      res.handle(
        onSuccess: (data) {
          replaceIndividualReview(tempIndividualReviewModel);
        },
        onFailed: (statusCode, data) {
          replaceIndividualReview(
            individualReviewModel.copyWith(isHelpful: !isHelpful),
          );
        },
      );
    } catch (_) {
    } finally {}
  }

  void replaceIndividualReview(
    IndividualReviewModel individualReview, {
    int? fallbackIndex,
  }) {
    final state = pagingController.value;
    final oldPages = state.pages;

    if (oldPages == null) {
      return;
    }

    final updatedPages = oldPages.replaceById(
      updatedItem: individualReview,
      idOf: (r) => r.id,
      fallbackIndex: fallbackIndex,
    );

    if (updatedPages == null) {
      return;
    }

    pagingController.value = state.copyWith(pages: updatedPages);

    update();
  }
}
