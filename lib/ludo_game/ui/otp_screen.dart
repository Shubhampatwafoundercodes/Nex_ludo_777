import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ludo_game/ludo_game/ui/ludo_home_screen.dart';
import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
import 'package:provider/provider.dart';


import '../shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import '../shared_common_widget/common/game_action_btn.dart';
import '../../res/const_text.dart';
import '../../main.dart'; // screenWidth, screenHeight

// ════════════════════════════════════════════════════════════════
// OTP SCREEN
// ════════════════════════════════════════════════════════════════

class OtpVerifyScreen extends StatefulWidget {
  final String phone;
  const OtpVerifyScreen({super.key, required this.phone});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  // 4 individual OTP boxes
  final List<TextEditingController> _ctrlList =
  List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusList = List.generate(4, (_) => FocusNode());

  String get _otp =>
      _ctrlList.map((c) => c.text).join();

  @override
  void dispose() {
    for (final c in _ctrlList) c.dispose();
    for (final f in _focusList) f.dispose();
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.length == 1 && index < 3) {
      _focusList[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusList[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _verify(AuthProvider auth, UserProvider user) async {
    if (_otp.length < 4) return;
    final ok = await auth.verifyOtp(_otp);
    if (!mounted) return;
    if (ok) {
      user.setPhone(widget.phone);
      // Navigate to Home — replace with your actual route
      Navigator.pushAndRemoveUntil(context, CupertinoPageRoute(builder: (context)=>LudoHomeScreen()), (_)=>false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, UserProvider>(
      builder: (ctx, auth, user, _) {
        final isLoading = auth.state == AuthState.loading;

        return Scaffold(
          body: Stack(
            children: [
              // ── Background ──────────────────────────────────
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/uiImage/ludobg.png'),
                    fit: BoxFit.fill,
                  ),
                ),
              ),

              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),

                      // ── Back button ─────────────────────────
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.15)),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ── Logo ────────────────────────────────
                      Image.asset(
                        'assets/uiImage/ludo_logo.png',
                        width: screenWidth * 0.35,
                        height: screenHeight * 0.13,
                        fit: BoxFit.contain,
                      ),
                      const AnimatedShimmerText(
                        text: "LUDO KING",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _dot(4, const Color(0xFFFFD700).withAlpha(80)),
                          const SizedBox(width: 4),
                          _dot(6, const Color(0xFFFFD700)),
                          const SizedBox(width: 4),
                          AnimatedRotationWidget(
                            child:
                            const Text('🎲', style: TextStyle(fontSize: 26)),
                          ),
                          const SizedBox(width: 4),
                          _dot(6, const Color(0xFFFFD700)),
                          const SizedBox(width: 4),
                          _dot(4, const Color(0xFFFFD700).withAlpha(80)),
                        ],
                      ),

                      const SizedBox(height: 36),

                      // ── Glass Card ──────────────────────────
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.08),
                              Colors.white.withOpacity(0.02),
                            ],
                          ),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.2), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.6),
                                blurRadius: 25,
                                offset: const Offset(0, 10)),
                            BoxShadow(
                                color: Colors.blue.withOpacity(0.15),
                                blurRadius: 30,
                                spreadRadius: 2),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Center(
                              child: ConstText(
                                text: 'OTP Verification',
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Center(
                              child: ConstText(
                                text:
                                'Enter the 4-digit code sent to\n+91 ${widget.phone}',
                                color: Colors.white60,
                                fontSize: 12,
                                textAlign: TextAlign.center,
                              ),
                            ),

                            const SizedBox(height: 28),

                            // ── 4 OTP Boxes ──────────────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(4, (i) {
                                return _OtpBox(
                                  controller: _ctrlList[i],
                                  focusNode: _focusList[i],
                                  onChanged: (v) => _onDigitChanged(i, v),
                                  filled: _ctrlList[i].text.isNotEmpty,
                                );
                              }),
                            ),

                            // ── Error message ─────────────────
                            if (auth.state == AuthState.error) ...[
                              const SizedBox(height: 12),
                              Center(
                                child: ConstText(
                                  text: auth.errorMsg,
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],

                            const SizedBox(height: 28),

                            // ── Verify Button ─────────────────
                            isLoading
                                ? const Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFFFFD700)))
                                : GameActionButton(
                              text: 'Verify OTP',
                              onTap: () => _verify(auth, user),
                            ),

                            const SizedBox(height: 18),

                            // ── Resend ────────────────────────
                            Center(
                              child: auth.resendSeconds > 0
                                  ? ConstText(
                                text:
                                'Resend OTP in ${auth.resendSeconds}s',
                                color: Colors.white38,
                                fontSize: 12,
                              )
                                  : GestureDetector(
                                onTap: () => auth.sendOtp(widget.phone),
                                child: ConstText(
                                  text: 'Resend OTP',
                                  color: const Color(0xFFFFD700),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // ── Demo hint ─────────────────────
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: Colors.amber.withOpacity(0.3)),
                                ),
                                child: ConstText(
                                  text: '🔑 Demo OTP: 1234',
                                  color: Colors.amber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ── Bottom decorative dots ───────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _dot(4, Colors.yellow.withOpacity(0.5)),
                          const SizedBox(width: 4),
                          _dot(6, Colors.yellow),
                          const SizedBox(width: 6),
                          AnimatedRotationWidget(
                              child: const Text('🎲',
                                  style: TextStyle(fontSize: 20))),
                          const SizedBox(width: 6),
                          _dot(6, Colors.yellow),
                          const SizedBox(width: 4),
                          _dot(4, Colors.yellow.withOpacity(0.5)),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _dot(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

// ── Single OTP input box ─────────────────────────────────────────
class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool filled;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 58,
      height: 62,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: filled
              ? [
            const Color(0xFFFFD700).withOpacity(0.25),
            const Color(0xFFFFD700).withOpacity(0.1),
          ]
              : [
            Colors.black.withOpacity(0.5),
            Colors.black.withOpacity(0.3),
          ],
        ),
        border: Border.all(
          color: filled
              ? const Color(0xFFFFD700).withOpacity(0.7)
              : Colors.white.withOpacity(0.2),
          width: filled ? 2 : 1,
        ),
        boxShadow: filled
            ? [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.3),
            blurRadius: 12,
            spreadRadius: 1,
          )
        ]
            : [],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLength: 1,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
        ),
        onChanged: onChanged,
      ),
    );
  }
}