import 'package:nova_poshta_mail_tracker/core/config/app_config.dart';
import 'package:nova_poshta_mail_tracker/main.dart';

Future<void> main() async {
  await runTrackerApp(AppConfig.prod);
}

