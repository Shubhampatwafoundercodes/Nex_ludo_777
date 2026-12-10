import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  bool _isAlreadySaved = false;

  @override
  void initState() {
    super.initState();
    _loadSavedPayoutDetails();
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

  Future<void> _loadSavedPayoutDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _upiController.text = prefs.getString('payout_upi_id') ?? '';
      _bankNameController.text = prefs.getString('payout_bank_name') ?? '';
      _accountNumberController.text = prefs.getString('payout_account_number') ?? '';
      _accountHolderController.text = prefs.getString('payout_account_holder_name') ?? '';
      _ifscController.text = prefs.getString('payout_ifsc_code') ?? '';
      _isAlreadySaved = prefs.getBool('payout_is_saved') ?? false;
    });
  }

  Future<void> _savePayoutDetails() async {
    final upi = _upiController.text.trim();
    final bank = _bankNameController.text.trim();
    final accNo = _accountNumberController.text.trim();
    final holder = _accountHolderController.text.trim();
    final ifsc = _ifscController.text.trim();

    if (upi.isEmpty && (bank.isEmpty || accNo.isEmpty || holder.isEmpty || ifsc.isEmpty)) {
      AppToast.showError(context, 'Please fill in complete UPI or Bank account details');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('payout_upi_id', upi);
    await prefs.setString('payout_bank_name', bank);
    await prefs.setString('payout_account_number', accNo);
    await prefs.setString('payout_account_holder_name', holder);
    await prefs.setString('payout_ifsc_code', ifsc);
    await prefs.setBool('payout_is_saved', true);

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isAlreadySaved = true;
    });

    AppToast.showSuccess(context, 'Payout details saved successfully!');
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
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFEDF2F7),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        enabled: !_isAlreadySaved,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        style: TextStyle(
          color: _isAlreadySaved ? const Color(0xFF4C5680) : const Color(0xFF1E2640),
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
                    "Payout Settings",
                    style: TextStyle(
                      color: Color(0xFF1E2640),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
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
                        color: const Color(0xFFEFF2FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFDCE2FF),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFF536DFE),
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Once your UPI ID or Bank Account is saved, it cannot be changed by you. Contact Support if you need to update it.",
                              style: TextStyle(
                                color: Color(0xFF4C5680),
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
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("ACCOUNT NUMBER"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _accountNumberController,
                            hintText: "9 - 18 digit account number",
                            keyboardType: TextInputType.number,
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("ACCOUNT HOLDER NAME"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _accountHolderController,
                            hintText: "Full name as on bank account",
                          ),

                          const SizedBox(height: 16),

                          _buildFieldLabel("IFSC CODE"),
                          const SizedBox(height: 6),
                          _buildInputField(
                            controller: _ifscController,
                            hintText: "SBIN0012345",
                            textCapitalization: TextCapitalization.characters,
                          ),

                          const SizedBox(height: 28),

                          // ── Save Button ─────────────────────────────
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: _isAlreadySaved
                                    ? const LinearGradient(
                                        colors: [Color(0xFF9E9E9E), Color(0xFF757575)],
                                      )
                                    : const LinearGradient(
                                        colors: [Color(0xFF536DFE), Color(0xFF6C5CE7)],
                                      ),
                                boxShadow: [
                                  if (!_isAlreadySaved)
                                    BoxShadow(
                                      color: const Color(0xFF536DFE).withOpacity(0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: (_isSaving || _isAlreadySaved)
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
                                            _isAlreadySaved
                                                ? "PAYOUT DETAILS SAVED"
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
                                            _isAlreadySaved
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

                    const SizedBox(height: 24),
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
