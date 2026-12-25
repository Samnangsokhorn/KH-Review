import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_input.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('paste can open a preview after the $platform menu closes', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Message');
      final focusNode = FocusNode();
      final clipboardRead = Completer<void>();
      BuildContext? pasteContext;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: ChatComposerInput(
              textController: controller,
              focusNode: focusNode,
              isPickerVisible: false,
              onTap: () {},
              onTogglePicker: () {},
              onCancelEdit: () {},
              onPaste: (context) async {
                pasteContext = context;
                await clipboardRead.future;
                if (!context.mounted) return;
                unawaited(
                  showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const Text('Pasted image preview'),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      tester.state<EditableTextState>(find.byType(EditableText)).showToolbar();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();

      expect(pasteContext, isNotNull);
      clipboardRead.complete();
      await tester.pumpAndSettle();
      expect(find.text('Pasted image preview'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      focusNode.dispose();
    });
  }
}
