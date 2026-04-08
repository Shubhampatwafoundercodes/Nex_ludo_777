
class BetValueModel {
  BetValueModel({
    required this.id,
    required this.amount,
  });

  final dynamic id;
  final dynamic amount;

  factory BetValueModel.fromJson(Map<String, dynamic> json){
    return BetValueModel(
      id: json["id"],
      amount: json["amount"],
    );
  }

}
