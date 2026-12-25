import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/features/app/chat/services/chat_blur_policy.dart';
import 'package:travel_project/features/app_setting/view_models/app_setting_controller.dart';
import 'package:travel_project/core/routes/get_route.dart';
import 'package:travel_project/services/individual_review_store_service.dart';
import 'package:travel_project/services/review_store_service.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/services/video_service.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/theme/app_theme.dart';
import 'package:travel_project/core/locale/app_translation.dart';
import 'package:travel_project/core/theme/app_theme_controller.dart';

final navigatorKey = GlobalKey<NavigatorState>();

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

class ROOT extends StatefulWidget {
  const ROOT({super.key});

  @override
  State<ROOT> createState() => _ROOTState();
}

class _ROOTState extends State<ROOT> {
  @override
  void initState() {
    AppSize.init(context);
    SystemChrome.setPreferredOrientations([.portraitDown, .portraitUp]);
    unawaited(ChatBlurPolicy.ensureInitialized());
    super.initState();
  }

  @override
  void dispose() {
    VideoService.instance.dispose();
    UserService.instance.clear();
    IndividualReviewStoreService.instance.clear();
    ReviewStoreService.instance.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      title: 'KH Review',
      themeMode: AppThemeController.find.themeMode,
      darkTheme: AppTheme.darkTheme,
      theme: AppTheme.theme,
      getPages: GetRoute.getPages,
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      translations: AppTranslation(),
      locale: AppTranslation.localeKH,
      fallbackLocale: AppTranslation.localeKH,
      initialRoute: RouteName.baseScreen,
      navigatorObservers: [routeObserver],
      builder: (context, child) => ExcludeSemantics(child: child!),
    );
  }
}

class InitialBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(AppSettingController(), permanent: true);
    Get.put(AppTranslationController(), permanent: true);
    Get.put(IndividualReviewStoreService(), permanent: true);
    Get.put(ReviewStoreService(), permanent: true);
  }
}
