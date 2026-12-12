import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class MockNoticeApi {
  MockNoticeApi({this.loadDelay = const Duration(seconds: 5)})
    : _dio = Dio(BaseOptions(baseUrl: 'https://notice101.mock')) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            if (options.method == 'GET') {
              await Future<void>.delayed(loadDelay);
              if (_failNextLoad) {
                _failNextLoad = false;
                throw DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                  message: 'Mock load failure',
                );
              }
              await _ensureLoaded();
              final unreadOnly = options.queryParameters['filter'] == 'unread';
              final returnEmpty = _returnEmptyNextLoad;
              _returnEmptyNextLoad = false;
              final notices = returnEmpty
                  ? <Map<String, dynamic>>[]
                  : _notices!
                        .where(
                          (notice) => !unreadOnly || notice['is_read'] == false,
                        )
                        .toList();
              handler.resolve(
                Response<dynamic>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'server_time': DateTime.now().toIso8601String(),
                    'notices': notices,
                  },
                ),
              );
              return;
            }

            if (options.method == 'POST') {
              await Future<void>.delayed(const Duration(milliseconds: 180));
              if (_failNextSave) {
                _failNextSave = false;
                throw DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                  message: 'Mock save failure',
                );
              }
              await _ensureLoaded();
              final segments = options.uri.pathSegments;
              if (options.uri.path == '/notices/read-all') {
                final unread = _notices!
                    .where((notice) => notice['is_read'] == false)
                    .toList();
                for (final notice in unread) {
                  notice['is_read'] = true;
                }
                handler.resolve(
                  Response<dynamic>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {'updated': unread.length},
                  ),
                );
                return;
              }
              if (segments.length == 3 &&
                  segments[0] == 'notices' &&
                  segments[2] == 'read') {
                final matches = _notices!
                    .where((notice) => notice['id'] == segments[1])
                    .toList();
                if (matches.isNotEmpty) {
                  matches.single['is_read'] = true;
                }
                handler.resolve(
                  Response<dynamic>(
                    requestOptions: options,
                    statusCode: matches.isEmpty ? 404 : 200,
                    data: {'id': segments[1], 'is_read': true},
                  ),
                );
                return;
              }
            }

            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                message: 'Unsupported mock endpoint',
              ),
            );
          } catch (error) {
            handler.reject(
              error is DioException
                  ? error
                  : DioException(requestOptions: options, error: error),
            );
          }
        },
      ),
    );
  }

  final Dio _dio;
  final Duration loadDelay;
  List<Map<String, dynamic>>? _notices;
  bool _failNextLoad = false;
  bool _failNextSave = false;
  bool _returnEmptyNextLoad = false;

  void failNextLoadOnce() => _failNextLoad = true;
  void failNextSaveOnce() => _failNextSave = true;
  void returnEmptyNextLoadOnce() => _returnEmptyNextLoad = true;

  Future<void> _ensureLoaded() async {
    if (_notices != null) return;
    final payload = jsonDecode(
      await rootBundle.loadString('assets/data/notices.json'),
    ) as Map<String, dynamic>;
    final values = payload['notices'] as List<dynamic>;
    _notices = values
        .map((value) => Map<String, dynamic>.from(value as Map))
        .toList();
  }

  Future<Map<String, dynamic>> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return response.data!;
  }

  Future<void> markAsRead(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _dio.post<Map<String, dynamic>>('/notices/read-all');
  }
}
