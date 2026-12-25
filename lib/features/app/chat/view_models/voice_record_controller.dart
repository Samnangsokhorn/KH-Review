import 'dart:io';
import 'dart:math' as math;
import '../chat.dart';

class VoiceRecordController extends GetxController {
  static VoiceRecordController get find => Get.find<VoiceRecordController>();

  final isRecording = false.obs;
  final isReleasing = false.obs;
  final isLocked = false.obs;
  final isDeleting = false.obs;
  final isDeletePreparing = false.obs;
  final isDeleteImpact = false.obs;
  final isDeleteSettling = false.obs;
  final isTapRecording = false.obs;
  final liveAmplitude = 0.0.obs;
  final recordingWaveform = <int>[].obs;

  final dragOffset = Offset.zero.obs;

  double get dragX => dragOffset.value.dx;
  double get dragY => dragOffset.value.dy;
  bool get isExitAnimating => isReleasing.value || isDeleteImpact.value;
  bool get isDeleteAnimationActive =>
      isDeletePreparing.value ||
      isDeleting.value ||
      isDeleteImpact.value ||
      isDeleteSettling.value;
  bool get isLockedDeleteSettling => isDeleteSettling.value && isLocked.value;
  bool get isRecordingLayoutVisible =>
      !isLockedDeleteSettling &&
      (isRecording.value || isDeleting.value || isExitAnimating);

  final recordingDuration = Duration.zero.obs;
  final recordingError = RxnString();

  static const double defaultCancelThreshold = 200;
  static const double lockReachDistance = 90;
  static const deleteTravelDuration = Duration(milliseconds: 220);
  static const deletePreparationDuration = Duration(milliseconds: 80);

  static const deleteImpactDuration = Duration(milliseconds: 320);
  static const deleteCleanupDuration = Duration(milliseconds: 16);
  static const recordingStatusExitDuration = Duration(milliseconds: 120);
  static const releaseTransitionDuration = Duration(milliseconds: 240);
  static const deleteComposerReturnDuration = Duration(milliseconds: 320);

  double _cancelThreshold = defaultCancelThreshold;

  double get cancelThreshold => _cancelThreshold;

  AudioRecorder? _recorder;
  final Stopwatch _recordingStopwatch = Stopwatch();

  Timer? _timer;
  StreamSubscription<Amplitude>? _amplitudeSubscription;

  final List<int> _waveform = [];
  double? _noiseFloorDb;
  double _waveEnvelope = 0;

  bool hapticFeedbackTriggered = false;
  bool _isStarting = false;
  bool _releaseRequestedWhileStarting = false;
  bool _tapLockRequestedWhileStarting = false;
  bool _autoDeleteRequestedWhileStarting = false;
  bool _isHorizontalDeleteGesture = false;

  static const double _horizontalGestureThreshold = 8;
  static const double _directionSwitchThreshold = 2;
  static const double cancelReadyFraction = 0.10;
  static const double autoDeleteFraction = 0.60;

  AudioRecorder _ensureRecorder() => _recorder ??= AudioRecorder();

  bool get nearCancel => dragX <= -(_cancelThreshold * cancelReadyFraction);

  bool get reachedAutoDeleteZone =>
      dragX < -(_cancelThreshold * autoDeleteFraction);

  Future<void> startRecorder() async {
    final recorder = _ensureRecorder();
    recordingError.value = null;
    _waveform
      ..clear()
      ..add(4);
    recordingWaveform.assignAll(const [4]);
    liveAmplitude.value = 0;
    _noiseFloorDb = null;
    _waveEnvelope = 0;

    if (!await recorder.hasPermission()) {
      throw StateError('Microphone permission is required.');
    }

    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/voice_${DateTime.now().microsecondsSinceEpoch}.m4a';

    await recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 64000,
        sampleRate: 44100,
        numChannels: 1,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
      path: path,
    );

    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = recorder
        .onAmplitudeChanged(const Duration(milliseconds: 40))
        .listen((amplitude) {
          final currentDb = amplitude.current.isFinite
              ? amplitude.current.clamp(-80.0, -2.0)
              : -80.0;
          _noiseFloorDb ??= math.min(currentDb, -35.0);

          if (currentDb < _noiseFloorDb! + 8) {
            _noiseFloorDb = (_noiseFloorDb! * 0.94) + (currentDb * 0.06);
          }

          final gateDb = (_noiseFloorDb! + 5).clamp(-60.0, -18.0);
          final usableRange = math.max(8.0, -7.0 - gateDb);
          final linearLevel = ((currentDb - gateDb) / usableRange).clamp(
            0.0,
            1.0,
          );
          final voiceLevel = math.pow(linearLevel, 0.72).toDouble();

          liveAmplitude.value = voiceLevel;

          final waveSpeed = voiceLevel > _waveEnvelope ? 0.16 : 0.08;
          _waveEnvelope += (voiceLevel - _waveEnvelope) * waveSpeed;
          final sample = (4 + (_waveEnvelope * 96)).clamp(4, 100).round();
          _waveform.add(sample);

          const visibleSampleCount = 40;
          final start = _waveform.length > visibleSampleCount
              ? _waveform.length - visibleSampleCount
              : 0;
          recordingWaveform.assignAll(_waveform.sublist(start));
        });

    _recordingStopwatch
      ..reset()
      ..start();
  }

  Future<bool> stopRecorder({bool clearReply = true}) async {
    _recordingStopwatch.stop();
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    final path = await _recorder?.stop();
    final duration = _recordingStopwatch.elapsed;

    if (path == null) return false;

    if (duration < const Duration(milliseconds: 500)) {
      final file = File(path);
      if (await file.exists()) await file.delete();
      return false;
    }

    ChatController.find.addLocalVoiceMessage(
      path: path,
      duration: duration,
      waveform: _compactWaveform(_waveform),
      clearReply: clearReply,
    );
    return true;
  }

  Future<void> cancelRecorder() async {
    _recordingStopwatch
      ..stop()
      ..reset();
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;
    await _recorder?.cancel();
    liveAmplitude.value = 0;
    _noiseFloorDb = null;
    _waveEnvelope = 0;
  }

  Future<void> onHoldStart({
    required double globalStartX,
    required double screenWidth,
    bool startLocked = false,
  }) async {
    if (isRecording.value ||
        isReleasing.value ||
        isDeleteAnimationActive ||
        _isStarting) {
      return;
    }

    _isStarting = true;
    _releaseRequestedWhileStarting = false;
    _tapLockRequestedWhileStarting = startLocked;
    _autoDeleteRequestedWhileStarting = false;
    _isHorizontalDeleteGesture = false;

    _cancelThreshold = math.max(96, globalStartX - (screenWidth / 2));

    dragOffset.value = Offset.zero;

    isLocked.value = startLocked;
    isTapRecording.value = startLocked;
    isRecording.value = true;
    recordingDuration.value = Duration.zero;

    try {
      unawaited(HapticFeedback.heavyImpact());

      await startRecorder();

      if (startLocked || _tapLockRequestedWhileStarting) {
        isTapRecording.value = true;
        isLocked.value = true;
      }
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordingDuration.value += const Duration(seconds: 1);
      });

      _isStarting = false;

      if (_autoDeleteRequestedWhileStarting) {
        await cancel();
        return;
      }

      if (_releaseRequestedWhileStarting && !isLocked.value) {
        await send();
      }
    } catch (e) {
      recordingError.value = e.toString().replaceFirst('Bad state: ', '');
      if (kDebugMode) debugPrint('Could not start voice recording: $e');
      reset();
    } finally {
      _isStarting = false;
    }
  }

  Future<void> startFromTap({required double screenWidth}) {
    if (isReleasing.value || isDeleteAnimationActive) {
      return Future<void>.value();
    }

    if (_isStarting) {
      _tapLockRequestedWhileStarting = true;
      isTapRecording.value = true;
      isLocked.value = true;
      return Future<void>.value();
    }

    if (isRecording.value) {
      if (!isLocked.value) {
        isTapRecording.value = true;
        dragOffset.value = Offset.zero;
        isLocked.value = true;
      }
      return Future<void>.value();
    }

    return onHoldStart(
      globalStartX: screenWidth - 16,
      screenWidth: screenWidth,
      startLocked: true,
    );
  }

  void onHoldMove(LongPressMoveUpdateDetails details) {
    _updateHoldDrag(details.offsetFromOrigin);
  }

  void onHoldDragBy(Offset delta) {
    _updateHoldDrag(dragOffset.value + delta, movementDelta: delta);
  }

  void _updateHoldDrag(Offset offsetFromOrigin, {Offset? movementDelta}) {
    if (!isRecording.value ||
        isDeleting.value ||
        _autoDeleteRequestedWhileStarting) {
      return;
    }

    final nextDragX = offsetFromOrigin.dx.clamp(-_cancelThreshold, 0.0);
    final nextDragY = offsetFromOrigin.dy.clamp(-120.0, 0.0);
    final nextOffset = Offset(nextDragX, nextDragY);
    final movement = movementDelta ?? nextOffset - dragOffset.value;

    var horizontalIntent = _isHorizontalDeleteGesture;
    final movingLeft = movement.dx < -_directionSwitchThreshold;
    final movingUp = movement.dy < -_directionSwitchThreshold;

    // Follow the direction the finger is moving now, rather than permanently
    // classifying the gesture from an earlier point in its path. Moving upward
    // (including diagonally up-right away from delete) can therefore recover
    // from a sideways wobble and enter the lock target.
    if (movingUp && (!movingLeft || -movement.dy >= -movement.dx)) {
      horizontalIntent = false;
    } else if (movingLeft && (!movingUp || -movement.dx > -movement.dy)) {
      horizontalIntent = true;
    }

    // A coarse first pointer update can briefly cross the vertical lock
    // threshold before Flutter reports the intended left movement. Keep
    // listening during the same hold and hand control back to delete dragging
    // as soon as horizontal intent is clear.
    if (isLocked.value) {
      if (isTapRecording.value ||
          !horizontalIntent ||
          nextDragX > -_horizontalGestureThreshold) {
        return;
      }
      isLocked.value = false;
    }

    dragOffset.value = nextOffset;
    _isHorizontalDeleteGesture = horizontalIntent;

    if (movement.distance < _directionSwitchThreshold) {
      final horizontalDistance = -dragX;
      final verticalDistance = -dragY;
      _isHorizontalDeleteGesture =
          horizontalDistance >= _horizontalGestureThreshold &&
          horizontalDistance > verticalDistance;
    }

    if (_isHorizontalDeleteGesture && nearCancel) {
      if (!hapticFeedbackTriggered) {
        unawaited(HapticFeedback.selectionClick());
        hapticFeedbackTriggered = true;
      }
    } else {
      hapticFeedbackTriggered = false;
    }

    if (_isHorizontalDeleteGesture && reachedAutoDeleteZone) {
      if (_isStarting) {
        _autoDeleteRequestedWhileStarting = true;
      } else {
        unawaited(cancel());
      }
      return;
    }

    if (!_isHorizontalDeleteGesture && dragY <= -lockReachDistance) {
      lockRecording();
      return;
    }
  }

  Future<void> onHoldEnd() async {
    if (_isStarting) {
      if (!_autoDeleteRequestedWhileStarting) {
        _releaseRequestedWhileStarting = true;
      }
      return;
    }

    if (!isRecording.value || isDeleting.value) return;

    if (isLocked.value) return;

    if (nearCancel) {
      await cancel();
      return;
    }

    await send();
  }

  void lockRecording() {
    if (!isRecording.value || _isHorizontalDeleteGesture) {
      return;
    }

    unawaited(HapticFeedback.lightImpact());

    dragOffset.value = Offset.zero;
    isTapRecording.value = true;
    isLocked.value = true;
  }

  Future<void> send() async {
    if (!isRecording.value || isDeleting.value) return;

    unawaited(HapticFeedback.mediumImpact());

    _stopAnimationAndTimer();
    isReleasing.value = true;
    isRecording.value = false;
    final releaseAnimation = Future<void>.delayed(releaseTransitionDuration);
    var didSendMessage = false;

    try {
      final results = await Future.wait<Object?>([
        stopRecorder(clearReply: false),
        releaseAnimation,
      ]);
      didSendMessage = results.first as bool;
    } finally {
      reset();
      if (didSendMessage) ChatController.find.cancelReply();
    }
  }

  Future<void> cancel({bool fromDeleteButton = false}) async {
    if (!isRecording.value || isDeleting.value || isDeletePreparing.value) {
      return;
    }

    unawaited(HapticFeedback.heavyImpact());

    _stopAnimationAndTimer();
    if (fromDeleteButton) {
      isDeletePreparing.value = true;
      await Future<void>.delayed(deletePreparationDuration);
      isDeleting.value = true;
      isDeletePreparing.value = false;
    } else {
      isDeleting.value = true;
    }

    try {
      await Future.wait([
        cancelRecorder(),
        Future<void>.delayed(deleteTravelDuration),
      ]);
      isDeleteImpact.value = true;
      isRecording.value = false;
      isDeleteSettling.value = true;
      isDeleting.value = false;
      await Future<void>.delayed(deleteImpactDuration);
      isDeleteImpact.value = false;
      await Future<void>.delayed(deleteCleanupDuration);
    } finally {
      reset();
    }
  }

  void _stopAnimationAndTimer() {
    _timer?.cancel();
    _timer = null;

    liveAmplitude.value = 0;
  }

  void reset() {
    _stopAnimationAndTimer();

    _recordingStopwatch
      ..stop()
      ..reset();
    _waveform.clear();
    recordingWaveform.clear();
    liveAmplitude.value = 0;
    _noiseFloorDb = null;
    _waveEnvelope = 0;

    isRecording.value = false;
    isReleasing.value = false;
    isLocked.value = false;
    isDeleting.value = false;
    isDeletePreparing.value = false;
    isDeleteImpact.value = false;
    isDeleteSettling.value = false;
    isTapRecording.value = false;
    dragOffset.value = Offset.zero;
    recordingDuration.value = Duration.zero;
    hapticFeedbackTriggered = false;
    _isStarting = false;
    _releaseRequestedWhileStarting = false;
    _tapLockRequestedWhileStarting = false;
    _autoDeleteRequestedWhileStarting = false;
    _isHorizontalDeleteGesture = false;
    _cancelThreshold = defaultCancelThreshold;
  }

  List<int> _compactWaveform(List<int> samples, {int targetLength = 36}) {
    if (samples.isEmpty) return const [];
    if (samples.length <= targetLength) return List<int>.from(samples);

    final result = <int>[];
    final bucketSize = samples.length / targetLength;

    for (var bucket = 0; bucket < targetLength; bucket++) {
      final start = (bucket * bucketSize).floor();
      final end = ((bucket + 1) * bucketSize).ceil().clamp(1, samples.length);
      final values = samples.sublist(start, end);
      result.add(values.reduce((a, b) => a > b ? a : b));
    }

    return result;
  }

  String get formattedDuration => recordingDuration.value.formattedTime;

  @override
  void onClose() {
    _timer?.cancel();
    unawaited(_amplitudeSubscription?.cancel());
    unawaited(_recorder?.dispose());
    super.onClose();
  }
}
