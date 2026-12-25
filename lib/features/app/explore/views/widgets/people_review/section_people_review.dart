import '../../../explore.dart';

class SectionPeopleReview extends StatelessWidget {
  const SectionPeopleReview({
    super.key,
    required this.listIndividualReview,
    this.status = .init,
  });

  final List<IndividualReviewModel> listIndividualReview;
  final NetworkStatus status;

  @override
  Widget build(BuildContext context) {
    if (status.isSuccess && listIndividualReview.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: .start,
      children: [
        TitleWidget(
          title: 'People reviews 💬',
          onAllTap: () {
            GoRoutes(
              routeName: RouteName.viewAllPeopleReviewPlacesScreen,
            ).toNamed();
          },
        ),
        const Gap(10),
        switch (status) {
          .init || .loading => _loader(),
          .success =>
            listIndividualReview.isNotEmpty
                ? SingleChildScrollView(
                    scrollDirection: .horizontal,
                    child: Padding(
                      padding: const .symmetric(horizontal: 10),
                      child: Row(
                        spacing: 10,
                        children: List.generate(listIndividualReview.length, (
                          index,
                        ) {
                          return PeopleReviewPlaceCard(
                            individualReviewModel: listIndividualReview[index],
                          );
                        }),
                      ),
                    ),
                  )
                : SizedBox(
                    height: 348,
                    child: Center(child: AppText(text: 'No review')),
                  ),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }

  Widget _loader() => SingleChildScrollView(
    scrollDirection: .horizontal,
    child: Padding(
      padding: const .symmetric(horizontal: 10),
      child: Row(
        spacing: 10,
        children: List.generate(
          3,
          (_) => AppSkeletonLoading(width: 312, height: 348),
        ),
      ),
    ),
  );
}
