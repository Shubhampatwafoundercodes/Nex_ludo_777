
import 'package:flutter/foundation.dart';
import 'package:nex_ludo_777/ludo_game/helper/network/base_api_services.dart';
import 'package:nex_ludo_777/ludo_game/helper/network/network_api_services.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/buy_coins_list_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/get_coin_value_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/payout_details_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/profile_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/transaction_history_model.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';
import 'package:nex_ludo_777/ludo_game/service/fcm_service.dart';


class AuthRepository{
  final BaseApiServices _apiServices = NetworkApiServices();

  Future<ApiResponse<dynamic>> loginWithPasswordApi(
      String mobile,
      String password,
      ) async {
    final fcmToken = await FcmService.getFcmToken();
    final data = <String, dynamic>{
      "mobile": mobile,
      "password": password,
      if (fcmToken != null && fcmToken.isNotEmpty) "fcm_token": fcmToken,
    };

    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.loginPasswordUrl,
        data,
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during loginWithPasswordApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> registerApi({
    required String mobile,
    required String password,
    String username = '',
    String email = '',
    String referralCode = '',
  }) async {
    final fcmToken = await FcmService.getFcmToken();
    final data = <String, dynamic>{
      "mobile": mobile,
      "password": password,
      "username": username,
      "email": email,
      if (referralCode.trim().isNotEmpty) "refer_code": referralCode.trim(),
      if (fcmToken != null && fcmToken.isNotEmpty) "fcm_token": fcmToken,
    };

    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.registerUrl,
        data,
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during registerApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> loginApi(dynamic data) async {
    try {
      final fcmToken = await FcmService.getFcmToken();
      final body = data is Map<String, dynamic>
          ? Map<String, dynamic>.from(data)
          : <String, dynamic>{};
      if (fcmToken != null && fcmToken.isNotEmpty) body["fcm_token"] = fcmToken;

      final response =
      await _apiServices.getPostApiResponse(ApiUrls.loginUrl, body);

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during loginApi: $e');
      }
      rethrow;
    }
  }

  // verifyOtpApi
  Future<ApiResponse<dynamic>> verifyOtpApi(
      String number,
      String otp,
      ) async {
    final fcmToken = await FcmService.getFcmToken();
    final data = <String, dynamic>{
      "mobile": number,
      "otp": otp,
      if (fcmToken != null && fcmToken.isNotEmpty) "fcm_token": fcmToken,
    };

    try {
      final response =
      await _apiServices.getPostApiResponse(ApiUrls.verifyUrl, data);

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during verifyOtpApi: $e');
      }
      rethrow;
    }
  }
  Future<ApiResponse<ProfileModel>> profileApi() async {
    final response =
    await _apiServices.getGetApiResponse(ApiUrls.profileUrl);

    return ApiResponse.fromMap(
      response.data,
      response.statusCode,
      parser: (json) => ProfileModel.fromJson(json),
    );
  }

  Future<ApiResponse<List<BetValueModel>>> buyCoinsListApi() async {
    final response =
    await _apiServices.getGetApiResponse(ApiUrls.betValueUrl);

    return ApiResponse.fromMap(
      response.data,
      response.statusCode,
      parser: (json) => (json as List? ?? [])
          .map((e) => BetValueModel.fromJson(e))
          .toList(),
    );
  }



  Future<ApiResponse<List<GetCoinValueModel>>> getCoinsValueApi() async {
    final response =
    await _apiServices.getGetApiResponse(ApiUrls.getCoinsValueUrl);

    return ApiResponse.fromMap(
      response.data,
      response.statusCode,
      parser: (json) => (json as List? ?? [])
          .map((e) => GetCoinValueModel.fromJson(e))
          .toList(),
    );
  }
  Future<ApiResponse<dynamic>> updateProfileAPi(dynamic data) async {
    try {
      final response = await _apiServices.getPutApiResponse(
        ApiUrls.updateProfileUrl,
        data,
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during updateProfileAPi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> addCoinsApi(dynamic data) async {
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.addCoinsUrl,
        data,
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during addCoinsApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> getAllSettingsApi() async {
    try {
      final response = await _apiServices.getGetApiResponse(
        ApiUrls.getAllSettingsUrl,
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during getAllSettingsApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> getBannersApi() async {
    try {
      final response = await _apiServices.getGetApiResponse(
        ApiUrls.getBannersUrl,
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during getBannersApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> getTournamentsApi({String type = '2P'}) async {
    try {
      final response = await _apiServices.getGetApiResponse(
        '${ApiUrls.apiVerifyUrl}game/tournaments?type=$type',
      );

      if (response is ApiResponse) return response;

      return ApiResponse.fromMap(
        response,
        200,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during getTournamentsApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<PayoutDetailsModel>> getPayoutDetailsApi() async {
    try {
      final response = await _apiServices.getGetApiResponse(
        ApiUrls.payoutDetailsUrl,
      );

      if (response is ApiResponse<PayoutDetailsModel>) return response;

      return ApiResponse.fromMap(
        response,
        200,
        parser: (json) => PayoutDetailsModel.fromJson(
          json is Map<String, dynamic>
              ? json
              : (json is List && json.isNotEmpty && json.first is Map)
                  ? json.first as Map<String, dynamic>
                  : {},
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during getPayoutDetailsApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<PayoutDetailsModel>> savePayoutDetailsApi(dynamic data) async {
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.payoutDetailsUrl,
        data,
      );

      if (response is ApiResponse<PayoutDetailsModel>) return response;

      return ApiResponse.fromMap(
        response,
        200,
        parser: (json) => PayoutDetailsModel.fromJson(
          json is Map<String, dynamic>
              ? json
              : (json is List && json.isNotEmpty && json.first is Map)
                  ? json.first as Map<String, dynamic>
                  : {},
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error during savePayoutDetailsApi: $e');
      }
      rethrow;
    }
  }

  // ── Apply Coupon API ──
  Future<ApiResponse<dynamic>> applyCouponApi({
    required String couponCode,
    required int amount,
  }) async
  {
    final data = {
      "coupon_code": couponCode,
      "amount": amount,
    };
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.applyCouponUrl,
        data,
      );
      if (response is ApiResponse) return response;
      return ApiResponse.fromMap(response, 200);
    } catch (e) {
      if (kDebugMode) print('Error in applyCouponApi: $e');
      rethrow;
    }
  }

  // ── Get Payment Methods API ──
  Future<ApiResponse<dynamic>> getPaymentMethodsApi() async {
    try {
      final response = await _apiServices.getGetApiResponse(
        ApiUrls.paymentMethodsUrl,
      );
      if (response is ApiResponse) return response;
      return ApiResponse.fromMap(response, 200);
    } catch (e) {
      if (kDebugMode) print('Error in getPaymentMethodsApi: $e');
      rethrow;
    }
  }

  // ── Submit Deposit API ──
  Future<ApiResponse<dynamic>> submitDepositApi({
    required int amount,
    required String screenshotBase64,
    String? couponCode,
  }) async {
    final data = <String, dynamic>{
      "amount": amount,
      "screenshot": screenshotBase64,
      if (couponCode != null && couponCode.isNotEmpty) "coupon_code": couponCode,
    };
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.submitDepositUrl,
        data,
      );
      if (response is ApiResponse) return response;
      return ApiResponse.fromMap(response, 200);
    } catch (e) {
      if (kDebugMode) print('Error in submitDepositApi: $e');
      rethrow;
    }
  }

  // ── Game History API ──
  Future<ApiResponse<dynamic>> getGameHistoryApi({
    int limit = 20,
    int offset = 0,
    String status = "all",
  }) async {
    final url = "${ApiUrls.apiVerifyUrl}game/history?limit=$limit&offset=$offset&status=$status";
    try {
      final response = await _apiServices.getGetApiResponse(url);
      if (response is ApiResponse) return response;
      return ApiResponse.fromMap(response, 200);
    } catch (e) {
      if (kDebugMode) print('Error in getGameHistoryApi: $e');
      rethrow;
    }
  }

  // ── Transaction History API ──
  Future<ApiResponse<TransactionHistoryModel>> getTransactionHistoryApi({
    String page = '1',
    String limit = '20',
  }) async {
    try {
      final response = await _apiServices.getGetApiResponse(ApiUrls.transactionHistoryUrl);
      if (response is ApiResponse<TransactionHistoryModel>) return response;
      return ApiResponse.fromMap(
        response,
        200,
        parser: (json) => TransactionHistoryModel.fromJson(
          json is Map<String, dynamic>
              ? (json['data'] is Map ? json['data'] as Map<String, dynamic> : json)
              : {},
        ),
      );
    } catch (e) {
      if (kDebugMode) print('Error in getTransactionHistoryApi: $e');
      rethrow;
    }
  }

  // ── Submit Withdraw API ──
  Future<ApiResponse<dynamic>> submitWithdrawApi({
    required int amount,
    int? accountId,
  }) async {
    final data = <String, dynamic>{
      "amount": amount,
      if (accountId != null && accountId > 0) "account_id": accountId,
    };
    try {
      final response = await _apiServices.getPostApiResponse(ApiUrls.withdrawUrl, data);
      if (response is ApiResponse) return response;
      return ApiResponse.fromMap(response, 200);
    } catch (e) {
      if (kDebugMode) print('Error in submitWithdrawApi: $e');
      rethrow;
    }
  }

  // ── Change Password API ──
  Future<ApiResponse<dynamic>> changePasswordApi({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final data = <String, dynamic>{
      "old_password": oldPassword,
      "new_password": newPassword,
      "confirm_password": confirmPassword,
    };
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.changePasswordUrl,
        data,
      );
      if (response is ApiResponse) return response;
      return ApiResponse.fromMap(response, 200);
    } catch (e) {
      if (kDebugMode) print('Error in changePasswordApi: $e');
      rethrow;
    }
  }

}