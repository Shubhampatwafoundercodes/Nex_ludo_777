class ProfileModel {
  ProfileModel({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool? success;
  final String? message;
  final Data? data;

  factory ProfileModel.fromJson(Map<String, dynamic> json){
    return ProfileModel(
      success: json["success"],
      message: json["message"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }

}

class Data {
  Data({
    required this.id,
    required this.username,
    required this.mobile,
    required this.avatar,
    required this.coins,
    required this.wallet,
    required this.createdAt,
    required this.stats,
    required this.avatars,
  });

  final int? id;
  final String? username;
  final String? mobile;
  final String? avatar;
  final dynamic coins;
  final String? wallet;
  final DateTime? createdAt;
  final Stats? stats;
  final List<Avatar> avatars;

  factory Data.fromJson(Map<String, dynamic> json){
    return Data(
      id: json["id"],
      username: json["username"],
      mobile: json["mobile"],
      avatar: json["avatar"],
      coins: json["coins"],
      wallet: json["wallet"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      stats: json["stats"] == null ? null : Stats.fromJson(json["stats"]),
      avatars: json["avatars"] == null ? [] : List<Avatar>.from(json["avatars"]!.map((x) => Avatar.fromJson(x))),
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
    required this.isSelected,
  });

  final int? id;
  final String? name;
  final String? avatar;
  final dynamic price;
  final int? isDefault;
  final int? isSelected;

  factory Avatar.fromJson(Map<String, dynamic> json){
    return Avatar(
      id: json["id"],
      name: json["name"],
      avatar: json["avatar"],
      price: json["price"],
      isDefault: json["is_default"],
      isSelected: json["is_selected"],
    );
  }

}

class Stats {
  Stats({
    required this.totalPlayed,
    required this.totalWon,
    required this.totalLost,
    required this.winRate,
  });

  final int? totalPlayed;
  final int? totalWon;
  final int? totalLost;
  final String? winRate;

  factory Stats.fromJson(Map<String, dynamic> json){
    return Stats(
      totalPlayed: json["total_played"],
      totalWon: json["total_won"],
      totalLost: json["total_lost"],
      winRate: json["win_rate"],
    );
  }

}
