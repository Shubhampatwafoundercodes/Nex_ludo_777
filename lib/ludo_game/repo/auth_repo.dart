
import 'package:flutter/foundation.dart';
import 'package:ludo_game/ludo_game/helper/network/base_api_services.dart';
import 'package:ludo_game/ludo_game/helper/network/network_api_services.dart';
import 'package:ludo_game/ludo_game/repo/model/buy_coins_list_model.dart';
import 'package:ludo_game/ludo_game/repo/model/profile_model.dart';
import 'package:ludo_game/ludo_game/res/api_urls.dart';


class AuthRepository{
  final BaseApiServices _apiServices = NetworkApiServices();


  Future<dynamic> loginApi(dynamic data) async{
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.loginUrl, data);
      return res;
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during loginApi: $e');
      }
      rethrow;
    }
  }


  // verifyOtpApi
  Future<dynamic> verifyOtpApi(String number , String otp ) async {
    Map data={
      "mobile":number,
      "otp":otp
    };
    try {
      dynamic response =
      await _apiServices.getPostApiResponse(ApiUrls.verifyUrl,data);
      print(response);
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Error occurred during verifyOtpApi: $e');
      }
      rethrow;
    }
  }


  Future<ProfileModel> profileApi() async{
    try{
      dynamic res =
      await _apiServices.getGetApiResponse(ApiUrls.profileUrl);
      return ProfileModel.fromJson(res);
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during profileApi: $e');
      }
      rethrow;
    }
  }


  Future<BetValueModel> buyCoinsListApi() async{
    try{
      dynamic res =
      await _apiServices.getGetApiResponse(ApiUrls.betValueUrl);
      return BetValueModel.fromJson(res);
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during buyCoinsListApi: $e');
      }
      rethrow;
    }
  }



  Future<dynamic> updateProfileAPi(dynamic data) async{
    try{
      dynamic res =
      await _apiServices.getPostApiResponse(ApiUrls.updateProfileUrl,data);
      return res;
    }  catch(e) {
      if (kDebugMode) {
        print('Error occurred during updateProfileAPi: $e');
      }
      rethrow;
    }
  }


}