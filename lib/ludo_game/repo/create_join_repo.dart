import 'package:flutter/foundation.dart';
import 'package:nex_ludo_777/ludo_game/helper/network/base_api_services.dart';
import 'package:nex_ludo_777/ludo_game/helper/network/network_api_services.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';

class CreateJoinRepo{

final BaseApiServices _apiServices =NetworkApiServices();

  Future<ApiResponse<dynamic>> createRoomApi(dynamic data) async {
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.createRoomUrl, data);
      return ApiResponse.fromMap(
        res.data,
        res.statusCode,
      );
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during createRoomApi: $e');
      }
      rethrow;
    }
  }


  Future<ApiResponse<dynamic>> joinRoomApi(dynamic data) async {
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.joinRoomUrl, data);
      return ApiResponse.fromMap(
        res.data,
        res.statusCode,
      );
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during JoinRoomApi: $e');
      }
      rethrow;
    }
  }


  Future<ApiResponse<dynamic>> cancelRoomApi(dynamic data) async {
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.cancelRoomUrl, data);
      return ApiResponse(statusCode: res.statusCode, message: res.message);
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during cancelRoomApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> joinMatchmakingApi(dynamic data) async {
    try {
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.joinMatchmakingUrl, data);
      return ApiResponse.fromMap(
        res.data,
        res.statusCode,
      );
    } catch(e) {
      if (kDebugMode) {
        print('Error occurred during joinMatchmakingApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> cancelMatchmakingApi(dynamic data) async {
    try {
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.cancelMatchmakingUrl, data);
      return ApiResponse(statusCode: res.statusCode, message: res.message);
    } catch(e) {
      if (kDebugMode) {
        print('Error occurred during cancelMatchmakingApi: $e');
      }
      rethrow;
    }
  }




}