class BannerModel {
  final int id;
  final String title;
  final String imageUrl;
  final String? redirectUrl;
  final String position;
  final int isActive;
  final String status;

  BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.redirectUrl,
    required this.position,
    required this.isActive,
    required this.status,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json["id"] is int ? json["id"] : int.tryParse(json["id"]?.toString() ?? '0') ?? 0,
      title: json["title"]?.toString() ?? '',
      imageUrl: json["image_url"]?.toString() ?? '',
      redirectUrl: json["redirect_url"]?.toString(),
      position: json["position"]?.toString() ?? 'home_bottom',
      isActive: json["is_active"] is int ? json["is_active"] : int.tryParse(json["is_active"]?.toString() ?? '1') ?? 1,
      status: json["status"]?.toString() ?? 'active',
    );
  }
}
