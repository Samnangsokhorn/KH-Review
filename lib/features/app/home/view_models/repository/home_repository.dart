import 'package:dio/dio.dart';
import 'package:travel_project/core/errors/exeptions.dart';
import 'package:travel_project/core/network/api_config.dart';
import 'package:travel_project/core/network/api_endpoint.dart';

class HomeRepository {
  Future<Response<dynamic>?> getCategories({
    required int provinceID,
    int? page,
    int? limit,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getCategories,
        .get,
        param: {
          'provinceId': provinceID,
          if (page != null) 'page': page,
          if (limit != null) 'limit': limit,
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

  Future<Response<dynamic>?> getCurrentProvince({
    double? lat,
    double? lng,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getCurrentProvince,
        .get,
        param: {'lat': lat, 'lng': lng},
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

  Future<Response<dynamic>?> getEventsBackground() async {
    try {
      return await ApiConfig.request(ApiEndPoint.getEventBackground, .get);
    } on DioException catch (e) {
      if (e.response != null && e.type != .connectionError) {
        return e.response;
      }

      throw e.error is AppException
          ? e.error as AppException
          : mapDioException(e);
    }
  }

  Future<Response<dynamic>?> getPlaces({
    int? provinceID,
    required String type, //  RECOMMEND, NEARBY
    int? page,
    int? limit,
    double? lat,
    double? lng,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getPlaces,
        .get,
        param: {
          if (provinceID != null) 'provinceId': provinceID,
          'type': type,
          if (lat != null) 'lat': lat,
          if (lng != null) 'lng': lng,
          if (page != null) 'page': page,
          if (limit != null) 'limit': limit,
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

  Future<Response<dynamic>?> getAreas({
    required String type, // island_tourism ...
    int? page,
    int? limit,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getAreas,
        .get,
        param: {
          'type': type,
          if (page != null) 'page': page,
          if (limit != null) 'limit': limit,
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

  Future<Response<dynamic>?> getMoments({
    required String type,
    int? page,
    int? limit,
    int? provinceID,
    double? lat,
    double? lng,
    String? targetMomentID,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getMoments,
        .get,
        param: {
          'type': type,
          if (page != null) 'page': page,
          if (limit != null) 'limit': limit,
          if (provinceID != null) 'provinceId': provinceID,
          if (lat != null) 'lat': lat,
          if (lng != null) 'lng': lng,
          if (targetMomentID != null) 'targetMomentId': targetMomentID,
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
}
