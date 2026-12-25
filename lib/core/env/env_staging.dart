import 'package:envied/envied.dart';

part 'env_staging.g.dart';

@Envied(path: 'env/.env.staging', obfuscate: true)
abstract class EnvStaging {
  @EnviedField(varName: 'BASE_URL')
  static final String baseUrl = _EnvStaging.baseUrl;

  @EnviedField(varName: 'BASE_MEDIA_URL')
  static final String baseMediaUrl = _EnvStaging.baseMediaUrl;

  @EnviedField(varName: 'GOOGLE_MAP_API_KEY')
  static final String googleMapAPIkey = _EnvStaging.googleMapAPIkey;

  @EnviedField(varName: 'TOKEN_APP')
  static final String tokenApp = _EnvStaging.tokenApp;

  @EnviedField(varName: 'SERVER_CLIENT_ID')
  static final String serverClientID = _EnvStaging.serverClientID;

  @EnviedField(varName: 'WEB_BASE_URL')
  static final String webBaseUrl = _EnvStaging.webBaseUrl;
}
