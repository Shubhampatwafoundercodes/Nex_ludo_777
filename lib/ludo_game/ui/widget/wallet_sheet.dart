import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';
import 'package:ludo_game/ludo_game/ui/ludo_home_screen.dart';
import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profile = context.read<ProfileProvider>();
      if (profile.getCoinsValueModel == null || profile.getCoinsValueModel!.isEmpty) {
        profile.getCoinValueApi();
      }
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _showSnack(BuildContext ctx, String msg, Color color) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: ConstText(text: msg, color: Colors.white),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LudoHomeScreen()),
              );
            }
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
        ),
        title: const ConstText(
          text: '🪙 Wallet & Coins',
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
        actions: [
          // Separate History Button in AppBar (commented out)
          /*
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const TransactionHistoryScreen()),
            ),
            child: Container(
              margin: const EdgeInsets.all(8),
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border:
                Border.all(color: const Color(0xFFFFD700).withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.history_rounded,
                      color: Color(0xFFFFD700), size: 16),
                  const SizedBox(width: 5),
                  ConstText(
                    text: 'History',
                    color: const Color(0xFFFFD700),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ],
              ),
            ),
          ),
          */
        ],
      ),
      body: Consumer<ProfileProvider>(
        builder: (ctx, profile, _) {
          return FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Heroic Balance Card with Quick Top Up ──
                  _BalanceCard(
                    emoji: '🪙',
                    value: '${profile.coins}',
                    label: 'Available Coins',
                    color: const Color(0xFFFFD700),
                    onAddTap: () => _showAddCoinsSheet(context),
                  ),

                  const SizedBox(height: 28),

                  // ── Buy Coins Packs ──
                  _sectionLabel('POPULAR COIN PACKS'),
                  const SizedBox(height: 12),

                  if (profile.betLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: CircularProgressIndicator(
                            color: Color(0xFFFFD700)),
                      ),
                    )
                  else if (profile.getCoinsValueModel == null ||
                      profile.getCoinsValueModel!.isEmpty)
                    const _EmptyState(
                        icon: '📦', message: 'No packs available')
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: profile.getCoinsValueModel!.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.5,
                      ),
                      itemBuilder: (_, i) {
                        final pack = profile.getCoinsValueModel![i];
                        final amount = pack.amount ?? "0";
                        final coins = pack.coins?.toString() ?? "0";
                        final emoji = pack.name ?? "🎁";

                        return _PackCard(
                          emoji: emoji,
                          coins: coins,
                          price: amount,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _showBuyConfirm(context, coins, emoji);
                          },
                        );
                      },
                    ),

                  const SizedBox(height: 32),

                  // ── Separate Transaction History Banner (commented out) ──
                  /*
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TransactionHistoryScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.08),
                            Colors.white.withOpacity(0.03),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.receipt_long_rounded,
                                color: Color(0xFFFFD700), size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                ConstText(
                                  text: 'Transaction History',
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                                SizedBox(height: 3),
                                ConstText(
                                  text: 'View all your coin earnings and spendings',
                                  color: Colors.white54,
                                  fontSize: 11,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded,
                              color: Colors.white54, size: 16),
                        ],
                      ),
                    ),
                  ),
                  */
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return ConstText(
      text: text,
      color: Colors.white.withOpacity(0.5),
      fontSize: 11,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w700,
    );
  }

  void _showBuyConfirm(BuildContext ctx, String coins, String emoji) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setStateSB) {
          final profile = context.watch<ProfileProvider>();
          return Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A2E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 24),
                Text(emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                ConstText(
                  text: '$coins Coins',
                  color: const Color(0xFFFFD700),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
                const SizedBox(height: 6),
                ConstText(
                  text: 'Special Game Pack',
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: profile.addCoinLoading ? null : () async {
                    final success = await ctx.read<ProfileProvider>().addCoins(coins);
                    if (!dialogCtx.mounted) return;
                    Navigator.pop(dialogCtx);
                    _showSnack(
                      ctx,
                      success ? '✅ Successfully added $coins coins!' : '❌ Failed to add coins',
                      success ? Colors.green : Colors.redAccent,
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: profile.addCoinLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.black, strokeWidth: 2.5),
                            )
                          : const ConstText(
                              text: 'Get Pack',
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddCoinsSheet(BuildContext ctx) {
    final TextEditingController amountCtrl = TextEditingController();
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setStateSB) {
          final profile = context.watch<ProfileProvider>();
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(dialogCtx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              decoration: const BoxDecoration(
                color: Color(0xFF1A1A2E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 20),
                  const ConstText(
                    text: 'Add Coins',
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: 'Enter virtual coin tokens',
                      hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.3), fontSize: 18),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: profile.addCoinLoading ? null : () async {
                      final val = amountCtrl.text.trim();
                      if (val.isEmpty) {
                        _showSnack(ctx, 'Please enter coin amount', Colors.orange);
                        return;
                      }
                      final success = await ctx.read<ProfileProvider>().addCoins(val);
                      if (!dialogCtx.mounted) return;
                      Navigator.pop(dialogCtx);
                      _showSnack(
                        ctx,
                        success ? '✅ Successfully added $val coins!' : '❌ Failed to add coins',
                        success ? Colors.green : Colors.redAccent,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: profile.addCoinLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : const ConstText(
                                text: 'Add',
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Heroic Balance Card ──
class _BalanceCard extends StatelessWidget {
  final String emoji, value, label;
  final Color color;
  final VoidCallback? onAddTap;

  const _BalanceCard({
    required this.emoji,
    required this.value,
    required this.label,
    required this.color,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFD700).withOpacity(0.25),
            const Color(0xFFFF9900).withOpacity(0.08),
            Colors.black.withOpacity(0.4),
          ],
        ),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.2),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFD700).withOpacity(0.2),
                  border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 32)),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstText(
                    text: value,
                    color: const Color(0xFFFFD700),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                  const SizedBox(height: 2),
                  ConstText(
                    text: label,
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ],
          ),
          /*
          if (onAddTap != null)
            GestureDetector(
              onTap: onAddTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: const [
                    Icon(Icons.add_rounded, color: Colors.black, size: 18),
                    SizedBox(width: 4),
                    ConstText(
                      text: 'Top Up',
                      color: Colors.black,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ],
                ),
              ),
            ),
          */
        ],
      ),
    );
  }
}

// ── Pack Card ──
// ── Pack Card ──
class _PackCard extends StatelessWidget {
  final String emoji, coins, price;
  final VoidCallback onTap;
  const _PackCard(
      {required this.emoji,
        required this.coins,
        required this.price,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
          gradient: const LinearGradient(
            colors: [
              Color(0x14FFFFFF),
              Color(0x05FFFFFF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 26)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const ConstText(
                    text: 'POPULAR',
                    color: Color(0xFFFFD700),
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstText(
                  text: '$coins 🪙',
                  color: const Color(0xFFFFD700),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
                ConstText(
                  text: 'Tap to Claim',
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 11,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ──
class _EmptyState extends StatelessWidget {
  final String icon, message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          ConstText(
            text: message,
            color: Colors.white.withOpacity(0.35),
            fontSize: 13,
          ),
        ],
      ),
    );
  }
}
// }
