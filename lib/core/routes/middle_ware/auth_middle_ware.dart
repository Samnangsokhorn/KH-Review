import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/services/authentication_service.dart';

class AuthMiddleWare extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final isTokenEmpty = Get.find<AuthenticationService>().accessToken.isEmpty;
    switch (isTokenEmpty) {
      case true:
        return RouteSettings(name: RouteName.loginRegisterScreen);
      case false:
        return null;
    }
  }
}
