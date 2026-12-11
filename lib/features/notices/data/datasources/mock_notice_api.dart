import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class MockNoticeApi {
  final Dio _dio;

  MockNoticeApi() : _dio = Dio() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            await Future<void>.delayed(const Duration(seconds: 5));
            final data = await rootBundle.loadString(
              'assets/data/notices.json',
            );
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: jsonDecode(data),
              ),
            );
          } catch (error) {
            handler.reject(DioException(requestOptions: options, error: error));
          }
        },
      ),
    );
  }

  Future<List<dynamic>> fetchNotices() async {
    final response = await _dio.get<dynamic>('asset://notices');
    return response.data as List<dynamic>;
  }
}
