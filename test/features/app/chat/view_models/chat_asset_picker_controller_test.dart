import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/core/utils/enum/chat_attachment_type.dart';

void main() {
  group('ChatAssetPickerController camera lifecycle', () {
    test('stops the camera when the attachment picker closes', () {
      final controller = _TestChatAssetPickerController();

      controller.setPickerVisible(true);
      expect(controller.initializeCalls, 1);
      expect(controller.disposeCalls, 0);

      controller.setPickerVisible(false);
      expect(controller.disposeCalls, 1);
    });

    test('runs the camera only while the media tab is visible', () {
      final controller = _TestChatAssetPickerController();

      controller.setPickerVisible(true);
      expect(controller.initializeCalls, 1);

      controller.changeAttachmentType(ChatAttachmentType.file);
      expect(controller.disposeCalls, 1);

      controller.changeAttachmentType(ChatAttachmentType.media);
      expect(controller.initializeCalls, 2);

      controller.setPickerVisible(false);
      expect(controller.disposeCalls, 2);
    });
  });
}

class _TestChatAssetPickerController extends ChatAssetPickerController {
  int initializeCalls = 0;
  int disposeCalls = 0;

  @override
  bool get usesNativeMediaPicker => false;

  @override
  Future<void> initializeCamera({CameraDescription? description}) async {
    initializeCalls++;
  }

  @override
  Future<void> disposeCamera({bool keepDescription = true}) async {
    disposeCalls++;
  }
}
