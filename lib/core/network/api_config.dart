import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:travel_project/core/network/api_endpoint.dart';
import 'package:travel_project/core/network/app_inteceptor.dart';
import 'package:travel_project/services/location_service.dart';
import 'package:travel_project/services/reference_service.dart';

enum DioMethods { post, get, put, delete, patch }

class ApiConfig {
  const ApiConfig._();

  static final Dio _dio = Dio(BaseOptions(baseUrl: ApiEndPoint.baseUrl))
    ..interceptors.addAll([
      AppInterceptor(),
      if (kDebugMode)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: false,
          maxWidth: 90,
        ),
    ]);

  static Future<Response<dynamic>> request(
    String url,
    DioMethods method, {
    dynamic data,
    Map<String, dynamic>? param,
    String? tokenOTP,
    String? tokenApp,
    void Function(double)? onSendProgress,
    void Function(double)? onReceiveProgress,
  }) async {
    final options = Options(
      headers: _generateHeaders(tokenOTP: tokenOTP, tokenApp: tokenApp),
    );

    void send(int c, int t) {
      if (t > 0) onSendProgress?.call(c / t * 100);
    }

    void receive(int c, int t) {
      if (t > 0) onReceiveProgress?.call(c / t * 100);
    }

    return switch (method) {
      .post => await _dio.post(
        url,
        data: data,
        queryParameters: param,
        options: options,
        onSendProgress: send,
        onReceiveProgress: receive,
      ),
      .get => await _dio.get(
        url,
        queryParameters: param,
        options: options,
        onReceiveProgress: receive,
      ),
      .put => await _dio.put(
        url,
        data: data,
        options: options,
        onSendProgress: send,
        onReceiveProgress: receive,
      ),
      .delete => await _dio.delete(url, data: param, options: options),
      .patch => await _dio.patch(
        url,
        data: data,
        options: options,
        onSendProgress: send,
        onReceiveProgress: receive,
      ),
    };
  }

  static Map<String, dynamic> _generateHeaders({
    String? tokenOTP,
    String? tokenApp,
  }) {
    final reference = ReferenceService.instance.reference;
    final deviceId = reference.id;
    final deviceName = _getValidString(reference.name ?? '');
    final deviceSystemName = _getValidString(reference.systemName ?? '');
    final deviceSystemVersion = reference.systemVersion;
    final appVersion = reference.appVersion;
    final city =
        LocationService.instance.locationInfo?.locality ??
        LocationService.instance.locationInfo?.administrativeArea;
    final country = LocationService.instance.locationInfo?.country;
    return {
      'X-Mobile-Auth': 'refresh',
      if (tokenOTP != null && tokenOTP.isNotEmpty) 'token-otp': tokenOTP,
      if (tokenApp != null && tokenApp.isNotEmpty) 'token-app': tokenApp,
      if (deviceId != null && deviceId.isNotEmpty) 'x-device-id': deviceId,
      if (deviceName.isNotEmpty) 'x-device-name': deviceName,
      if (deviceSystemName.isNotEmpty) 'x-os-name': deviceSystemName,
      if (deviceSystemVersion != null && deviceSystemVersion.isNotEmpty)
        'x-os-version': deviceSystemVersion,
      if (appVersion != null && appVersion.isNotEmpty)
        'x-app-version': appVersion,
      if (city != null && city.isNotEmpty) 'x-location-city': city,
      if (country != null && country.isNotEmpty) 'x-location-country': country,
    };
  }
}

String _getValidString(String text) {
  final isEnglish = RegExp(r'^[\x00-\x7F]+$').hasMatch(text);
  if (isEnglish && text.isNotEmpty) {
    return text;
  }
  return 'Unknown';
}
