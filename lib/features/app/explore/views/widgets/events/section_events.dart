import '../../../explore.dart';

class SectionEvents extends StatefulWidget {
  const SectionEvents({super.key});

  @override
  State<SectionEvents> createState() => _SectionEventsState();
}

class _SectionEventsState extends State<SectionEvents> {
  final pageController = PageController(viewportFraction: 0.93);

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
  }

  final _envents = [
    'https://www.travelandtourworld.com/wp-content/uploads/2026/03/K-Pop.jpg',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQDPK80aD9nptfg-lOS-gfpkLLVR7t7luBL48W-QaNHvgYl2cZ4tvwikVY&s=10',
    'https://suntourspp.wordpress.com/wp-content/uploads/2017/01/koh-pich-photo1.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TitleWidget(
          title: 'Events 📅',
          onAllTap: () {
            GoRoutes(routeName: RouteName.viewAllEventsScreen).toNamed();
          },
        ),
        const Gap(10),
        AspectRatio(
          aspectRatio: 3 / 1.5,
          child: PageView.builder(
            controller: pageController,
            itemCount: _envents.length,
            padEnds: false,
            itemBuilder: (context, index) {
              bool isLast = index == 3;
              return GestureDetector(
                onTap: () {
                  GoRoutes(routeName: RouteName.eventDetailScreen).toNamed();
                },
                child: Padding(
                  padding: .only(left: 10, right: isLast ? 10 : 0),
                  child: CustomCachedImage(
                    width: .infinity,
                    radius: 14,
                    image: _envents[index],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
