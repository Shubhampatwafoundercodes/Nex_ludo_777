import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/game_action_btn.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/new_ludo_home_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/auth_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:nex_ludo_777/main.dart';
import 'package:provider/provider.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String phone;
  const OtpVerifyScreen({super.key, required this.phone});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  static const int _pinLength = 4;

  String get _otp => _pinController.text;

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  Future<void> _verify(AuthProvider auth, UserProvider user) async {
    if (_otp.length < _pinLength) return;

    final profile = context.read<ProfileProvider>();
    final success = await auth.verifyOtp(_otp, user, profile);

    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        SmoothPageRoute(child: const NewLudoHomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Consumer<AuthProvider>(
      builder: (ctx, auth, _) {
        final isLoading = auth.state == AuthState.loading;
        final isError = auth.state == AuthState.error;

        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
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
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () {
                            auth.reset();
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.15)),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          Image.asset(
                            'assets/uiImage/ludo_logo.png',
                            width: screenWidth * 0.40,
                            height: screenHeight * 0.18,
                            fit: BoxFit.contain,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
                              const SizedBox(width: 4),
                              _dot(6, const Color(0xFFFFD700)),
                              const SizedBox(width: 4),
                              AnimatedRotationWidget(
                                child: const ConstText(text: '🎲', fontSize: 30),
                              ),
                              const SizedBox(width: 4),
                              _dot(6, const Color(0xFFFFD700)),
                              const SizedBox(width: 4),
                              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
                            ],
                          ),
                          const ConstText(
                            text: "VERIFICATION",
                            color: Colors.white,
                            fontSize: 22,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w900,
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(22),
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
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ConstText(
                              text: "OTP sent to +91 ${widget.phone}",
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            const SizedBox(height: 20),

                            GestureDetector(
                              onTap: () => _pinFocus.requestFocus(),
                              behavior: HitTestBehavior.opaque,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Opacity(
                                    opacity: 0,
                                    child: TextField(
                                      controller: _pinController,
                                      focusNode: _pinFocus,
                                      keyboardType: TextInputType.number,
                                      maxLength: _pinLength,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      onChanged: (v) {
                                        setState(() {});
                                        if (v.length == _pinLength) {
                                          _verify(auth, user);
                                        }
                                      },
                                      decoration: const InputDecoration(
                                          counterText: ''),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: List.generate(_pinLength, (i) {
                                      final char = i < _otp.length ? _otp[i] : '';
                                      final isCurrent = i == _otp.length;

                                      return AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        width: 52,
                                        height: 58,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isCurrent
                                              ? const Color(0xFFFFD700)
                                                  .withOpacity(0.12)
                                              : Colors.black.withOpacity(0.4),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: isCurrent
                                                ? const Color(0xFFFFD700)
                                                : char.isNotEmpty
                                                    ? Colors.white
                                                        .withOpacity(0.6)
                                                    : Colors.white
                                                        .withOpacity(0.18),
                                            width: isCurrent ? 2 : 1.2,
                                          ),
                                        ),
                                        child: Text(
                                          char,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: "Poppins",
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                            if (isError) ...[
                              const SizedBox(height: 12),
                              ConstText(
                                text: auth.errorMsg,
                                color: Colors.redAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                            const SizedBox(height: 24),
                            GameActionButton(
                              text: "VERIFY OTP",
                              isLoading: isLoading,
                              onTap: () => _verify(auth, user),
                            ),
                            const SizedBox(height: 16),
                            auth.resendSeconds > 0
                                ? ConstText(
                                    text: "Resend OTP in ${auth.resendSeconds}s",
                                    color: Colors.white38,
                                    fontSize: 12,
                                  )
                                : GestureDetector(
                                    onTap: () => auth.sendOtp(widget.phone),
                                    child: const ConstText(
                                      text: "Resend OTP",
                                      color: Color(0xFFFFD700),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ],
                        ),
                      ),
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
