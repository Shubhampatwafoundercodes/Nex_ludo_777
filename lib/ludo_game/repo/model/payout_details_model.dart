class PayoutDetailsModel {
  final int? id;
  final String upiId;
  final String bankName;
  final String accountNumber;
  final String accountHolderName;
  final String ifscCode;
  final bool hasUpi;
  final bool hasBank;
  final String? updatedAt;

  PayoutDetailsModel({
    this.id,
    required this.upiId,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolderName,
    required this.ifscCode,
    required this.hasUpi,
    required this.hasBank,
    this.updatedAt,
  });

  bool get isEmpty =>
      upiId.isEmpty &&
      bankName.isEmpty &&
      accountNumber.isEmpty &&
      accountHolderName.isEmpty &&
      ifscCode.isEmpty &&
      !hasUpi &&
      !hasBank;

  bool get isNotEmpty => !isEmpty;

  factory PayoutDetailsModel.fromJson(Map<String, dynamic> json) {
    final accountId = (json['id'] as num?)?.toInt() ?? (json['account_id'] as num?)?.toInt();
    final upi = json['upi_id']?.toString().trim() ?? '';
    final bank = json['bank_name']?.toString().trim() ?? '';
    final accNo = json['account_number']?.toString().trim() ?? '';
    final holder = (json['account_holder_name'] ?? json['account_holder'])?.toString().trim() ?? '';
    final ifsc = json['ifsc_code']?.toString().trim() ?? '';

    final rawHasUpi = json['has_upi'];
    final rawHasBank = json['has_bank'];

    final bool hasUpiParsed = (rawHasUpi == true || rawHasUpi == 1 || upi.isNotEmpty);
    final bool hasBankParsed = (rawHasBank == true || rawHasBank == 1 || accNo.isNotEmpty);

    return PayoutDetailsModel(
      id: accountId,
      upiId: upi,
      bankName: bank,
      accountNumber: accNo,
      accountHolderName: holder,
      ifscCode: ifsc,
      hasUpi: hasUpiParsed,
      hasBank: hasBankParsed,
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'upi_id': upiId,
        'bank_name': bankName,
        'account_number': accountNumber,
        'account_holder_name': accountHolderName,
        'ifsc_code': ifscCode,
        'has_upi': hasUpi,
        'has_bank': hasBank,
        'updated_at': updatedAt,
      };
}
