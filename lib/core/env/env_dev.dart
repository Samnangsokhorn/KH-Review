import 'package:envied/envied.dart';

part 'env_dev.g.dart';

@Envied(path: 'env/.env.dev', obfuscate: true)
abstract class EnvDev {
  @EnviedField(varName: 'BASE_URL')
  static final String baseUrl = _EnvDev.baseUrl;

  @EnviedField(varName: 'BASE_MEDIA_URL')
  static final String baseMediaUrl = _EnvDev.baseMediaUrl;

  @EnviedField(varName: 'GOOGLE_MAP_API_KEY')
  static final String googleMapAPIkey = _EnvDev.googleMapAPIkey;

  @EnviedField(varName: 'TOKEN_APP')
  static final String tokenApp = _EnvDev.tokenApp;

  @EnviedField(varName: 'SERVER_CLIENT_ID')
  static final String serverClientID = _EnvDev.serverClientID;

  @EnviedField(varName: 'WEB_BASE_URL')
  static final String webBaseUrl = _EnvDev.webBaseUrl;
}
