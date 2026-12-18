import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/payout_settings_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class WithdrawMoneyScreen extends StatefulWidget {
  const WithdrawMoneyScreen({super.key});

  @override
  State<WithdrawMoneyScreen> createState() => _WithdrawMoneyScreenState();
}

class _WithdrawMoneyScreenState extends State<WithdrawMoneyScreen> {
  final AuthRepository _repo = AuthRepository();
  final TextEditingController _amountCtrl = TextEditingController(text: '0');
  final TextEditingController _upiIdCtrl = TextEditingController();
  late final TextEditingController _holderNameCtrl;

  int _amount = 0;
  bool _initialized = false;
  bool _isWithdrawing = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _holderNameCtrl = TextEditingController(
      text: profile.savedAccountHolderName.isNotEmpty
          ? profile.savedAccountHolderName
          : (profile.userName.isNotEmpty ? profile.userName : 'Player3722'),
    );

    _amountCtrl.addListener(() {
      final parsed = int.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;
      if (parsed != _amount) {
        setState(() {
          _amount = parsed;
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchPayoutDetails();
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _upiIdCtrl.dispose();
    _holderNameCtrl.dispose();
    super.dispose();
  }

  void _checkAndPreFillPayout(ProfileProvider profile) {
    if (_initialized) return;
    if (profile.hasPayoutDetails) {
      if (profile.savedUpiId.isNotEmpty) {
        _upiIdCtrl.text = profile.savedUpiId;
      } else if (profile.savedAccountNumber.isNotEmpty) {
        _upiIdCtrl.text = '${profile.savedBankName} (${profile.savedAccountNumber})';
      }
      if (profile.savedAccountHolderName.isNotEmpty) {
        _holderNameCtrl.text = profile.savedAccountHolderName;
      }
      _initialized = true;
    }
  }

  void _openAddBankScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PayoutSettingsScreen()),
    ).then((_) {
      if (mounted) {
        context.read<ProfileProvider>().fetchPayoutDetails();
      }
    });
  }

  bool _isValidWithdrawal(ProfileProvider profile) {
    final minW = profile.minWithdrawalAmount;
    final maxW = profile.maxWithdrawalAmount;
    final winning = profile.winningAmount;
    return _amount >= minW && _amount <= maxW && _amount <= winning;
  }

  Future<void> _handleWithdraw(ProfileProvider profile) async {
    final minW = profile.minWithdrawalAmount;
    final maxW = profile.maxWithdrawalAmount;
    final winning = profile.winningAmount;

    if (_amount < minW) {
      AppToast.showError(context, 'Minimum withdrawal amount is ₹$minW');
      return;
    }
    if (_amount > maxW) {
      AppToast.showError(context, 'Maximum withdrawal amount is ₹$maxW');
      return;
    }
    if (_amount > winning) {
      AppToast.showError(
        context,
        'Withdrawal amount cannot exceed available winning balance (₹${winning.toStringAsFixed(2)})',
      );
      return;
    }

    setState(() {
      _isWithdrawing = true;
    });

    try {
      final accountId = profile.savedAccountId ?? 3;
      final res = await _repo.submitWithdrawApi(
        amount: _amount,
        accountId: accountId,
      );

      if (!mounted) return;

      if (res.isSuccess) {
        AppToast.showSuccess(
          context,
          res.message.isNotEmpty
              ? res.message
              : 'Withdrawal request of ₹$_amount submitted successfully!',
        );
        profile.fetchProfile();
        Navigator.pop(context);
      } else {
        AppToast.showError(
          context,
          res.message.isNotEmpty ? res.message : 'Withdrawal request failed',
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, 'Error submitting withdrawal: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isWithdrawing = false;
        });
      }
    }
  }

  Widget _buildLimitPill({required String text, required Color bgColor, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    _checkAndPreFillPayout(profile);
    final winningBalance = profile.winningAmount.toStringAsFixed(2);
    final depositBalance = profile.walletAmount.toStringAsFixed(2);
    final isLocked = profile.hasPayoutDetails;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Top Header with Purple Gradient Background ─────────────
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6D28D9), Color(0xFF4C1D95)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                child: Column(
                  children: [
                    // AppBar Row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'WITHDRAW MONEY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Balance Cards Row
                    Row(
                      children: [
                        // WINNING BALANCE Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF10B981).withOpacity(0.25),
                                      ),
                                      child: const Icon(
                                        Icons.emoji_events_rounded,
                                        color: Color(0xFF34D399),
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'WINNINGS',
                                      style: TextStyle(
                                        color: Color(0xFFD8B4FE),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '₹$winningBalance',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // DEPOSIT BALANCE Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF3B82F6).withOpacity(0.25),
                                      ),
                                      child: const Icon(
                                        Icons.account_balance_wallet_rounded,
                                        color: Color(0xFF60A5FA),
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'DEPOSIT',
                                      style: TextStyle(
                                        color: Color(0xFFD8B4FE),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '₹$depositBalance',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Main Content Body ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  children: [
                    // ── ENTER AMOUNT Card ──────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'ENTER AMOUNT',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Large Input Field
                          IntrinsicWidth(
                            child: TextField(
                              controller: _amountCtrl,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 36,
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

                          const SizedBox(height: 16),

                          // Limit Pills Row
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildLimitPill(text: 'Min ${profile.minWithdrawalAmount}', bgColor: const Color(0xFFF1F5F9), textColor: const Color(0xFF64748B)),
                              _buildLimitPill(text: 'Max ${profile.maxWithdrawalAmount}', bgColor: const Color(0xFFF1F5F9), textColor: const Color(0xFF64748B)),
                              _buildLimitPill(text: '1x/day limit', bgColor: const Color(0xFFFEF2F2), textColor: const Color(0xFFEF4444)),
                              _buildLimitPill(text: 'Multiple of 10', bgColor: const Color(0xFFEFF6FF), textColor: const Color(0xFF3B82F6)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── UPI Withdrawal Method Container ───────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3FF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFDDD6FE)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.smartphone_rounded, color: Color(0xFF6D28D9), size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isLocked ? 'Verified Payout Account' : 'UPI Withdrawal',
                                  style: const TextStyle(
                                    color: Color(0xFF4C1D95),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isLocked
                                      ? 'Withdrawals will be transferred to your saved payout account'
                                      : 'Amount below 2,000 — UPI auto-selected',
                                  style: const TextStyle(
                                    color: Color(0xFF7C3AED),
                                    fontSize: 11,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isLocked)
                            const Icon(Icons.verified_rounded, color: Color(0xFF16A34A), size: 20),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── PAYOUT / BANK ACCOUNT SECTION ──────────────────
                    if (isLocked)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'SAVED BANK / PAYOUT DETAILS',
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'VERIFIED',
                                    style: TextStyle(
                                      color: Color(0xFF15803D),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // UPI / Account Number Field
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFF22C55E),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'UPI ID / ACCOUNT NUMBER',
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _upiIdCtrl.text.isNotEmpty
                                        ? _upiIdCtrl.text
                                        : (profile.savedBankName.isNotEmpty
                                            ? '${profile.savedBankName} (${profile.savedAccountNumber})'
                                            : profile.savedUpiId),
                                    style: const TextStyle(
                                      color: Color(0xFF14532D),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Account Holder Name Field
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFF22C55E),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ACCOUNT HOLDER NAME',
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    profile.savedAccountHolderName.isNotEmpty
                                        ? profile.savedAccountHolderName
                                        : _holderNameCtrl.text,
                                    style: const TextStyle(
                                      color: Color(0xFF14532D),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      // ── NO BANK ACCOUNT ADDED Card (When details not found) ──
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFFED7AA)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF7ED),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.account_balance_rounded,
                                color: Color(0xFFEA580C),
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No Bank Account Added',
                              style: TextStyle(
                                color: Color(0xFF1E293B),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Please add your Bank Account or UPI details to withdraw your money.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: _openAddBankScreen,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF536DFE),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'ADD BANK ACCOUNT',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // ── WITHDRAW MONEY / ADD BANK Button ─────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: (isLocked && _isValidWithdrawal(profile))
                              ? const LinearGradient(
                                  colors: [Color(0xFF6D28D9), Color(0xFF4C1D95)],
                                )
                              : const LinearGradient(
                                  colors: [Color(0xFFCBD5E1), Color(0xFF94A3B8)],
                                ),
                          boxShadow: [
                            if (isLocked && _isValidWithdrawal(profile))
                              BoxShadow(
                                color: const Color(0xFF6D28D9).withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: isLocked
                              ? (_isValidWithdrawal(profile) && !_isWithdrawing ? () => _handleWithdraw(profile) : null)
                              : _openAddBankScreen,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isWithdrawing
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      isLocked ? 'WITHDRAW MONEY' : 'ADD BANK ACCOUNT TO WITHDRAW',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.8,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      isLocked ? Icons.arrow_forward_rounded : Icons.add_circle_outline_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
