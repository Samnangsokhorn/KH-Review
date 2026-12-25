import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_project/core/errors/exeptions.dart';
import 'package:travel_project/core/network/api_config.dart';
import 'package:travel_project/core/network/api_endpoint.dart';
import 'package:travel_project/features/auth/models/oauth_user.dart';
import 'package:travel_project/core/utils/image_util.dart';
import 'package:travel_project/core/utils/helper.dart';

class AccountRepository {
  Future<Response<dynamic>?> updateUserProfile({
    required String userID,
    String? username,
    String? nickname,
    String? bio,
    String? gender,
    int? provinceID,
    String? dob,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.userInfo,
        .patch,
        data: {
          'userId': userID,
          if (username != null && username.isNotEmpty) 'username': username,
          if (nickname != null && nickname.isNotEmpty) 'nickname': nickname,
          'bio': checkNull(bio),
          if (gender != null && gender.isNotEmpty) 'gender': gender,
          if (provinceID != null) 'provinceId': provinceID,
          if (dob != null && dob.isNotEmpty) 'dob': dob,
        },
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> uploadProfile({
    required String userID,
    required File file,
    void Function(double)? onProgress,
  }) async {
    try {
      final compressedFile = await ImageUtil.compress(file.path);

      return await ApiConfig.request(
        ApiEndPoint.uploadUserProfile,
        .patch,
        onSendProgress: onProgress,
        data: FormData.fromMap({
          'userId': userID,
          'file': await MultipartFile.fromFile(
            compressedFile != null ? compressedFile.path : file.path,
            filename: '${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        }),
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> toggleLinkSocial({
    required String provider, //  google, apple
    required bool isLinked,
    required OAuthUser user,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.toggleLinkSocial,
        .put,
        data: {
          'provider': provider,
          'isLinked': isLinked,
          'id': user.idToken,
          if (user.email != null) 'email': user.email,
        },
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> requestPhoneOTP2AddOrChangePhone(
    String phone,
  ) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.requestPhoneOTP2AddOrChangePhone,
        .post,
        data: {'phone': phone},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> verifyPhoneOTP2AddOrChangePhone({
    required String otpCode,
    required String tokenOTP,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.verifyPhoneOTP2AddOrChangePhone,
        .post,
        tokenOTP: tokenOTP,
        data: {"otp": otpCode},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> requestEmailOTP2AddOrChangeEmail(
    String email,
  ) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.requestEmailOTP2AddOrChangeEmail,
        .post,
        data: {'email': email},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> verifyEmailOTP2AddOrChangeEmail({
    required String otpCode,
    required String tokenOTP,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.verifyEmailOTP2AddOrChangeEmail,
        .post,
        tokenOTP: tokenOTP,
        data: {"otp": otpCode},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> addPassword(String password) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.addPassword,
        .put,
        data: {"newPassword": password},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.changePassword,
        .put,
        data: {"oldPassword": oldPassword, "newPassword": newPassword},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> requestPhoneOTP2ResetPassword() async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.requestPhoneOTP2ResetPassword,
        .post,
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> verifyPhoneOTP2ResetPassword({
    required String otpCode,
    required String tokenOTP,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.verifyPhoneOTP2ResetPassword,
        .post,
        tokenOTP: tokenOTP,
        data: {"otp": otpCode},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> requestEmailOTP2ResetPassword() async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.requestEmailOTP2ResetPassword,
        .post,
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> verifyEmailOTP2ResetPassword({
    required String otpCode,
    required String tokenOTP,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.verifyEmailOTP2ResetPassword,
        .post,
        tokenOTP: tokenOTP,
        data: {"otp": otpCode},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> resetPasswordAfterVerifyingOTP(
    String password,
  ) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.resetPasswordAfterVerifyingOTP,
        .put,
        data: {"newPassword": password},
      );
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }
}
