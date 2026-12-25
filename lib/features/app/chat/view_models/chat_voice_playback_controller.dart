import 'dart:io';
import '../chat.dart';

class ChatVoicePlaybackController extends GetxController {
  static ChatVoicePlaybackController get find =>
      Get.find<ChatVoicePlaybackController>();

  AudioPlayer? _player;

  final currentMessageId = RxnString();
  final position = Duration.zero.obs;
  final duration = Duration.zero.obs;
  final isPlaying = false.obs;
  final isLoading = false.obs;
  final speed = 1.0.obs;

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  bool _sourceLoaded = false;
  bool _isSwitchingSource = false;
  bool _isHandlingCompletion = false;

  ChatMessage? get currentMessage {
    final id = currentMessageId.value;
    if (id == null) return null;

    return ChatController.find.messagePage.value.messages
        .where((message) => message.clientMessageId == id)
        .firstOrNull;
  }

  MessageAttachment? get currentAttachment {
    final message = currentMessage;
    if (message == null) return null;
    return _voiceAttachment(message);
  }

  String get stringSpeed {
    final s = speed.value;
    if (s == 1.0) return '1X';
    if (s == 1.5) return '1.5X';
    if (s == 2.0) return '2X';
    return '${s.toStringAsFixed(1)}X';
  }

  AudioPlayer _ensurePlayer() {
    final existingPlayer = _player;
    if (existingPlayer != null) return existingPlayer;

    final player = AudioPlayer();
    _player = player;
    _positionSubscription = player.positionStream.listen((value) {
      position.value = value;
    });
    _durationSubscription = player.durationStream.listen((value) {
      if (value != null) duration.value = value;
    });
    _playerStateSubscription = player.playerStateStream.listen((state) {
      isPlaying.value = state.playing;
      isLoading.value =
          _isSwitchingSource ||
          state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (state.processingState == ProcessingState.completed &&
          !_isSwitchingSource &&
          !_isHandlingCompletion) {
        unawaited(_playNextVoiceMessage());
      }
    });

    return player;
  }

  Future<void> toggleMessage(ChatMessage message) async {
    final attachment = _voiceAttachment(message);
    if (attachment == null) return;

    if (currentMessageId.value != message.clientMessageId || !_sourceLoaded) {
      await _startMessage(message, attachment);
      return;
    }

    final player = _ensurePlayer();
    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
      position.value = Duration.zero;
    }

    if (player.playing) {
      await player.pause();
    } else {
      unawaited(player.play());
    }
  }

  Future<void> toggleSpeed() async {
    // final newSpeed = speed.value == 1.0 ? 1.5 : 1.0;
    double newSpeed;
    if (speed.value == 2) {
      newSpeed = 1.0;
    } else if (speed.value == 1.0) {
      newSpeed = 1.5;
    } else if (speed.value == 1.5) {
      newSpeed = 2.0;
    } else {
      newSpeed = 1.0;
    }

    speed.value = newSpeed;
    await _player?.setSpeed(newSpeed);
  }

  Future<void> seek(double fraction) async {
    final player = _player;
    if (!_sourceLoaded || player == null) return;

    final totalDuration = player.duration ?? duration.value;
    if (totalDuration == Duration.zero) return;

    await player.seek(
      Duration(milliseconds: (totalDuration.inMilliseconds * fraction).round()),
    );
  }

  Future<void> closePlayer() async {
    await _player?.stop();
    currentMessageId.value = null;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    isPlaying.value = false;
    isLoading.value = false;
    _sourceLoaded = false;
  }

  Future<bool> _startMessage(
    ChatMessage message,
    MessageAttachment attachment,
  ) async {
    final source = attachment.contentUrl?.trim();
    if (source == null || source.isEmpty) return false;

    _isSwitchingSource = true;
    _sourceLoaded = false;
    currentMessageId.value = message.clientMessageId;
    position.value = Duration.zero;
    duration.value = Duration(milliseconds: attachment.durationMs ?? 0);
    isLoading.value = true;

    try {
      final player = _ensurePlayer();
      await player.stop();

      final parsedUri = Uri.tryParse(source);
      late final Uri sourceUri;
      if (parsedUri != null &&
          (parsedUri.scheme == 'http' || parsedUri.scheme == 'https')) {
        sourceUri = parsedUri;
      } else {
        final file = File(source);
        if (!await file.exists()) {
          await closePlayer();
          return false;
        }
        sourceUri = Uri.file(source);
      }

      final uriSource = AudioSource.uri(sourceUri);
      final declaredDuration = Duration(
        milliseconds: attachment.durationMs ?? 0,
      );
      final audioSource = declaredDuration > Duration.zero
          ? ClippingAudioSource(
              child: uriSource,
              end: declaredDuration,
              duration: declaredDuration,
            )
          : uriSource;
      await player.setAudioSource(audioSource);
      await player.setSpeed(speed.value);

      _sourceLoaded = true;
      unawaited(player.play());
      return true;
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Could not play voice message: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      await closePlayer();
      return false;
    } finally {
      _isSwitchingSource = false;
      isLoading.value = false;
    }
  }

  Future<void> _playNextVoiceMessage() async {
    _isHandlingCompletion = true;
    try {
      final messages = ChatController.find.messagePage.value.messages;
      final currentIndex = messages.indexWhere(
        (message) => message.clientMessageId == currentMessageId.value,
      );
      if (currentIndex == -1) {
        await closePlayer();
        return;
      }

      // Messages are newest-first. Lower indexes are visually below the
      // current message, so walk toward zero for Telegram-style autoplay.
      for (var index = currentIndex - 1; index >= 0; index--) {
        final message = messages[index];
        if (message.isDeleted) continue;

        final attachment = _voiceAttachment(message);
        if (attachment == null) continue;

        if (await _startMessage(message, attachment)) return;
      }

      await closePlayer();
    } finally {
      _isHandlingCompletion = false;
    }
  }

  MessageAttachment? _voiceAttachment(ChatMessage message) {
    return message.attachments
        .where((attachment) => attachment.kind == AttachmentKind.VOICE)
        .firstOrNull;
  }

  @override
  void onClose() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    unawaited(_player?.dispose());
    super.onClose();
  }
}
