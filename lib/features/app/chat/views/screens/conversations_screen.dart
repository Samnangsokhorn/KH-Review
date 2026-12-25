import 'dart:async';
import '../../chat.dart';

class ConversationsScreen extends GetView<ConversationsController> {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldBackground = Theme.of(context).cardColor;

    return AppScaffold(
      backgroundColor: scaffoldBackground,
      appBar: ChatGradientAppBar(controller: controller, context: context),
      body: GetX<ConversationsController>(
        builder: (_) {
          final threads = controller.filteredThreads;
          final hasQuery = controller.searchQuery.value.isNotEmpty;

          if (hasQuery && threads.isEmpty) {
            return _EmptySearch(query: controller.searchQuery.value);
          }

          // Slivers keep conversation tiles lazy; a shrink-wrapped inner list
          // would build every tile up front.
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverList.list(
                children: [
                  const _ChatBackgroundPrecache(),
                  if (!hasQuery) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      child: Obx(
                        () => ChatNotificationTile(
                          onTap: controller.onNotificationTap,
                          notificationUnread:
                              controller.notificationUnread.value,
                        ),
                      ),
                    ),

                    Obx(
                      () => ChatPromotionCard(
                        selectedPage: controller.selectedPromotion.value,
                        onPageChanged: (value) =>
                            controller.selectedPromotion.value = value,
                      ),
                    ),
                  ],

                  const Gap(14),

                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        child: Row(
                          children: [
                            AppText(
                              text: LocaleKeys.conversation,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),

                            const Gap(6),

                            Container(
                              padding: const .symmetric(
                                horizontal: 9,
                                vertical: 1,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: .circular(999),
                              ),
                              child: AppText(
                                text: '3',
                                color: AppColors.white,
                                fontSize: 12,
                                fontWeight: .w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Gap(16),

                      Expanded(
                        child: GetX<ConversationsController>(
                          builder: (_) {
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: controller.isSearching.value
                                  ? Container(
                                      height: 46,
                                      padding: const .only(right: 16),
                                      child: TextField(
                                        controller: controller.searchController,
                                        focusNode: controller.searchFocusNode,
                                      ),
                                    )
                                  : Align(
                                      alignment: Alignment.centerRight,
                                      child: IconButton(
                                        onPressed: controller.toggleSearch,
                                        icon: const Icon(Icons.search_rounded),
                                      ),
                                    ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const Gap(6),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                sliver: SliverList.builder(
                  itemBuilder: (context, index) {
                    return ChatConversationTile(
                      thread: threads[index],
                      isRead: controller.readThreadIds.contains(
                        threads[index].id,
                      ),
                      onTap: () => controller.onConversationTap(threads[index]),
                    );
                  },
                  // separatorBuilder: (context, index) {
                  //   if (index != threads.length - 1) {
                  //     return Divider(
                  //       height: 1,
                  //       thickness: 1,
                  //       color: dividerColor,
                  //     );
                  //   } else {
                  //     return const SizedBox.shrink();
                  //   }
                  // },
                  itemCount: threads.length,
                ),
              ),
              const SliverToBoxAdapter(child: Gap(24)),
            ],
          );
        },
      ),
    );
  }
}

class _ChatBackgroundPrecache extends StatefulWidget {
  const _ChatBackgroundPrecache();

  @override
  State<_ChatBackgroundPrecache> createState() =>
      _ChatBackgroundPrecacheState();
}

class _ChatBackgroundPrecacheState extends State<_ChatBackgroundPrecache> {
  String? _cachedAsset;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final asset = Theme.of(context).brightness == Brightness.dark
        ? AssetImages.chatDarkBg
        : AssetImages.chatLightBg;
    if (_cachedAsset == asset) return;

    _cachedAsset = asset;
    unawaited(precacheImage(AssetImage(asset), context));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            const AppText(
              text: LocaleKeys.conversationCouldNotBeFound,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              enableResponsive: false,
            ),
            const SizedBox(height: 6),
            AppText(
              text: '${LocaleKeys.noResultsFor} “$query”',
              color: Theme.of(
                context,
              ).textTheme.displayMedium?.color?.withValues(alpha: 0.55),
              fontSize: 14,
              textAlign: TextAlign.center,
              enableResponsive: false,
            ),
          ],
        ),
      ),
    );
  }
}
