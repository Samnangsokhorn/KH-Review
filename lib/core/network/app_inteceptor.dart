import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:travel_project/core/constant/pref_keys.dart';
import 'package:travel_project/core/network/api_endpoint.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/shared/dialog/terminate_session_dialog.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:uuid/uuid.dart';

class AppInterceptor extends Interceptor {
  static const _retriedKey = 'auth_retried';

  final _storage = const FlutterSecureStorage();

  static bool _isTerminated = false;

  static Future<String>? _refreshing;

  static final _dio = Dio(BaseOptions(baseUrl: ApiEndPoint.baseUrl))
    ..interceptors.addAll([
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

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final currentToken = await _storage.read(key: PrefKeys.accessToken) ?? '';
    options.headers['Authorization'] = currentToken;
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return handler.next(err);

    bool isSessionTerminated =
        checkNull(err.response?.data?['code']).toUpperCase() ==
        'SESSION_TERMINATED';

    if (isSessionTerminated) {
      if (!_isTerminated && AuthenticationService.instance.isAuthenticated) {
        _isTerminated = true;
        TerminateSessionDialog(
          onOk: () {
            _isTerminated = false;
            AuthenticationService.instance.logout();
          },
        ).show();
      }
      return handler.next(err);
    }

    final request = err.requestOptions;

    final shouldRefresh =
        request.extra[_retriedKey] != true &&
        !request.path.contains(ApiEndPoint.refreshToken);

    if (!shouldRefresh) return handler.next(err);

    try {
      final stored = await _storage.read(key: PrefKeys.accessToken) ?? '';
      final refreshToken =
          await _storage.read(key: PrefKeys.refreshToken) ?? '';

      if (stored.isEmpty && refreshToken.isEmpty) return handler.next(err);

      final alreadyRefreshed =
          stored.isNotEmpty && request.headers['Authorization'] != stored;
      final newToken = alreadyRefreshed ? stored : await _refreshOnce();

      final response = await _dio.fetch(
        request.copyWith(
          headers: {...request.headers, 'Authorization': newToken},
          extra: {...request.extra, _retriedKey: true},
        ),
      );

      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    } catch (_) {
      return handler.next(err);
    }
  }

  Future<String> _refreshOnce() =>
      _refreshing ??= _refreshTokens().whenComplete(() => _refreshing = null);

  Future<String> _refreshTokens() async {
    final refreshToken = await _storage.read(key: PrefKeys.refreshToken) ?? '';
    if (refreshToken.isEmpty) {
      await AuthenticationService.instance.logout();
      throw DioException(
        requestOptions: RequestOptions(
          baseUrl: ApiEndPoint.baseUrl,
          path: ApiEndPoint.refreshToken,
        ),
        error: 'No refresh token',
      );
    }

    try {
      final res = await _dio.post(
        ApiEndPoint.refreshToken,
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'Idempotency-Key': const Uuid().v4()}),
      );

      final newAccess = res.data?['accessToken'] as String? ?? '';
      if (res.statusCode != 200 || newAccess.isEmpty) {
        throw DioException(
          requestOptions: res.requestOptions,
          response: res,
          error: 'Refresh failed',
        );
      }
      final userModel = UserModel.fromMap(res.data?['user'] ?? {});

      await AuthenticationService.instance.storeLocalData(
        accessToken: newAccess,
        refreshToken: res.data?['refreshToken'] as String? ?? refreshToken,
        userID: userModel.sId,
      );
      return newAccess;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthenticationService.instance.logout();
      }
      rethrow;
    }
  }
}
