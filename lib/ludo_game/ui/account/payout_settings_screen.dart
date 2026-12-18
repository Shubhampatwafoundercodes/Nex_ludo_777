import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class PayoutSettingsScreen extends StatefulWidget {
  const PayoutSettingsScreen({super.key});

  @override
  State<PayoutSettingsScreen> createState() => _PayoutSettingsScreenState();
}

class _PayoutSettingsScreenState extends State<PayoutSettingsScreen> {
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _accountHolderController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();

  bool _isSaving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchPayoutDetails();
    });
  }

  @override
  void dispose() {
    _upiController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  void _populateFromProfile(ProfileProvider profile) {
    if (_initialized) return;
    if (profile.hasPayoutDetails) {
      _upiController.text = profile.savedUpiId;
      _bankNameController.text = profile.savedBankName;
      _accountNumberController.text = profile.savedAccountNumber;
      _accountHolderController.text = profile.savedAccountHolderName;
      _ifscController.text = profile.savedIfscCode;
      _initialized = true;
    }
  }

  Future<void> _savePayoutDetails() async {
    final upi = _upiController.text.trim();
    final bank = _bankNameController.text.trim();
    final accNo = _accountNumberController.text.trim();
    final holder = _accountHolderController.text.trim();
    final ifsc = _ifscController.text.trim().toUpperCase();

    if (upi.isEmpty && (bank.isEmpty || accNo.isEmpty || holder.isEmpty || ifsc.isEmpty)) {
      AppToast.showError(context, 'Please fill in complete UPI or Bank account details');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final profile = context.read<ProfileProvider>();
    final body = {
      "upi_id": upi,
      "bank_name": bank,
      "account_number": accNo,
      "account_holder_name": holder,
      "ifsc_code": ifsc,
    };

    final success = await profile.savePayoutDetails(context, body);

    if (!mounted) return;
    setState(() {
      _isSaving = false;
    });

    if (success) {
      _initialized = true;
    }
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF8C96AB),
        fontSize: 11.5,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
        fontFamily: 'Poppins',
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required bool isLocked,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isLocked ? const Color(0xFFF0FDF4) : const Color(0xFFF6F8FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isLocked ? const Color(0xFF22C55E) : const Color(0xFFEDF2F7),
          width: isLocked ? 1.5 : 1.0,
        ),
      ),
      child: TextField(
        controller: controller,
        enabled: !isLocked,
        readOnly: isLocked,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        style: TextStyle(
          color: isLocked ? const Color(0xFF14532D) : const Color(0xFF1E2640),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFFB8C2D8),
            fontSize: 14,
            fontWeight: FontWeight.normal,
            fontFamily: 'Poppins',
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    _populateFromProfile(profile);
    final isLocked = profile.hasPayoutDetails;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Navigation Bar ─────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF1E2640),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Add / View Bank Account",
                    style: TextStyle(
                      color: Color(0xFF1E2640),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const Spacer(),
                  if (isLocked)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lock_rounded, size: 12, color: Color(0xFF15803D)),
                          SizedBox(width: 4),
                          Text(
                            'SAVED',
                            style: TextStyle(
                              color: Color(0xFF15803D),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Scrollable Body ────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // ── Notice Warning Banner ───────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isLocked ? const Color(0xFFF0FDF4) : const Color(0xFFEFF2FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isLocked ? const Color(0xFF86EFAC) : const Color(0xFFDCE2FF),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isLocked ? Icons.verified_user_rounded : Icons.info_outline_rounded,
                            color: isLocked ? const Color(0xFF16A34A) : const Color(0xFF536DFE),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isLocked
                                  ? "Your Payout Details are saved and locked for secure withdrawals. Contact Support if you need to update them."
                                  : "Once your UPI ID or Bank Account is saved, it cannot be changed by you. Contact Support if you need to update it.",
                              style: TextStyle(
                                color: isLocked ? const Color(0xFF14532D) : const Color(0xFF4C5680),
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Main Card Box Container ──────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── UPI SETTINGS Section ───────────────────
                          const Row(
                            children: [
                              Icon(
                                Icons.stay_current_portrait_rounded,
                                color: Color(0xFF536DFE),
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "UPI SETTINGS",
                                style: TextStyle(
                                  color: Color(0xFF536DFE),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("UPI ID"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _upiController,
                            hintText: "e.g. yourname@okhdfcbank",
                            isLocked: isLocked,
                          ),

                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFFF0F3FA), thickness: 1),
                          const SizedBox(height: 16),

                          // ── BANK SETTINGS Section ──────────────────
                          const Row(
                            children: [
                              Icon(
                                Icons.account_balance_rounded,
                                color: Color(0xFF536DFE),
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "BANK SETTINGS",
                                style: TextStyle(
                                  color: Color(0xFF536DFE),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("BANK NAME"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _bankNameController,
                            hintText: "e.g. State Bank of India",
                            isLocked: isLocked,
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("ACCOUNT NUMBER"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _accountNumberController,
                            hintText: "9 - 18 digit account number",
                            keyboardType: TextInputType.number,
                            isLocked: isLocked,
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("ACCOUNT HOLDER NAME"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _accountHolderController,
                            hintText: "Full name as on bank account",
                            isLocked: isLocked,
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("IFSC CODE"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _ifscController,
                            hintText: "SBIN0012345",
                            textCapitalization: TextCapitalization.characters,
                            isLocked: isLocked,
                          ),

                          const SizedBox(height: 28),

                          // ── Save Button ─────────────────────────────



                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: isLocked
                                    ? const LinearGradient(
                                        colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                                      )
                                    : const LinearGradient(
                                        colors: [Color(0xFF536DFE), Color(0xFF6C5CE7)],
                                      ),
                                boxShadow: [
                                  if (!isLocked)
                                    BoxShadow(
                                      color: const Color(0xFF536DFE).withOpacity(0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: (_isSaving || isLocked)
                                    ? null
                                    : _savePayoutDetails,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  disabledBackgroundColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            isLocked
                                                ? "PAYOUT DETAILS LOCKED"
                                                : "SAVE PAYOUT DETAILS",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Icon(
                                            isLocked
                                                ? Icons.lock_rounded
                                                : Icons.save_outlined,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),




                        ],
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
