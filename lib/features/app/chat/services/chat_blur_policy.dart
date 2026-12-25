import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Decides whether chat blur is replaced by a plain tint on low-end Android
/// devices. The look is decided once at app launch and never changes while
/// the app is running, so users never see it switch mid-chat.
///
/// Launch decision:
///   1. A saved "reduced" decision from earlier sessions, or
///   2. Static check: low RAM or old Android version.
///
/// Runtime measurement (only applied on a later launch):
///   While a chat is open and the app is in the foreground, raster times are
///   sampled. Only after [_slowSessionsToReduce] slow sessions in a row is
///   "reduced" saved. One smooth session resets the count, so a phone that is
///   hot or busy for a while (e.g. right after a game) does not get stuck.
///
/// Testing switches (`--dart-define=...`):
///   CHAT_REDUCED_BLUR=true   force reduced mode
///   CHAT_REDUCED_BLUR=false  force full blur
///   CHAT_BLUR_RESET=true     forget saved decision and slow-session count
///   CHAT_BLUR_DEBUG=true     log the decision and measurement results
abstract final class ChatBlurPolicy {
  static const String _override = String.fromEnvironment('CHAT_REDUCED_BLUR');
  static const bool _reset = bool.fromEnvironment('CHAT_BLUR_RESET');
  static const bool _debug = bool.fromEnvironment('CHAT_BLUR_DEBUG');

  static const String _reducedKey = 'chat_reduced_blur_v1';
  static const String _slowSessionsKey = 'chat_blur_slow_sessions_v1';
  static const int _lowEndRamMb = 4000;
  static const int _minimumSdkForBlur = 29; // Android 10

  // Skip the route transition / resume work, then sample ~1-2 s of frames.
  static const int _warmupFrames = 30;
  static const int _sampleFrames = 120;
  static const double _slowFrameRatio = 0.3;
  static const int _slowSessionsToReduce = 3;

  static final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static final ValueNotifier<bool> reduceScrollingBlur = ValueNotifier(
    _override == 'true',
  );

  static Future<void>? _detection;
  static bool _canMeasure = false;
  static bool _sessionMeasured = false;
  static int _openChats = 0;
  static bool _listening = false;
  static AppLifecycleListener? _lifecycleListener;

  static int _seen = 0;
  static int _sampled = 0;
  static int _slow = 0;
  static int _totalRasterUs = 0;

  /// Call early (app start) so the look is settled before any chat shows.
  static Future<void> ensureInitialized() => _detection ??= _detect();

  /// Call when a chat screen opens / closes. Frames are only sampled while at
  /// least one chat is open, so other screens never affect the decision.
  static void chatOpened() {
    _openChats++;
    ensureInitialized().then((_) => _updateListening());
  }

  static void chatClosed() {
    if (_openChats > 0) _openChats--;
    _updateListening();
  }

  static Future<void> _detect() async {
    if (_override == 'true' || _override == 'false') {
      _log('forced by CHAT_REDUCED_BLUR=$_override');
      return;
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      if (_reset) {
        await _preferences.remove(_reducedKey);
        await _preferences.remove(_slowSessionsKey);
        _log('saved decision cleared');
      }

      if (await _preferences.getBool(_reducedKey) == true) {
        reduceScrollingBlur.value = true;
        _log('reduced (saved from earlier sessions)');
        return;
      }

      final info = await DeviceInfoPlugin().androidInfo;
      final isLowEnd =
          info.isLowRamDevice ||
          info.physicalRamSize < _lowEndRamMb ||
          info.version.sdkInt < _minimumSdkForBlur;
      _log(
        'static check: ram=${info.physicalRamSize}MB '
        'sdk=${info.version.sdkInt} lowRam=${info.isLowRamDevice} '
        '-> ${isLowEnd ? 'reduced' : 'full blur'}',
      );

      if (isLowEnd) {
        reduceScrollingBlur.value = true;
        return;
      }
    } catch (_) {
      // Device info unavailable: keep full blur, still measure.
    }

    _canMeasure = true;
  }

  static void _updateListening() {
    final shouldListen = _canMeasure && !_sessionMeasured && _openChats > 0;
    if (shouldListen == _listening) return;
    _listening = shouldListen;

    if (shouldListen) {
      _resetWindow();
      _lifecycleListener ??= AppLifecycleListener(
        onStateChange: (state) {
          // Any time away from the foreground (game, other app, lock screen)
          // throws away the current window and restarts with a warmup.
          if (state != AppLifecycleState.resumed) _resetWindow();
        },
      );
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    } else {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      _lifecycleListener?.dispose();
      _lifecycleListener = null;
    }
  }

  static void _resetWindow() {
    _seen = 0;
    _sampled = 0;
    _slow = 0;
    _totalRasterUs = 0;
  }

  static Duration _frameBudget() {
    final displays = PlatformDispatcher.instance.displays;
    final refreshRate = displays.isEmpty ? 60.0 : displays.first.refreshRate;
    return Duration(
      microseconds: (1e6 / (refreshRate > 0 ? refreshRate : 60)).round(),
    );
  }

  static void _onTimings(List<FrameTiming> timings) {
    final budget = _frameBudget();
    for (final timing in timings) {
      if (++_seen <= _warmupFrames) continue;
      _sampled++;
      _totalRasterUs += timing.rasterDuration.inMicroseconds;
      if (timing.rasterDuration > budget) _slow++;
    }
    if (_sampled < _sampleFrames) return;

    _sessionMeasured = true;
    _updateListening();
    _recordSession(
      isSlow: _slow / _sampled > _slowFrameRatio,
      summary:
          'budget=${budget.inMicroseconds / 1000}ms '
          'avgRaster=${(_totalRasterUs / _sampled / 1000).toStringAsFixed(1)}ms '
          'slow=$_slow/$_sampled',
    );
  }

  static Future<void> _recordSession({
    required bool isSlow,
    required String summary,
  }) async {
    try {
      if (!isSlow) {
        await _preferences.setInt(_slowSessionsKey, 0);
        _log('session smooth ($summary) -> slow count reset');
        return;
      }

      final count = (await _preferences.getInt(_slowSessionsKey) ?? 0) + 1;
      await _preferences.setInt(_slowSessionsKey, count);

      if (count >= _slowSessionsToReduce) {
        // Applied on the next launch; the current session keeps its look.
        await _preferences.setBool(_reducedKey, true);
        _log(
          'session slow ($summary) -> $count in a row, reduced from next launch',
        );
      } else {
        _log(
          'session slow ($summary) -> $count/$_slowSessionsToReduce in a row',
        );
      }
    } catch (_) {
      // Storage failure: skip this session's result.
    }
  }

  static void _log(String message) {
    if (_debug) debugPrint('[ChatBlurPolicy] $message');
  }
}
