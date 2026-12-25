import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import '../../account.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.isWithBack = false});
  final bool isWithBack;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late AccountController controller;
  late String tag;

  @override
  void initState() {
    tag = TagUtil.create('my-account-$appSessionTag');
    controller = Get.put(AccountController(), tag: tag);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: .topCenter,
      children: [
        AppScaffold(
          appBar: TopGradientAppBar(
            tag: tag,
            context: context,
            isWithBack: widget.isWithBack,
          ),
          body: GetBuilder<AccountController>(
            tag: tag,
            builder: (ctl) {
              if (ctl.isLoadingUserInfo) return _buildLoading();
              return AppRefreshIndicator(
                onRefresh: () async => await controller.refreshUserProfile(tag),
                child: ExtendedNestedScrollView(
                  onlyOneScrollInBody: true,
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: MyProfileInfoWidget(accountCtl: ctl),
                      ),
                      SliverOverlapAbsorber(
                        handle:
                            ExtendedNestedScrollView.sliverOverlapAbsorberHandleFor(
                              context,
                            ),
                        sliver: Obx(
                          () => StickyTabBar(
                            listTab: controller.listTab,
                            currentIdx: controller.currentIdx.value,
                            tabController: controller.tabController,
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: controller.tabController,
                    children: [
                      MomentTabView(
                        storageKey: 'post_tab_view_$tag',
                        tag: tag,
                        tab: 'post',
                        userModel: controller.userModel ?? UserModel(),
                        isWithDesc: false,
                        showPostBttn: controller.isSettingAllowToPostAny,
                      ),
                      ReviewTabView(
                        storageKey: 'user_review_tab_view_$tag',
                        tag: tag,
                        userModel: controller.userModel ?? UserModel(),
                      ),
                      MomentTabView(
                        storageKey: 'repost_tab_view_$tag',
                        tag: tag,
                        tab: 'repost',
                        userModel: controller.userModel ?? UserModel(),
                        isWithDesc: false,
                        emptyWidget: _emptyWidget(
                          icon: AssetSVG.repost,
                          label: LocaleKeys.thereAreNotYetAnyRepost,
                        ),
                      ),
                      SavedTabView(tag: tag, controller: controller),
                      MomentTabView(
                        storageKey: 'like_tab_view_$tag',
                        tab: 'like',
                        tag: tag,
                        userModel: controller.userModel ?? UserModel(),
                        isWithDesc: false,
                        emptyWidget: _emptyWidget(
                          icon: AssetSVG.heart,
                          label: LocaleKeys.thereAreNotYetAnyLike,
                        ),
                      ),
                      // Center(child: TextWidget(text: 'Check in')),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        GetBuilder<AccountController>(
          tag: tag,
          init: controller,
          builder: (con) {
            return AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: con.showToolTip
                  ? Padding(
                          key: ValueKey('account-show-tool-tip'),
                          padding: .only(
                            top: MediaQuery.viewPaddingOf(context).top + 40,
                          ),
                          child: _AccountToolTip(
                            onClose: () {
                              con.showToolTip = false;
                            },
                          ),
                        )
                        .animate(
                          delay: Duration(milliseconds: 1000),
                          effects: [
                            Effect(
                              curve: Curves.fastOutSlowIn,
                              duration: Duration(milliseconds: 600),
                            ),
                          ],
                        )
                        .slideY(begin: -3, end: 0)
                  : const SizedBox.shrink(
                      key: ValueKey('account-hide-tool-tip'),
                    ),
            );
          },
        ),
      ],
    );
  }

  Widget _emptyWidget({required String icon, required String label}) => Column(
    children: [
      const SizedBox(height: 90),
      SvgWidget(
        svg: icon,
        width: 30,
        height: 30,
        color: HexColor.fromHex('#94AAC2'),
      ),
      const SizedBox(height: 10),
      AppText(text: label, color: AppColors.whiteDarker, fontSize: 12.5),
    ],
  );

  Widget _buildLoading() => Padding(
    padding: const .all(10.0),
    child: Column(
      children: [
        Row(
          children: const [
            AppSquircleClipper(
              child: AppSkeletonLoading(width: 100, height: 100),
            ),
            Gap(10),
            Column(
              crossAxisAlignment: .start,
              children: [
                AppSkeletonLoading(width: 150, height: 20),
                Gap(10),
                AppSkeletonLoading(width: 100, height: 20),
              ],
            ),
          ],
        ),
        Gap(10),
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Row(
            spacing: 10,
            children: List.generate(
              4,
              (idx) => AppSkeletonLoading(width: 150, height: 65),
            ),
          ),
        ),
      ],
    ),
  );
}

class _AccountToolTip extends StatelessWidget {
  const _AccountToolTip({this.onClose});

  final VoidCallback? onClose;

  static const Color _closeBg = Color(0xFFB9B9BE);

  @override
  Widget build(BuildContext context) {
    final scaffold = Theme.of(context).scaffoldBackgroundColor;
    final cardShadow =
        Theme.of(context).cardTheme.shadowColor ?? AppColors.black;
    return Padding(
      padding: const .only(right: 10, top: 2, left: 10),
      child: Stack(
        alignment: .topCenter,
        children: [
          Container(
            margin: const .only(top: 8),
            padding: const .fromLTRB(20, 12, 10, 12),
            decoration: BoxDecoration(
              color: scaffold,
              borderRadius: .circular(10),
              boxShadow: [
                BoxShadow(
                  color: cardShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Flexible(
                  child: AppText(
                    text: 'Manage your business here.',
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: .w400,
                    enableResponsive: false,
                  ),
                ),
                const SizedBox(height: 20, child: VerticalDivider()),
                GestureDetector(
                  onTap: () {
                    onClose?.call();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 22,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: _closeBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 15, color: scaffold),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 8,
            width: 16,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: cardShadow,
                  blurRadius: 14,
                  spreadRadius: 5,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 8,
            width: 16,
            child: CustomPaint(
              size: const Size(16, 8),
              painter: _ArrowPainter(Theme.of(context).scaffoldBackgroundColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, 0)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) => old.color != color;
}
