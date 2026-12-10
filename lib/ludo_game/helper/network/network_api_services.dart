// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ludo_game/ludo_game/helper/app_exception.dart';
import 'package:ludo_game/ludo_game/helper/network/base_api_services.dart';
import 'package:ludo_game/ludo_game/ui/login_screen.dart';
import 'package:ludo_game/main.dart'; // navigatorKey, globalUserProvider, globalAuthProvider

class NetworkApiServices extends BaseApiServices {

  // ── Token Bearer header ──
  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    };
    final token = globalUserProvider?.token;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      if (kDebugMode) print('🔑 Token: Bearer $token');
    }
    return headers;
  }

  // ── GET ──
  @override
  Future<dynamic> getGetApiResponse(String url,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      // Query params URL mein add karo agar hain
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 GET: $uri');

      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── POST ──
  @override
  Future<dynamic> getPostApiResponse(String url, dynamic data,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 POST: $uri | body: $data');

      final response = await http
          .post(uri, headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 10));

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── PUT ──
  @override
  Future<dynamic> getPutApiResponse(String url, dynamic data,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 PUT: $uri');

      final response = await http
          .put(uri, headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 10));

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── PATCH ──
  @override
  Future<dynamic> getPatchApiResponse(String url, dynamic data,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 PATCH: $uri');

      final response = await http
          .patch(uri, headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 10));

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── DELETE ──
  @override
  Future<dynamic> getDeleteApiResponse(String url,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 DELETE: $uri');

      final request = http.Request('DELETE', uri);
      request.headers.addAll(_headers);
      if (data != null) request.body = jsonEncode(data);

      final streamedResponse = await request.send()
          .timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(streamedResponse);

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── URI builder with query params ──
  Uri _buildUri(String url, Map<String, dynamic>? queryParameters) {
    final uri = Uri.parse(url);
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(
      queryParameters: queryParameters.map(
            (k, v) => MapEntry(k, v.toString()),
      ),
    );
  }

  // ── Response handler ──
  dynamic _returnRequest(http.Response response) {
    if (kDebugMode) {
      print('📥 Status: ${response.statusCode}');
      print('📥 Body: ${response.body}');
    }
    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    switch (response.statusCode) {
      case 200:
      case 201:
      case 202:
        return ApiResponse.fromMap(
          decoded,
          response.statusCode,
        );
      case 400:
      case 422:
        return ApiResponse.fromMap(
          decoded,
          response.statusCode,
        );
      case 401:
      case 403:
      // ✅ Token expire — logout + login screen pe auto navigate
        _handleUnauthorized();
        throw UnauthorisedException(
            'Session expired. Please login again.');

      case 404:
        throw NotFoundException(response.body.toString());

      case 409:
        throw ConflictException(response.statusCode.toString());

      case 429:
        throw TooManyRequestsException();

      case 500:
      case 502:
      case 503:
      case 504:
        throw FetchDataException('Server Error: ${response.statusCode}');

      default:
        throw FetchDataException(
            'Unexpected Error [${response.statusCode}]: ${response.body}');
    }
  }

  // ── 401 / 403 handler ──
  void _handleUnauthorized() async {
    if (kDebugMode) print('🔒 401 — Session expired, logging out...');

    // 1. Prefs clear karo
    await globalUserProvider?.logout();

    // 2. AuthProvider reset karo
    globalAuthProvider?.reset();

    // 3. Login screen pe navigate karo
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => PremiumLudoLogin()),
          (_) => false,
    );
  }
}




class ApiResponse<T> {
  final int statusCode;
  final String message;
  final T? data;
  final bool? success;

  ApiResponse({
    required this.statusCode,
    required this.message,
    this.data,
    this.success,
  });

  bool get isSuccess =>
      (statusCode == 200 || statusCode == 201 || statusCode == 202) && (success ?? true);

  factory ApiResponse.fromMap(
      dynamic map,
      int statusCode, {
        String? message,
        T Function(dynamic json)? parser,
      }) {
    if (map == null) return ApiResponse<T>(statusCode: statusCode, message: message ?? "No data found");

    if (map is ApiResponse) {
      return ApiResponse<T>(
        statusCode: map.statusCode,
        message: map.message,
        success: map.success,
        data: parser != null && map.data != null ? parser(map.data) : map.data as T?,
      );
    }

    final bool? isSuccess = (map is Map && map.containsKey('success'))
        ? (map['success'] == true || map['success'] == 1 || map['success'] == 'true')
        : null;

    final fallbackMsg = (statusCode >= 400 || isSuccess == false) ? "Failed" : "Success";
    final msg = message ??
        ((map is Map)
            ? (map['message'] ?? map['msg'] ?? fallbackMsg)
            : fallbackMsg);
    final rawData = (map is Map && map.containsKey('data')) ? map['data'] : map;

    try {
      if (parser != null && rawData != null) {
        return ApiResponse<T>(
          statusCode: statusCode,
          message: msg,
          success: isSuccess,
          data: parser(rawData),
        );
      }
      return ApiResponse<T>(
        statusCode: statusCode,
        message: msg,
        success: isSuccess,
        data: rawData as T?,
      );
    } catch (e) {
      print("❌ PARSING ERROR: $e");
      return ApiResponse<T>(
        statusCode: statusCode,
        message: "Parse Error: $e",
        success: false,
      );
    }
  }

  //
  // factory ApiResponse.fromMap(
  //     dynamic map,
  //     int statusCode, {
  //       T Function(dynamic json)? parser,
  //     })
  // {
  //   if (map == null) {
  //     return ApiResponse<T>(statusCode: statusCode, message: "No data found");
  //   }
  //
  //   // // Agar direct list hai
  //   if (map is List) {
  //     return ApiResponse<T>(
  //       statusCode: statusCode,
  //       message: "Success",
  //       data: parser != null ? parser(map) : map as T?,
  //     );
  //   }
  //   print("model data=>: $map");
  //   // print("message is: ${map['data']}");
  //   // Normal Map: {"message": "...", "data": {...}}
  //   final msg = map['message'] ?? map['msg'] ?? "Success......";
  //   final rawData = map['data'];
  //
  //   return ApiResponse<T>(
  //     statusCode: statusCode,
  //     message: msg,
  //     data: (parser != null && rawData != null)
  //         ? parser(rawData)
  //         : rawData as T?,
  //   );
  // }
}