import 'package:flutter/foundation.dart';
import 'package:nex_ludo_777/ludo_game/helper/network/base_api_services.dart';
import 'package:nex_ludo_777/ludo_game/helper/network/network_api_services.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/notification_model.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';

class NotificationRepository {
  final BaseApiServices _apiServices = NetworkApiServices();

  Future<NotificationResponseModel> getNotifications({
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      final response = await _apiServices.getGetApiResponse(
        ApiUrls.notificationsUrl,
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (kDebugMode) {
        print('🔔 Notification API Response: $response');
      }

      if (response is ApiResponse) {
        final dataPayload = response.data;
        if (dataPayload != null) {
          final parsed = NotificationResponseModel.fromJson(dataPayload);
          // If response.isSuccess is true, force success to true on parsed
          return NotificationResponseModel(
            success: response.isSuccess || parsed.success,
            message: response.message,
            data: parsed.data,
          );
        } else {
          return NotificationResponseModel(
            success: response.isSuccess,
            message: response.message,
            data: null,
          );
        }
      } else if (response is Map) {
        return NotificationResponseModel.fromJson(response);
      } else {
        return NotificationResponseModel(
          success: false,
          message: 'Invalid response format',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching notifications: $e');
      }
      rethrow;
    }
  }
}
