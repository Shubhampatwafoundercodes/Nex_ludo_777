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
    this.userId,
    required this.title,
    this.subtitle,
    required this.amount,
    this.amountType,
    required this.type,
    this.transactionType,
    this.status,
    this.remark,
    this.upiId,
    this.bankName,
    this.accountNumber,
    this.referenceId,
    required this.createdAt,
  });

  final int? id;
  final int? userId;
  final String? title;
  final String? subtitle;
  final String? amount;
  final String? amountType;
  final String? type;
  final String? transactionType;
  final String? status;
  final String? remark;
  final String? upiId;
  final String? bankName;
  final String? accountNumber;
  final dynamic referenceId;
  final DateTime? createdAt;

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final titleStr = json["title"]?.toString() ?? json["transaction_type"]?.toString() ?? "Transaction";
    final typeStr = json["type"]?.toString() ?? (titleStr.toLowerCase().contains("withdraw") ? "debit" : "credit");
    final dtStr = json["date_time"]?.toString() ?? json["created_at"]?.toString();

    return Transaction(
      id: json["id"] != null ? int.tryParse(json["id"].toString()) : null,
      userId: json["user_id"] != null ? int.tryParse(json["user_id"].toString()) : null,
      title: titleStr,
      subtitle: json["subtitle"]?.toString() ?? json["remark"]?.toString() ?? json["upi_id"]?.toString(),
      amount: json["amount"]?.toString() ?? "0",
      amountType: json["amount_type"]?.toString() ?? "amount",
      type: typeStr,
      transactionType: json["transaction_type"]?.toString(),
      status: json["status"]?.toString(),
      remark: json["remark"]?.toString(),
      upiId: json["upi_id"]?.toString(),
      bankName: json["bank_name"]?.toString(),
      accountNumber: json["account_number"]?.toString(),
      referenceId: json["reference_id"],
      createdAt: dtStr != null ? DateTime.tryParse(dtStr) : null,
    );
  }
}
