import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/message_compose.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/app_translation.dart';

void main() {
  testWidgets('removing the composer preserves the route voice controller', (
    tester,
  ) async {
    await MockChatData.initialize();
    Get.testMode = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    const channel = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => null,
    );
    addTearDown(() {
      Get.reset();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
    Get.put(ChatController());
    // Match ChatBinding: the composer is the first consumer of a lazy controller.
    Get.lazyPut<VoiceRecordController>(() => VoiceRecordController());
    var selecting = false;
    late StateSetter rebuild;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              AppSize.init(context);
              rebuild = setState;
              return SizedBox(
                width: 400,
                height: 220,
                child: selecting
                    ? const Text('Selection toolbar')
                    : const MessageCompose(),
              );
            },
          ),
        ),
      ),
    );
    // Let the mock repository's initial message fetch finish.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    final voice = VoiceRecordController.find;
    rebuild(() => selecting = true);
    await tester.pumpAndSettle();
    expect(Get.isRegistered<VoiceRecordController>(), isTrue);
    expect(VoiceRecordController.find, same(voice));
    expect(voice.isClosed, isFalse);
    rebuild(() => selecting = false);
    await tester.pumpAndSettle();
    expect(find.byType(MessageCompose), findsOneWidget);
    expect(VoiceRecordController.find, same(voice));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    // Route teardown must still be able to dispose the controller.
    await Get.delete<VoiceRecordController>();
    expect(voice.isClosed, isTrue);
  });
}
