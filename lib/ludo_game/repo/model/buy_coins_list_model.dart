class BetValueModel {
  BetValueModel({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool? success;
  final String? message;
  final List<Datum> data;

  factory BetValueModel.fromJson(Map<String, dynamic> json){
    return BetValueModel(
      success: json["success"],
      message: json["message"],
      data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );
  }

}

class Datum {
  Datum({
    required this.id,
    required this.amount,
  });

  final int? id;
  final String? amount;

  factory Datum.fromJson(Map<String, dynamic> json){
    return Datum(
      id: json["id"],
      amount: json["amount"],
    );
  }

}
