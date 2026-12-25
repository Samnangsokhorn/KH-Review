import '../map.dart';

class MapSearchController extends GetxController {
  final searchController = TextEditingController();
  RxBool hasText = false.obs;
  List<String> terms = [];
  @override
  void onInit() {
    searchController.addListener(
      () => hasText(searchController.text.isNotEmpty),
    );
    super.onInit();
  }

  void onChanged() {
    terms.clear();
    terms.add(searchController.text);
    update();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
