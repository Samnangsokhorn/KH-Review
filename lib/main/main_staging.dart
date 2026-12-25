import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:travel_project/core/env/app_env.dart';
import 'package:travel_project/core/firebase_options/firebase_options.dart';
import 'package:travel_project/core/theme/app_theme_controller.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/main/root.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/services/notification_service.dart';
import 'package:travel_project/services/reference_service.dart';
import 'package:travel_project/services/storage_service.dart';
import 'package:travel_project/services/video_service.dart';

@pragma('vm:entry-point')
Future<void> _backgroundMessageHandler(RemoteMessage? notification) async {
  debugPrint('_backgroundMessageHandler : ${notification?.data}');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppEnv.flavor = .staging;
  await MockChatData.initialize();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.instance.setupAppNotifications();
  FirebaseMessaging.onBackgroundMessage(_backgroundMessageHandler);
  await Get.putAsync<StorageService>(() => StorageService().initialize());
  await Get.putAsync<AuthenticationService>(
    () => AuthenticationService().initialize(),
  );
  await Get.putAsync(() => AppThemeController().init());
  await GoogleSignIn.instance.initialize(serverClientId: AppEnv.serverClientID);
  await VideoService.instance.clearIfExpired();
  await Future.wait([
    initializeDateFormatting('en'),
    initializeDateFormatting('km'),
  ]);
  await ReferenceService.instance.initialize();
  runApp(ROOT());
}
