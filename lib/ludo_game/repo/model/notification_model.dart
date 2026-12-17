class NotificationResponseModel {
  final bool success;
  final String message;
  final NotificationDataModel? data;

  NotificationResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory NotificationResponseModel.fromJson(dynamic json) {
    if (json == null) {
      return NotificationResponseModel(success: false, message: 'No data');
    }

    final map = json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{};
    final success = map['success'] == true || map['success'] == 1 || map['success'] == 'true';
    final message = map['message']?.toString() ?? '';

    dynamic rawData = map['data'] ?? map;
    NotificationDataModel? parsedData;

    if (rawData != null && rawData is Map) {
      parsedData = NotificationDataModel.fromJson(rawData);
    }

    return NotificationResponseModel(
      success: success || parsedData != null,
      message: message,
      data: parsedData,
    );
  }
}

class NotificationDataModel {
  final int unreadCount;
  final List<NotificationItemModel> alerts;
  final List<NotificationItemModel> activity;
  final NotificationMetaGroupModel? meta;

  NotificationDataModel({
    required this.unreadCount,
    required this.alerts,
    required this.activity,
    this.meta,
  });

  factory NotificationDataModel.fromJson(dynamic json) {
    if (json == null || json is! Map) {
      return NotificationDataModel(
        unreadCount: 0,
        alerts: [],
        activity: [],
      );
    }

    final map = Map<String, dynamic>.from(json);

    var alertsList = <NotificationItemModel>[];
    if (map['alerts'] != null && map['alerts'] is List) {
      alertsList = (map['alerts'] as List)
          .where((i) => i != null && i is Map)
          .map((i) => NotificationItemModel.fromJson(Map<String, dynamic>.from(i as Map)))
          .toList();
    }

    var activityList = <NotificationItemModel>[];
    if (map['activity'] != null && map['activity'] is List) {
      activityList = (map['activity'] as List)
          .where((i) => i != null && i is Map)
          .map((i) => NotificationItemModel.fromJson(Map<String, dynamic>.from(i as Map)))
          .toList();
    }

    return NotificationDataModel(
      unreadCount: map['unread_count'] is num ? (map['unread_count'] as num).toInt() : 0,
      alerts: alertsList,
      activity: activityList,
      meta: map['meta'] != null && map['meta'] is Map
          ? NotificationMetaGroupModel.fromJson(Map<String, dynamic>.from(map['meta'] as Map))
          : null,
    );
  }
}

class NotificationMetaGroupModel {
  final int? limit;
  final int? offset;
  final NotificationTabMetaModel? alertsMeta;
  final NotificationTabMetaModel? activityMeta;

  NotificationMetaGroupModel({
    this.limit,
    this.offset,
    this.alertsMeta,
    this.activityMeta,
  });

  factory NotificationMetaGroupModel.fromJson(dynamic json) {
    if (json == null || json is! Map) return NotificationMetaGroupModel();
    final map = Map<String, dynamic>.from(json);

    return NotificationMetaGroupModel(
      limit: map['limit'] is num ? (map['limit'] as num).toInt() : null,
      offset: map['offset'] is num ? (map['offset'] as num).toInt() : null,
      alertsMeta: map['alerts'] != null && map['alerts'] is Map
          ? NotificationTabMetaModel.fromJson(Map<String, dynamic>.from(map['alerts'] as Map))
          : null,
      activityMeta: map['activity'] != null && map['activity'] is Map
          ? NotificationTabMetaModel.fromJson(Map<String, dynamic>.from(map['activity'] as Map))
          : null,
    );
  }
}

class NotificationTabMetaModel {
  final int limit;
  final int offset;
  final int total;
  final bool hasMore;

  NotificationTabMetaModel({
    required this.limit,
    required this.offset,
    required this.total,
    required this.hasMore,
  });

  factory NotificationTabMetaModel.fromJson(dynamic json) {
    if (json == null || json is! Map) {
      return NotificationTabMetaModel(limit: 10, offset: 0, total: 0, hasMore: false);
    }
    final map = Map<String, dynamic>.from(json);

    return NotificationTabMetaModel(
      limit: map['limit'] is num ? (map['limit'] as num).toInt() : 10,
      offset: map['offset'] is num ? (map['offset'] as num).toInt() : 0,
      total: map['total'] is num ? (map['total'] as num).toInt() : 0,
      hasMore: map['has_more'] == true || map['has_more'] == 1 || map['has_more'] == 'true',
    );
  }
}

class NotificationItemModel {
  final int? id;
  final int? userId;
  final String? category;
  final String? type;
  final String? title;
  final String? message;
  final String? subtitle;
  final dynamic data;
  final bool isRead;
  final String? createdAt;
  final String? timeAgo;

  NotificationItemModel({
    this.id,
    this.userId,
    this.category,
    this.type,
    this.title,
    this.message,
    this.subtitle,
    this.data,
    this.isRead = false,
    this.createdAt,
    this.timeAgo,
  });

  factory NotificationItemModel.fromJson(dynamic json) {
    if (json == null || json is! Map) {
      return NotificationItemModel();
    }

    final map = Map<String, dynamic>.from(json);

    return NotificationItemModel(
      id: map['id'] is num ? (map['id'] as num).toInt() : null,
      userId: map['user_id'] is num ? (map['user_id'] as num).toInt() : null,
      category: map['category']?.toString(),
      type: map['type']?.toString(),
      title: map['title']?.toString() ?? '',
      message: map['message']?.toString() ?? '',
      subtitle: map['subtitle']?.toString() ?? '',
      data: map['data'],
      isRead: map['is_read'] == true || map['is_read'] == 1 || map['is_read'] == 'true',
      createdAt: map['created_at']?.toString(),
      timeAgo: map['time_ago']?.toString() ?? '',
    );
  }

  /// Helper to get room code from `data` if present
  String? get roomCode {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data as Map);
      return map['roomCode']?.toString() ?? map['room_code']?.toString();
    }
    return null;
  }

  /// Helper to get game ID from `data` if present
  int? get gameId {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data as Map);
      final val = map['gameId'] ?? map['game_id'];
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val);
    }
    return null;
  }

  /// Helper to check if match was won from `data`
  bool? get isWon {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data as Map);
      return map['won'] == true || map['won'] == 1 || map['won'] == 'true';
    }
    return null;
  }
}
