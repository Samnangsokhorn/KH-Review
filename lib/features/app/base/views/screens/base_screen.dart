import 'package:visibility_detector/visibility_detector.dart';
import '../../base.dart';

class BaseScreen extends StatelessWidget {
  const BaseScreen({super.key});

  BaseController get con => Get.find<BaseController>(tag: appSessionTag);

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('base-screen'),
      onVisibilityChanged: (info) {
        con.showClaimRequestForegroundNotification =
            info.visibleFraction == 0.0;
      },
      child: AppScaffold(
        resizeToAvoidBottomInset: false,
        extendBody: true,
        body: GetBuilder<BaseController>(
          tag: appSessionTag,
          builder: (con) {
            return LazyIndexedStack(
              index: con.currentIndex,
              children: [
                (_) => const HomeScreen(),
                (_) => const ExploreScreen(),
                (_) => const MlMapScreen(),
                (_) => const ConversationsScreen(),
                (_) => const AccountScreen(),
              ],
            );
          },
        ),
        bottomNavigationBar: GetX<BaseController>(
          tag: appSessionTag,
          builder: (c) {
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(
                end: c.showNavigationBar.value
                    ? 0
                    : MediaQuery.of(context).viewPadding.bottom +
                          (kBottomNavigationBarHeight * 2),
              ),
              duration: const Duration(milliseconds: 300),
              curve: Curves.fastOutSlowIn,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, value),
                  child: child,
                );
              },
              child: BaseNavigationBar(),
            );
          },
        ),
      ),
    );
  }
}

class LazyIndexedStack extends StatefulWidget {
  const LazyIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<WidgetBuilder> children;

  @override
  State<LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<LazyIndexedStack> {
  late final Set<int> _loadedIndexes;

  @override
  void initState() {
    super.initState();

    _loadedIndexes = {widget.index};
  }

  @override
  void didUpdateWidget(covariant LazyIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);

    _loadedIndexes.add(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.index,
      children: List.generate(widget.children.length, (index) {
        if (!_loadedIndexes.contains(index)) {
          return const SizedBox.shrink();
        }

        return KeyedSubtree(
          key: ValueKey(index),
          child: widget.children[index](context),
        );
      }),
    );
  }
}
