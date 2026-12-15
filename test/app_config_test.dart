import 'package:flutter_test/flutter_test.dart';
import 'package:nova_poshta_mail_tracker/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('resolves dev flavor settings', () {
      final config = AppConfig.fromFlavor('dev');
      expect(config.isDev, isTrue);
      expect(config.enableApiLogging, isTrue);
      expect(config.enableCrashlytics, isFalse);
    });

    test('resolves prod flavor by default', () {
      final config = AppConfig.fromFlavor('prod');
      expect(config.isDev, isFalse);
      expect(config.enableApiLogging, isFalse);
      expect(config.enableCrashlytics, isTrue);
    });
  });
}

