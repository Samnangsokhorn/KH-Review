import '../chat.dart';

class ConversationsController extends GetxController {
  final searchController = TextEditingController();
  final searchFocusNode = FocusNode();

  final isSearching = false.obs;
  final searchQuery = ''.obs;
  final selectedPromotion = 0.obs;
  final notificationUnread = 1.obs;
  final readThreadIds = <String>{}.obs;

  final List<ChatThread> threads = [
    ChatThread(
      id: MockChatData.mekongHotel.id,
      name: MockChatData.mekongHotel.profile.name,
      avatarUrl: MockChatData.mekongHotel.profile.imageUrl!,
      message: 'សួស្តី',
      time: '1:10 PM',
      initials: 'GM',
      avatarColors: [Color(0xFF3978C7), Color(0xFF7BC7D8)],
      unreadCount: 1,
      isOnline: true,
      icon: Icons.hotel_rounded,
    ),
    ChatThread(
      id: MockChatData.bestCoffee.id,
      name: MockChatData.bestCoffee.profile.name,
      avatarUrl: MockChatData.bestCoffee.profile.imageUrl!,
      message: 'Hello bong',
      time: '1:10 PM',
      initials: 'BC',
      avatarColors: [Color(0xFF47372E), Color(0xFFC48A51)],
      isLastMessageMine: true,
      isLastMessageSeen: true,
      icon: Icons.local_cafe_rounded,
    ),
  ];

  List<ChatThread> get filteredThreads {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return threads;
    return threads.where((thread) {
      return thread.name.toLowerCase().contains(query) ||
          thread.message.toLowerCase().contains(query);
    }).toList();
  }

  int get totalUnread {
    final conversationUnread = threads.fold<int>(
      0,
      (total, thread) =>
          total + (readThreadIds.contains(thread.id) ? 0 : thread.unreadCount),
    );
    return 17 + notificationUnread.value + conversationUnread;
  }

  @override
  void onInit() {
    super.onInit();
    searchFocusNode.addListener(handleSearchFocusChange);
  }

  void handleSearchFocusChange() {
    if (!searchFocusNode.hasFocus) {
      if (searchQuery.value.isEmpty) {
        isSearching.value = false;
      }
    }
  }

  void toggleSearch() {
    isSearching.toggle();
    if (!isSearching.value) clearSearch();
    searchFocusNode.requestFocus();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  void onNotificationTap() {
    notificationUnread.value = 0;
    Get.snackbar(
      'សារជូនដំណឹង',
      'អ្នកបានអានសារជូនដំណឹងទាំងអស់ហើយ',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  void onConversationTap(ChatThread thread) {
    GoRoutes(
      routeName: RouteName.chatScreen,
      arguments: MockChatData.conversationForThread(thread.id),
    ).toNamed();
  }

  @override
  void onClose() {
    searchController.dispose();

    searchFocusNode.removeListener(handleSearchFocusChange);
    searchFocusNode.dispose();
    super.onClose();
  }
}
