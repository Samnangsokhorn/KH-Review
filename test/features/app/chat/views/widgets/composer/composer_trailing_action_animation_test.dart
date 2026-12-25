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
  TestWidgetsFlutterBinding.ensureInitialized();

  const recordChannel = MethodChannel('com.llfbandit.record/messages');

  setUpAll(() async {
    await MockChatData.initialize();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (_) async => null);
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
  });

  setUp(() {
    Get.testMode = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    Get.put(ChatController());
    Get.put<VoiceRecordController>(_SpyVoiceRecordController());
  });

  tearDown(Get.reset);

  testWidgets('typing zooms the microphone away before showing send', (
    tester,
  ) async {
    final chatController = Get.find<ChatController>();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return const SizedBox(
                width: 400,
                height: 220,
                child: MessageCompose(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final mic = find.byKey(const ValueKey('composer-mic-action'));
    final send = find.byKey(const ValueKey('composer-send-action'));
    expect(mic, findsOneWidget);
    expect(send, findsNothing);

    final actionSwitcher = tester
        .widgetList<AnimatedSwitcher>(
          find.ancestor(of: mic, matching: find.byType(AnimatedSwitcher)),
        )
        .singleWhere(
          (switcher) => switcher.duration == const Duration(milliseconds: 320),
        );

    ScaleTransition scaleTransitionAt(double value) {
      final transition =
          actionSwitcher.transitionBuilder(
                const SizedBox.shrink(),
                AlwaysStoppedAnimation(value),
              )
              as FadeTransition;
      return transition.child! as ScaleTransition;
    }

    expect(scaleTransitionAt(0).scale.value, closeTo(0.22, 0.001));
    expect(scaleTransitionAt(0.40).scale.value, closeTo(0.22, 0.001));
    expect(scaleTransitionAt(0.75).scale.value, greaterThan(0.22));
    expect(scaleTransitionAt(1).scale.value, closeTo(1, 0.001));

    chatController.messageTextController.text = 'Hello';
    await tester.pump();

    expect(mic, findsOneWidget);
    expect(send, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 321));

    expect(mic, findsNothing);
    expect(send, findsOneWidget);

    final leadingEdge = find.byKey(
      const ValueKey('composer-leading-edge-hit-target'),
    );
    final trailingEdge = find.byKey(
      const ValueKey('composer-trailing-edge-hit-target'),
    );
    final location = find.byKey(
      const ValueKey('compose-location-action-scale'),
    );

    expect(
      tester.getRect(leadingEdge).right,
      closeTo(tester.getRect(location).right + 8, 1),
    );
    expect(
      tester.getRect(trailingEdge).left,
      closeTo(tester.getRect(send).left - 8, 1),
    );
    expect(tester.getRect(leadingEdge).height, 48);
    expect(tester.getRect(trailingEdge).height, 48);
    expect(tester.getRect(leadingEdge).left, 4);
    expect(tester.getRect(trailingEdge).right, 396);

    chatController.isComposing.value = true;
    await tester.pump();
    expect(chatController.areComposeActionsExpanded.value, isFalse);

    await tester.tap(leadingEdge);
    await tester.pump();

    expect(chatController.areComposeActionsExpanded.value, isTrue);

    final messageCount = chatController.messagePage.value.messages.length;
    await tester.tap(trailingEdge);
    await tester.pump();

    expect(chatController.messageTextController.text, isEmpty);
    expect(chatController.messagePage.value.messages.length, messageCount + 1);

    final voiceController =
        Get.find<VoiceRecordController>() as _SpyVoiceRecordController;
    chatController.isComposing.value = false;
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('composer-trailing-edge-hit-target')),
    );

    expect(voiceController.holdStartCount, 1);
    expect(voiceController.tapStartCount, 1);
  });
}

class _SpyVoiceRecordController extends VoiceRecordController {
  int holdStartCount = 0;
  int tapStartCount = 0;

  @override
  Future<void> onHoldStart({
    required double globalStartX,
    required double screenWidth,
    bool startLocked = false,
  }) async {
    holdStartCount += 1;
  }

  @override
  Future<void> startFromTap({required double screenWidth}) async {
    tapStartCount += 1;
  }
}
