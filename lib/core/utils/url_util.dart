import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

enum UrlLaunchMode { external, phone }

class UrlUtil {
  static Future<void> launch(
    String path, {
    UrlLaunchMode mode = .external,
  }) async {
    switch (mode) {
      case .external:
        final url = Uri.parse(path);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: .externalApplication);
        } else {
          if (kDebugMode) {
            debugPrint('Error, could\'t launch this url.');
          }
        }
        break;
      case .phone:
        final url = Uri(path: path, scheme: 'tel');
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        } else {
          if (kDebugMode) {
            debugPrint('Error, could\'t launch phone number.');
          }
        }
        break;
    }
  }
}
