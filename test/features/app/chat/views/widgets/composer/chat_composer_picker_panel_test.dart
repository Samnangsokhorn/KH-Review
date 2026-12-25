import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_picker_panel.dart';

void main() {
  testWidgets('loads emoji picker on demand and preserves it when hidden', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(const {});
    final textController = TextEditingController();
    addTearDown(textController.dispose);
    var isVisible = false;
    var reservePickerSpace = false;
    var showEmojiPicker = false;
    late StateSetter rebuild;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return ChatComposerPickerPanel(
                keyboardHeight: 0,
                pickerHeight: 300,
                reservePickerSpace: reservePickerSpace,
                isVisible: isVisible,
                showEmojiPicker: showEmojiPicker,
                textController: textController,
                onStickerSelected: (_) {},
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));

    final hiddenPicker = find.byType(EmojiPicker, skipOffstage: false);
    expect(hiddenPicker, findsNothing);
    expect(tester.getSize(find.byType(ChatComposerPickerPanel)).height, 0);
    expect(
      tester
          .getSize(
            find.byKey(
              const ValueKey('composer-picker-panel-content'),
              skipOffstage: false,
            ),
          )
          .height,
      300,
    );

    rebuild(() => reservePickerSpace = true);
    await tester.pump();
    expect(tester.getSize(find.byType(ChatComposerPickerPanel)).height, 300);
    expect(find.byType(EmojiPicker), findsNothing);

    rebuild(() {
      isVisible = true;
      showEmojiPicker = true;
    });
    await tester.pump(const Duration(milliseconds: 1));

    final visiblePicker = find.byType(EmojiPicker);
    expect(visiblePicker, findsOneWidget);
    final visibleState = tester.state(visiblePicker);
    rebuild(() => isVisible = false);
    await tester.pump();
    expect(tester.state(hiddenPicker), same(visibleState));
    expect(TickerMode.valuesOf(tester.element(hiddenPicker)).enabled, isFalse);
    await tester.pumpAndSettle();
  });
}
