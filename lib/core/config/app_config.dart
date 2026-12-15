enum AppEnvironment { dev, prod }

class AppConfig {
  final AppEnvironment environment;
  final String appTitle;
  final bool enableApiLogging;
  final bool enableCrashlytics;

  const AppConfig({
    required this.environment,
    required this.appTitle,
    required this.enableApiLogging,
    required this.enableCrashlytics,
  });

  bool get isDev => environment == AppEnvironment.dev;

  static const AppConfig dev = AppConfig(
    environment: AppEnvironment.dev,
    appTitle: 'Трекер НП (DEV)',
    enableApiLogging: true,
    enableCrashlytics: false,
  );

  static const AppConfig prod = AppConfig(
    environment: AppEnvironment.prod,
    appTitle: 'Трекер НП',
    enableApiLogging: false,
    enableCrashlytics: true,
  );

  factory AppConfig.fromFlavor(String? flavor) {
    if (flavor != null && flavor.toLowerCase() == 'dev') {
      return AppConfig.dev;
    }
    return AppConfig.prod;
  }
}

