import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/keyboard_inset_builder.dart';

void main() {
  testWidgets('keyboard inset changes do not rebuild the expensive child', (
    tester,
  ) async {
    var childBuilds = 0;
    final child = _BuildCounter(onBuild: () => childBuilds++);

    Widget appWithInset(double bottomInset) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            viewInsets: EdgeInsets.only(bottom: bottomInset),
          ),
          child: KeyboardInsetBuilder(
            child: child,
            builder: (context, inset, child) => Padding(
              padding: EdgeInsets.only(bottom: inset),
              child: child,
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(appWithInset(0));
    expect(childBuilds, 1);

    await tester.pumpWidget(appWithInset(160));
    await tester.pumpWidget(appWithInset(320));

    expect(childBuilds, 1);
  });
}

class _BuildCounter extends StatelessWidget {
  const _BuildCounter({required this.onBuild});

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return const SizedBox.expand();
  }
}
