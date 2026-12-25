import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/compose_action.dart';
import 'package:travel_project/core/asset/asset_svg.dart';

void main() {
  testWidgets('composer actions use the collapsed composer height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            child: ComposeAction(svgPath: AssetSVG.chatLocationPicker),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(ComposeAction)),
      const Size.square(ChatLayout.compactComposerControlSize),
    );

    tester.view.physicalSize = const Size(440, 956);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(ComposeAction)), const Size.square(48));
  });
}
