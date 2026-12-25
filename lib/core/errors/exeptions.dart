import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_project/core/widgets/toast/app_toast.dart';

sealed class AppException implements Exception {
  final String message;
  final int? statusCode;
  const AppException(this.message, {this.statusCode});

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

class TimeoutException extends AppException {
  const TimeoutException([super.message = 'Connection timed out']);
}

class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

class BadRequestException extends AppException {
  const BadRequestException(super.message, {super.statusCode = 400});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized'])
    : super(statusCode: 401);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found'])
    : super(statusCode: 404);
}

class CancelException extends AppException {
  const CancelException([super.message = 'Request cancelled']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'Something went wrong']);
}

AppException mapDioException(DioException e) {
  switch (e.type) {
    case .connectionTimeout:
    case .sendTimeout:
    case .receiveTimeout:
      return const TimeoutException();

    case .connectionError:
      AppToast.show('No internet connection', type: .error);
      return const NetworkException();

    case .cancel:
      return const CancelException();

    case .badResponse:
      final status = e.response?.statusCode;
      final message = _extractMessage(e.response?.data) ?? 'Server error';
      switch (status) {
        case 400:
          return BadRequestException(message);
        case 401:
          return UnauthorizedException(message);
        case 404:
          return NotFoundException(message);
        default:
          return ServerException(message, statusCode: status);
      }

    case .unknown:
      if (e.error is SocketException) return const NetworkException();
      return UnknownException(e.message ?? 'Unknown error');

    default:
      return const UnknownException();
  }
}

String? _extractMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    return data['msg']?.toString() ?? data['message']?.toString();
  }
  return null;
}
