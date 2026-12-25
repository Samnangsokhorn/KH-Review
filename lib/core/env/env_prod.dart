import 'package:envied/envied.dart';

part 'env_prod.g.dart';

@Envied(path: 'env/.env.prod', obfuscate: true)
abstract class EnvProd {
  @EnviedField(varName: 'BASE_URL')
  static final String baseUrl = _EnvProd.baseUrl;

  @EnviedField(varName: 'BASE_MEDIA_URL')
  static final String baseMediaUrl = _EnvProd.baseMediaUrl;

  @EnviedField(varName: 'GOOGLE_MAP_API_KEY')
  static final String googleMapAPIkey = _EnvProd.googleMapAPIkey;

  @EnviedField(varName: 'TOKEN_APP')
  static final String tokenApp = _EnvProd.tokenApp;

  @EnviedField(varName: 'SERVER_CLIENT_ID')
  static final String serverClientID = _EnvProd.serverClientID;

  @EnviedField(varName: 'WEB_BASE_URL')
  static final String webBaseUrl = _EnvProd.webBaseUrl;
}
