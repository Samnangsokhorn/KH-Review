import 'package:dio/dio.dart';
import 'package:travel_project/core/errors/exeptions.dart';
import 'package:travel_project/core/network/api_config.dart';
import 'package:travel_project/core/network/api_endpoint.dart';

class ExploreRepository {
  Future<Response<dynamic>?> getTrendingPlaces({
    String? categoryID,
    int? provinceID,
    String source = 'live',
    int page = 1,
    int limit = 10,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getTrendingPlaces,
        .get,
        param: {
          if (categoryID != null) 'categoryId': categoryID,
          if (provinceID != null) 'provinceId': provinceID,
          'source': source, // live
          'page': page,
          'limit': limit,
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

  Future<Response<dynamic>?> getPeopleReviews({
    int? provinceID,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getPeopleReviews,
        .get,
        param: {
          if (provinceID != null) 'provinceId': provinceID,
          'page': page,
          'limit': limit,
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

  Future<Response<dynamic>?> getTrendingCategories({int? provinceID}) async {
    try {
      return await ApiConfig.request(
        ApiEndPoint.getTrendingCategories,
        .get,
        param: {'provinceId': provinceID},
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
