import 'package:travel_project/features/app/chat/chat.dart';
import 'package:travel_project/features/app/chat/models/temp/conversation.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/features/app/chat/view_models/chat_map_controller.dart';
import 'package:travel_project/features/app/chat/view_models/chat_voice_playback_controller.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';

class ConversationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConversationsController>(() => ConversationsController());
  }
}

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    final argument = Get.arguments;
    final conversation = argument is Conversation
        ? argument
        : MockChatData.mekongHotel;
    Get.lazyPut<ChatController>(
      () => ChatController(conversation: conversation),
    );
    Get.lazyPut<ChatAssetPickerController>(() => ChatAssetPickerController());
    Get.lazyPut<ChatMapController>(() => ChatMapController());
    Get.lazyPut<ChatVoicePlaybackController>(
      () => ChatVoicePlaybackController(),
    );
    Get.lazyPut<VoiceRecordController>(() => VoiceRecordController());
  }
}
