enum AppEnvironment { development, production }

class AppConfig {
  static const AppEnvironment environment = AppEnvironment.development;

  static bool get isProduction => environment == AppEnvironment.production;
}
