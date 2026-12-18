import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/payment_checkout_screen.dart';
import 'package:provider/provider.dart';

class AddCashScreen extends StatefulWidget {
  final String? initialPromoCode;

  const AddCashScreen({
    super.key,
    this.initialPromoCode,
  });

  @override
  State<AddCashScreen> createState() => _AddCashScreenState();
}

class _AddCashScreenState extends State<AddCashScreen> {
  final AuthRepository _repo = AuthRepository();

  final TextEditingController _amountCtrl = TextEditingController(text: '0');
  final TextEditingController _promoCtrl = TextEditingController();

  int _amount = 0;
  bool _isPromoApplied = false;
  String _appliedPromoCode = '';
  bool _isApplyingCoupon = false;

  final List<int> _quickAmounts = const [100, 200, 500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // 🛑 ONLY pre-fill and apply coupon if user tapped "Claim" from the Promo Popup Dialog!
      if (widget.initialPromoCode != null && widget.initialPromoCode!.trim().isNotEmpty) {
        final code = widget.initialPromoCode!.trim();
        _promoCtrl.text = code;
        _applyPromo(code);
      }
    });
    _amountCtrl.addListener(() {
      final parsed = int.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;
      if (parsed != _amount) {
        setState(() {
          _amount = parsed;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  void _addQuickAmount(int val) {
    setState(() {
      _amount += val;
      _amountCtrl.text = _amount.toString();
    });
  }

  Future<void> _applyPromo(String code) async {
    final cleanCode = code.trim();
    if (cleanCode.isEmpty) {
      AppToast.showError(context, 'Please enter a coupon code');
      return;
    }

    final depositAmount = _amount > 0 ? _amount : 200;

    setState(() {
      _promoCtrl.text = cleanCode;
      _isApplyingCoupon = true;
    });

    try {
      final res = await _repo.applyCouponApi(
        couponCode: cleanCode,
        amount: depositAmount,
      );

      if (!mounted) return;

      if (res.isSuccess) {
        setState(() {
          _appliedPromoCode = cleanCode;
          _isPromoApplied = true;
        });
        AppToast.showSuccess(
          context,
          res.message.isNotEmpty
              ? res.message
              : 'Coupon "$cleanCode" applied successfully!',
        );
      } else {
        setState(() {
          _isPromoApplied = false;
          _appliedPromoCode = '';
        });
        AppToast.showError(
          context,
          res.message.isNotEmpty ? res.message : 'Invalid coupon code',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPromoApplied = false;
          _appliedPromoCode = '';
        });
        AppToast.showError(context, 'Error applying coupon: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isApplyingCoupon = false;
        });
      }
    }
  }

  int get _calculatedGetAmount {
    if (_amount <= 0) return 0;
    if (_isPromoApplied && _appliedPromoCode == 'LIFETIME15') {
      return (_amount * 1.15).toInt();
    }
    // Standard 10% cashback
    return (_amount * 1.10).toInt();
  }

  bool _isAmountValid(ProfileProvider profile) {
    final minDep = profile.minDepositAmount;
    final maxDep = profile.maxDepositAmount;
    return _amount >= minDep && _amount <= maxDep;
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final currentBalance = '₹${profile.walletAmount.toStringAsFixed(2)}';

    return Scaffold(
      backgroundColor: const Color(0xFF090D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090D1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Cash',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Current Balance Card ────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B35),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C1D95).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Color(0xFFA78BFA),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Balance',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentBalance,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ── UPI PAY Pill Container ──────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1B4B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF312E81)),
                ),
                child: const Row(
                  children: [
                    Text('⚡', style: TextStyle(fontSize: 16)),
                    SizedBox(width: 8),
                    Text(
                      'UPI PAY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ── ENTER AMOUNT Section ────────────────────────────────
              const Text(
                'ENTER AMOUNT',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),

              // Amount Input Field Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B35),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: TextField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // Min/Max info label
              const Text(
                'Min 10 · Max 50,000',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),

              // Cashback explanation
              const Text(
                '10% is the standard rate when you deposit without a promo code.',
                style: TextStyle(
                  color: Color(0xFF06B6D4),
                  fontSize: 12,
                  height: 1.3,
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 14),

              // ── Quick Amount Buttons (2 rows x 3 columns) ───────────
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                childAspectRatio: 2.5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(),
                children: _quickAmounts.map((val) {
                  return GestureDetector(
                    onTap: () => _addQuickAmount(val),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF131B35),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF1E293B)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '+${val >= 1000 ? '${val ~/ 1000},000' : val}',
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // ── PROMO CODE Section Header ───────────────────────────
              const Row(
                children: [
                  Text('🏷', style: TextStyle(fontSize: 14)),
                  SizedBox(width: 6),
                  Text(
                    'PROMO CODE',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),

              // ── PROMO CODE SECTION ──────────────────────────────────
              const SizedBox(height: 12),

              if (_isPromoApplied) ...[
                // Applied Coupon Status Badge
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withOpacity(0.4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF10B981), width: 1.2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Coupon '$_appliedPromoCode' Applied!",
                              style: const TextStyle(
                                color: Color(0xFF34D399),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "Cashback bonus will be credited on deposit.",
                              style: TextStyle(
                                color: Color(0xFFA7F3D0),
                                fontSize: 11,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isPromoApplied = false;
                            _appliedPromoCode = '';
                            _promoCtrl.clear();
                          });
                          AppToast.showInfo(context, 'Coupon removed');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
                          ),
                          child: const Text(
                            'REMOVE',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // ENTER PROMO CODE Field + Apply Button
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131B35),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: TextField(
                          controller: _promoCtrl,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Poppins'),
                          decoration: InputDecoration(
                            hintText: 'ENTER PROMO CODE',
                            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontFamily: 'Poppins'),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            suffixIcon: _promoCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.cancel_rounded, color: Color(0xFF64748B), size: 18),
                                    onPressed: () {
                                      setState(() {
                                        _promoCtrl.clear();
                                      });
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    GestureDetector(
                      onTap: _isApplyingCoupon
                          ? null
                          : () {
                              if (_promoCtrl.text.trim().isNotEmpty) {
                                _applyPromo(_promoCtrl.text.trim());
                              } else {
                                AppToast.showError(context, 'Please enter a coupon code');
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD97706),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: _isApplyingCoupon
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'Apply',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              // ── Action Pay Button ──────────────────────────────────
              Builder(
                builder: (context) {
                  final isValid = _isAmountValid(profile);
                  final minDep = profile.minDepositAmount;
                  final maxDep = profile.maxDepositAmount;

                  final promoCodeToSend = _promoCtrl.text.trim().isNotEmpty
                      ? _promoCtrl.text.trim()
                      : (_appliedPromoCode.isNotEmpty ? _appliedPromoCode : null);

                  return GestureDetector(
                    onTap: () {
                      if (_amount < minDep) {
                        AppToast.showError(context, 'Minimum deposit amount is ₹$minDep');
                        return;
                      }
                      if (_amount > maxDep) {
                        AppToast.showError(context, 'Maximum deposit amount is ₹$maxDep');
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentCheckoutScreen(
                            amount: _amount,
                            couponCode: promoCodeToSend,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: isValid
                            ? const LinearGradient(
                                colors: [Color(0xFF6D28D9), Color(0xFF4C1D95)],
                              )
                            : const LinearGradient(
                                colors: [Color(0xFF334155), Color(0xFF1E293B)],
                              ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isValid
                              ? const Color(0xFF818CF8).withOpacity(0.5)
                              : const Color(0xFF475569),
                        ),
                        boxShadow: [
                          if (isValid)
                            BoxShadow(
                              color: const Color(0xFF6D28D9).withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isValid
                            ? 'Pay ₹$_amount · Get ₹$_calculatedGetAmount'
                            : (_amount <= 0
                                ? 'Enter Amount (Min ₹$minDep - Max ₹$maxDep)'
                                : 'Pay ₹$_amount (Min Deposit ₹$minDep Required)'),
                        style: TextStyle(
                          color: isValid ? Colors.white : const Color(0xFF94A3B8),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              // ── HOW IT WORKS Section (Image 4) ──────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B35),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HOW IT WORKS',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildStepRow(number: '1', text: 'Enter amount, tap Pay'),
                    const SizedBox(height: 14),
                    _buildStepRow(number: '2', text: 'Payment page will open inside the app'),
                    const SizedBox(height: 14),
                    _buildStepRow(number: '3', text: 'Pay using PhonePe / GPay / Paytm'),
                    const SizedBox(height: 14),
                    _buildStepRow(number: '4', text: 'Balance will be credited automatically after payment'),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepRow({required String number, required String text}) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF312E81).withOpacity(0.5),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Color(0xFFA78BFA),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 13,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      ],
    );
  }
}
