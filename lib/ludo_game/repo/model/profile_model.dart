class ProfileModel {
  ProfileModel({
    required this.id,
    this.uniqueUid,
    required this.username,
    required this.mobile,
    required this.avatar,
    required this.coins,
    required this.wallet,
    this.referralCode,
    this.friendsJoined = 0,
    this.totalEarned = 0,
    required this.createdAt,
    required this.stats,
    required this.avatars,
    this.activeMatch,
  });

  final int? id;
  final String? uniqueUid;
  final String? username;
  final String? mobile;
  final String? avatar;
  final dynamic coins;
  final String? wallet;
  final String? referralCode;
  final int friendsJoined;
  final num totalEarned;
  final DateTime? createdAt;
  final Stats? stats;
  final List<Avatar> avatars;
  final ActiveMatchModel? activeMatch;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final referralMap = json['referral'] is Map<String, dynamic> ? json['referral'] as Map<String, dynamic> : {};
    final refCode = json['referral_code']?.toString() ?? referralMap['referral_code']?.toString();
    final fJoined = (json['friends_joined'] as num?)?.toInt() ?? (referralMap['friends_joined'] as num?)?.toInt() ?? 0;
    final tEarned = (json['total_earned'] as num?) ?? (referralMap['total_earned'] as num?) ?? 0;

    return ProfileModel(
      id: json["id"] != null ? int.tryParse(json["id"].toString()) : null,
      uniqueUid: json["unique_uid"]?.toString(),
      username: json["username"]?.toString(),
      mobile: json["mobile"]?.toString(),
      avatar: json["avatar"]?.toString(),
      coins: json["coins"],
      wallet: json["wallet"]?.toString(),
      referralCode: refCode,
      friendsJoined: fJoined,
      totalEarned: tEarned,
      createdAt: json["created_at"] != null
          ? DateTime.tryParse(json["created_at"].toString())
          : null,
      stats: json["stats"] is Map<String, dynamic>
          ? Stats.fromJson(json["stats"] as Map<String, dynamic>)
          : null,
      activeMatch: json["active_match"] is Map<String, dynamic>
          ? ActiveMatchModel.fromJson(json["active_match"] as Map<String, dynamic>)
          : null,
      avatars: (json["avatars"] is List && (json["avatars"] as List).isNotEmpty)
          ? List<Avatar>.from(
              (json["avatars"] as List).map((x) => Avatar.fromJson(x as Map<String, dynamic>)))
          : (json["allAvatars"] is List && (json["allAvatars"] as List).isNotEmpty)
              ? List<Avatar>.from(
                  (json["allAvatars"] as List).map((x) => Avatar.fromJson(x as Map<String, dynamic>)))
              : (json["data"] is Map && json["data"]["avatars"] is List)
                  ? List<Avatar>.from(
                      (json["data"]["avatars"] as List).map((x) => Avatar.fromJson(x as Map<String, dynamic>)))
                  : [],
    );
  }
}

class ActiveMatchModel {
  final bool hasActiveMatch;
  final String? roomCode;
  final String? status;
  final int? gameId;
  final String? mode;
  final num? betAmount;

  ActiveMatchModel({
    required this.hasActiveMatch,
    this.roomCode,
    this.status,
    this.gameId,
    this.mode,
    this.betAmount,
  });

  factory ActiveMatchModel.fromJson(Map<String, dynamic> json) {
    return ActiveMatchModel(
      hasActiveMatch: json['has_active_match'] == true || json['hasActiveMatch'] == true,
      roomCode: json['room_code']?.toString() ?? json['roomCode']?.toString(),
      status: json['status']?.toString(),
      gameId: (json['game_id'] as num?)?.toInt() ?? (json['gameId'] as num?)?.toInt(),
      mode: json['mode']?.toString(),
      betAmount: json['bet_amount'] as num?,
    );
  }
}

class Avatar {
  Avatar({
    required this.id,
    required this.name,
    required this.avatar,
    required this.price,
    required this.isDefault,
    this.isPurchased,
    required this.isSelected,
  });

  final int? id;
  final String? name;
  final String? avatar;
  final dynamic price;
  final int? isDefault;
  final int? isPurchased;
  final int? isSelected;

  bool get isAlreadyPurchased {
    final purchased = (isPurchased == 1);
    final def = (isDefault == 1);
    final p = num.tryParse(price?.toString() ?? '0') ?? 0;
    return purchased || def || p <= 0;
  }

  factory Avatar.fromJson(Map<String, dynamic> json) {
    return Avatar(
      id: json["id"] != null ? int.tryParse(json["id"].toString()) : null,
      name: json["name"]?.toString(),
      avatar: json["avatar"]?.toString(),
      price: json["price"],
      isDefault: json["is_default"] == null
          ? 0
          : int.tryParse(json["is_default"].toString()) ?? 0,
      isPurchased: json["is_purchased"] == null
          ? 0
          : int.tryParse(json["is_purchased"].toString()) ?? 0,
      isSelected: json["is_selected"] == null
          ? 0
          : int.tryParse(json["is_selected"].toString()) ?? 0,
    );
  }
}

class Stats {
  Stats({
    required this.totalPlayed,
    required this.totalWon,
    required this.totalLost,
    required this.winRate,
    required this.level,
  });

  final dynamic totalPlayed;
  final dynamic totalWon;
  final dynamic totalLost;
  final dynamic winRate;
  final dynamic level;

  factory Stats.fromJson(Map<String, dynamic> json) {
    return Stats(
      totalPlayed: json["total_played"],
      totalWon: json["total_won"],
      totalLost: json["total_lost"],
      winRate: json["win_rate"]?.toString(),
      level: json["level"],
    );
  }
}
