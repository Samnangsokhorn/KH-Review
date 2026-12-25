import 'package:travel_project/features/app/chat/models/chat_local_media.dart';
import 'package:travel_project/features/moment/models/custom_asset_model.dart';

class ChatAssetPickerResult {
  const ChatAssetPickerResult({
    this.assets = const [],
    this.localMedia = const [],
    this.caption,
  });

  final List<CustomAssetModel> assets;
  final List<ChatLocalMedia> localMedia;
  final String? caption;

  bool get hasMedia => assets.isNotEmpty || localMedia.isNotEmpty;
}
