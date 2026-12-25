import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/voice_chat_button.dart';

void main() {
  testWidgets('lock guide supports rapid threshold changes and teardown', (
    tester,
  ) async {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;
    addTearDown(controller.onClose);
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(child: VoiceChatButton(controller: controller)),
        ),
      ),
    );

    for (final progress in [0.8, 0.0, 0.8, 0.0]) {
      controller.dragOffset.value = Offset(
        0,
        -VoiceRecordController.lockReachDistance * progress,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}
