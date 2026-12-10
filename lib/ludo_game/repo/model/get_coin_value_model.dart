class GetCoinValueModel {
  GetCoinValueModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.coins,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String? name;
  final dynamic amount;
  final dynamic coins;
  final dynamic isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory GetCoinValueModel.fromJson(Map<String, dynamic> json) {
    return GetCoinValueModel(
      id: json["id"] != null ? int.tryParse(json["id"].toString()) : null,
      name: json["name"]?.toString(),
      amount: json["amount"],
      coins: json["coins"],
      isActive: json["is_active"],
      createdAt: json["created_at"] != null ? DateTime.tryParse(json["created_at"].toString()) : null,
      updatedAt: json["updated_at"] != null ? DateTime.tryParse(json["updated_at"].toString()) : null,
    );
  }
}
