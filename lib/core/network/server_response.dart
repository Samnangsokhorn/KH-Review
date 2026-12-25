import 'package:dio/dio.dart';
import 'package:travel_project/core/widgets/toast/failed_request_toast.dart';
import 'package:travel_project/core/widgets/loader/dialog_loader.dart';

extension ExServerResponse on Response<dynamic>? {
  void handle({
    void Function(Map<String, dynamic> data)? onSuccess,
    void Function(int statusCode, Map<String, dynamic> data)? onFailed,
    bool hideLoader = true,
  }) {
    if (hideLoader) DialogLoader.hide();

    final response = this;
    final statusCode = response?.statusCode ?? 0;

    if (response == null) {
      _handleFailure(0, {'message': 'No response from server'}, onFailed);
      return;
    }

    final data = _parseData(response.data);

    if (data == null) {
      _handleFailure(statusCode, {
        'message': 'Invalid server response format',
      }, onFailed);
      return;
    }

    if (statusCode >= 200 && statusCode < 300) {
      onSuccess?.call(data);
      return;
    }

    _handleFailure(statusCode, data, onFailed);
  }

  Map<String, dynamic>? _parseData(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      try {
        return Map<String, dynamic>.from(value);
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  void _handleFailure(
    int statusCode,
    Map<String, dynamic> data,
    void Function(int, Map<String, dynamic>)? onFailed,
  ) {
    if (onFailed != null) {
      onFailed(statusCode, data);
      return;
    }

    FailedRequestToast.show(data, isError: true);
  }
}
