import 'env_dev.dart';
import 'env_prod.dart';
import 'env_staging.dart';

enum AppFlavor { prod, dev, staging }

class AppEnv {
  const AppEnv._();

  static late final AppFlavor flavor;

  static String get baseUrl {
    switch (flavor) {
      case .dev:
        return EnvDev.baseUrl;

      case .staging:
        return EnvStaging.baseUrl;

      case .prod:
        return EnvProd.baseUrl;
    }
  }

  static String get baseMediaUrl {
    switch (flavor) {
      case .dev:
        return EnvDev.baseMediaUrl;

      case .staging:
        return EnvStaging.baseMediaUrl;

      case .prod:
        return EnvProd.baseMediaUrl;
    }
  }

  static String get googleMapAPIkey {
    switch (flavor) {
      case .dev:
        return EnvDev.googleMapAPIkey;

      case .staging:
        return EnvStaging.googleMapAPIkey;

      case .prod:
        return EnvProd.googleMapAPIkey;
    }
  }

  static String get tokenApp {
    switch (flavor) {
      case .dev:
        return EnvDev.tokenApp;

      case .staging:
        return EnvStaging.tokenApp;

      case .prod:
        return EnvProd.tokenApp;
    }
  }

  static String get serverClientID {
    switch (flavor) {
      case .dev:
        return EnvDev.serverClientID;

      case .staging:
        return EnvStaging.serverClientID;

      case .prod:
        return EnvProd.serverClientID;
    }
  }

  static String get webBaseUrl {
    switch (flavor) {
      case .dev:
        return EnvDev.webBaseUrl;

      case .staging:
        return EnvStaging.webBaseUrl;

      case .prod:
        return EnvProd.webBaseUrl;
    }
  }
}
