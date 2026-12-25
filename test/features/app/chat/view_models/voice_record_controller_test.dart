import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const recordChannel = MethodChannel('com.llfbandit.record/messages');
  late List<MethodCall> platformCalls;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (_) async => null);
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
  });

  setUp(() {
    platformCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('moving up after retreating from delete locks the recording', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-100, -30)),
    );
    expect(controller.nearCancel, isTrue);
    expect(controller.isLocked.value, isFalse);

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-10, -110)),
    );

    expect(controller.nearCancel, isFalse);
    expect(controller.isLocked.value, isTrue);
  });

  test('a vertical-only hold gesture still locks the recording', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(0, -95)),
    );

    expect(controller.isLocked.value, isTrue);
    expect(controller.isTapRecording.value, isTrue);
  });

  test('up down up locks despite normal horizontal finger drift', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-10, -35)),
    );
    expect(controller.isLocked.value, isFalse);

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-10, -5)),
    );
    expect(controller.isLocked.value, isFalse);

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-25, -95)),
    );

    expect(controller.isLocked.value, isTrue);
    expect(controller.isRecording.value, isTrue);
    expect(controller.isDeleting.value, isFalse);
    expect(controller.dragOffset.value, Offset.zero);
  });

  test('a brief delete-ready drag can be abandoned to lock upward', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-25, 0)),
    );
    expect(controller.nearCancel, isTrue);
    expect(controller.isLocked.value, isFalse);

    controller.onHoldMove(
      const LongPressMoveUpdateDetails(offsetFromOrigin: Offset(-5, -95)),
    );

    expect(controller.isLocked.value, isTrue);
    expect(controller.isRecording.value, isTrue);
    expect(controller.isDeleting.value, isFalse);
  });

  test('a small horizontal drag enters the delete-ready area', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldDragBy(const Offset(-21, 0));
    expect(controller.nearCancel, isTrue);

    controller.onHoldDragBy(const Offset(11, 0));
    expect(controller.nearCancel, isFalse);
  });

  test('pan deltas can retreat from delete and lock upward', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldDragBy(const Offset(-100, -30));
    expect(controller.nearCancel, isTrue);

    controller.onHoldDragBy(const Offset(90, -80));

    expect(controller.dragX, 0);
    expect(controller.dragY, 0);
    expect(controller.nearCancel, isFalse);
    expect(controller.isLocked.value, isTrue);
  });

  test('current upward movement locks even while finger remains left', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldDragBy(const Offset(-100, -20));
    expect(controller.nearCancel, isTrue);
    expect(controller.isLocked.value, isFalse);

    controller.onHoldDragBy(const Offset(0, -80));

    expect(controller.isLocked.value, isTrue);
    expect(controller.isRecording.value, isTrue);
    expect(controller.isDeleting.value, isFalse);
  });

  test('crossing 70 percent deletes immediately without release', () async {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    controller.onHoldDragBy(const Offset(-140, 0));
    expect(controller.isDeleting.value, isFalse);

    controller.onHoldDragBy(const Offset(-1, 0));

    expect(controller.reachedAutoDeleteZone, isTrue);
    expect(controller.isDeleting.value, isTrue);

    controller.onHoldDragBy(const Offset(-20, 0));
    await pumpEventQueue();

    final deleteHaptics = platformCalls.where(
      (call) =>
          call.method == 'HapticFeedback.vibrate' &&
          call.arguments == 'HapticFeedbackType.heavyImpact',
    );
    expect(deleteHaptics, hasLength(1));

    await Future<void>.delayed(
      VoiceRecordController.deleteTravelDuration +
          VoiceRecordController.deleteImpactDuration +
          VoiceRecordController.deleteCleanupDuration,
    );
  });

  test('tap locks immediately while the recorder is still starting', () async {
    final controller = VoiceRecordController();

    final starting = controller.onHoldStart(
      globalStartX: 384,
      screenWidth: 400,
    );
    controller.startFromTap(screenWidth: 400);

    expect(controller.isLocked.value, isTrue);
    await starting;
  });

  test('tap clears drag before publishing the locked state', () {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;
    controller.dragOffset.value = const Offset(-80, -40);
    final dragAtLock = <Offset>[];
    final worker = ever<bool>(controller.isLocked, (locked) {
      if (locked) dragAtLock.add(controller.dragOffset.value);
    });
    addTearDown(worker.dispose);

    controller.startFromTap(screenWidth: 400);

    expect(dragAtLock, const [Offset.zero]);
  });

  test('delete animation blocks both hold and tap recording starts', () async {
    final controller = VoiceRecordController();

    controller.isDeleteImpact.value = true;
    controller.isDeleteSettling.value = true;

    await controller.onHoldStart(globalStartX: 384, screenWidth: 400);
    await controller.startFromTap(screenWidth: 400);

    expect(controller.isRecording.value, isFalse);
    expect(controller.isLocked.value, isFalse);

    controller.isDeleteImpact.value = false;
    expect(controller.isDeleteAnimationActive, isTrue);

    await controller.onHoldStart(globalStartX: 384, screenWidth: 400);
    await controller.startFromTap(screenWidth: 400);

    expect(controller.isRecording.value, isFalse);
    expect(controller.isLocked.value, isFalse);
  });

  test('send keeps the release layout active while the mic shrinks', () async {
    final controller = VoiceRecordController();
    controller.isRecording.value = true;

    final sending = controller.send();
    await pumpEventQueue();

    expect(controller.isRecording.value, isFalse);
    expect(controller.isReleasing.value, isTrue);

    await sending;
    expect(controller.isReleasing.value, isFalse);
  });
}
