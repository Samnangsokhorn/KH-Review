import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VideoService {
  VideoService._internal();

  static final VideoService _instance = VideoService._internal();

  static VideoService get instance => _instance;

  static final Map<String, CachedVideoPlayerPlus> _loadedPlayers = {};

  Future<CachedVideoPlayerPlus?> loadPlayer(String url) async {
    try {
      if (_loadedPlayers.containsKey(url)) {
        return _loadedPlayers[url];
      }

      CachedVideoPlayerPlus.preCacheVideo(Uri.parse(url));

      final player = CachedVideoPlayerPlus.networkUrl(
        Uri.parse(url),
        skipCache: true,
        cacheManager: CacheManager(
          Config(
            'kh-review-cache-video-key',
            stalePeriod: Duration(days: 3),
            maxNrOfCacheObjects: 50,
          ),
        ),
      );

      await player.initialize();

      _loadedPlayers[url] = player;

      return player;
    } catch (_) {
      return null;
    }
  }

  static const _dayToClearFileFolder = 7; // 180 days = 6 months

  bool _isClearing = false;

  static const _lastClearTimeKey = 'video_last_clear_time';

  Future<void> clearIfExpired() async {
    if (_isClearing) return;
    _isClearing = true;
    try {
      final prefs = SharedPreferencesAsync();

      final last = await prefs.getInt(
        _lastClearTimeKey,
      ); // millisecondsSinceEpoch
      final now = DateTime.now();

      bool shouldClear = false;
      if (last == null) {
        await prefs.setInt(_lastClearTimeKey, now.millisecondsSinceEpoch);
        return;
      }

      final lastDate = DateTime.fromMillisecondsSinceEpoch(last);
      final daysDiff = now.difference(lastDate).inDays;

      if (daysDiff >= _dayToClearFileFolder) shouldClear = true;

      if (!shouldClear) return;

      await CachedVideoPlayerPlus.clearAllCache();

      await prefs.setInt(_lastClearTimeKey, now.millisecondsSinceEpoch);
    } finally {
      _isClearing = false;
    }
  }

  Future<void> dispose() async {
    for (var p in _loadedPlayers.values) {
      await p.dispose();
    }
    _loadedPlayers.clear();
  }
}
