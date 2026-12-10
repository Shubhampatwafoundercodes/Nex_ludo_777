class TransactionHistoryModel {
  TransactionHistoryModel({
    required this.transactions,
    required this.meta,
  });

  final List<Transaction> transactions;
  final Meta? meta;

  factory TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryModel(
      transactions: json["transactions"] is List
          ? List<Transaction>.from(
              (json["transactions"] as List).map((x) => Transaction.fromJson(x as Map<String, dynamic>)))
          : [],
      meta: json["meta"] is Map<String, dynamic> ? Meta.fromJson(json["meta"]) : null,
    );
  }
}

class Meta {
  Meta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int? page;
  final int? limit;
  final int? total;
  final int? totalPages;

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      page: json["page"] != null ? int.tryParse(json["page"].toString()) : null,
      limit: json["limit"] != null ? int.tryParse(json["limit"].toString()) : null,
      total: json["total"] != null ? int.tryParse(json["total"].toString()) : null,
      totalPages: json["total_pages"] != null ? int.tryParse(json["total_pages"].toString()) : null,
    );
  }
}

class Transaction {
  Transaction({
    required this.id,
    required this.userId,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountType,
    required this.type,
    required this.referenceId,
    required this.createdAt,
  });

  final int? id;
  final int? userId;
  final String? title;
  final String? subtitle;
  final String? amount;
  final String? amountType;
  final String? type;
  final dynamic referenceId;
  final dynamic createdAt;

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json["id"] != null ? int.tryParse(json["id"].toString()) : null,
      userId: json["user_id"] != null ? int.tryParse(json["user_id"].toString()) : null,
      title: json["title"]?.toString(),
      subtitle: json["subtitle"]?.toString(),
      amount: json["amount"]?.toString(),
      amountType: json["amount_type"]?.toString(),
      type: json["type"]?.toString(),
      referenceId: json["reference_id"],
      createdAt: json["created_at"] != null ? DateTime.tryParse(json["created_at"].toString()) : null,
    );
  }
}
