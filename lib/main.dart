import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nova_poshta_mail_tracker/core/auth_gate.dart';
import 'package:nova_poshta_mail_tracker/core/config/app_config.dart';
import 'package:nova_poshta_mail_tracker/core/providers/shipments_provider.dart';
import 'package:nova_poshta_mail_tracker/core/providers/user_profile_provider.dart';
import 'package:nova_poshta_mail_tracker/data/api/nova_poshta_api_repository.dart';
import 'package:nova_poshta_mail_tracker/data/repositories/shipments_repository.dart';
import 'package:nova_poshta_mail_tracker/data/repositories/user_profile_repository.dart';
import 'package:nova_poshta_mail_tracker/data/storage/cloud_storage_repository.dart';
import 'package:nova_poshta_mail_tracker/firebase_options.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  await runTrackerApp(AppConfig.fromFlavor(appFlavor));
}

Future<void> runTrackerApp(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatformFor(isDev: config.isDev),
  );

  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
    config.enableCrashlytics,
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(MainApp(config: config));
}

class MainApp extends StatelessWidget {
  final AppConfig config;

  const MainApp({super.key, this.config = AppConfig.prod});

  static final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: config),
        Provider<UserProfileRepository>(
          create: (_) => FirestoreUserProfileRepository(),
        ),
        Provider<ShipmentsRepository>(
          create: (_) => FirestoreShipmentsRepository(),
        ),
        Provider<CloudStorageRepository>(
          create: (_) => SupabaseStorageRepository(),
        ),
        Provider<NovaPoshtaApiRepository>(
          create: (_) => DioNovaPoshtaApiRepository(
            enableLogging: config.enableApiLogging,
          ),
        ),
        ChangeNotifierProvider<UserProfileProvider>(
          create: (context) => UserProfileProvider(
            profileRepository: context.read<UserProfileRepository>(),
            cloudStorageRepository: context.read<CloudStorageRepository>(),
          ),
        ),
        ChangeNotifierProvider<ShipmentsProvider>(
          create: (context) => ShipmentsProvider(
            shipmentsRepository: context.read<ShipmentsRepository>(),
            apiRepository: context.read<NovaPoshtaApiRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: config.appTitle,
        debugShowCheckedModeBanner: false,
        navigatorObservers: [FirebaseAnalyticsObserver(analytics: analytics)],
        builder: (context, child) {
          if (!config.isDev || child == null) {
            return child ?? const SizedBox.shrink();
          }
          return Banner(
            message: 'DEV',
            location: BannerLocation.topEnd,
            color: const Color(0xFF2563EB),
            child: child,
          );
        },
        home: const AuthGate(),
      ),
    );
  }
}
