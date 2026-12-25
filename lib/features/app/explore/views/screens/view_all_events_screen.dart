import '../../explore.dart';

class ViewAllEventsScreen extends StatelessWidget {
  ViewAllEventsScreen({super.key});

  final _events = [
    'https://www.travelandtourworld.com/wp-content/uploads/2026/03/K-Pop.jpg',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQDPK80aD9nptfg-lOS-gfpkLLVR7t7luBL48W-QaNHvgYl2cZ4tvwikVY&s=10',
    'https://suntourspp.wordpress.com/wp-content/uploads/2017/01/koh-pich-photo1.jpg',
    'https://img.harbor-property.com/bkcontent/2023/10/10/144800002.jpeg',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcROzwctX_rIm1TFEyCMB0l3EWiEuAfbkA85EwEG-Lg5rjMXem81ci583VOM&s=10',
    'https://www.khmertimeskh.com/wp-content/uploads/2025/04/Koh-Pich-Cambodia-CBD.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppAppBar(
        title: AppBarTitleText(title: 'Events'),
        isBlur: true,
        centerTitle: false,
      ),
      body: ListView.separated(
        padding: .only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 10,
          bottom: MediaQuery.of(context).padding.bottom + 10,
          left: 10,
          right: 10,
        ),
        separatorBuilder: (context, index) => const Gap(10),
        itemCount: _events.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              GoRoutes(routeName: RouteName.eventDetailScreen).toNamed();
            },
            child: AspectRatio(
              aspectRatio: 3 / 1.5,
              child: CustomCachedImage(radius: 14, image: _events[index]),
            ),
          );
        },
      ),
    );
  }
}
