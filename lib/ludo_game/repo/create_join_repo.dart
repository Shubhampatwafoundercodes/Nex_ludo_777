import 'package:flutter/foundation.dart';
import 'package:ludo_game/ludo_game/helper/network/base_api_services.dart';
import 'package:ludo_game/ludo_game/helper/network/network_api_services.dart';
import 'package:ludo_game/ludo_game/res/api_urls.dart';

class CreateJoinRepo{

final BaseApiServices _apiServices =NetworkApiServices();

  Future<dynamic> createRoomApi(dynamic data) async {
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.createRoomUrl, data);
      return res;
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during createRoomApi: $e');
      }
      rethrow;
    }
  }


  Future<dynamic> joinRoomApi(dynamic data) async {
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.createRoomUrl, data);
      return res;
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during JoinRoomApi: $e');
      }
      rethrow;
    }
  }


}