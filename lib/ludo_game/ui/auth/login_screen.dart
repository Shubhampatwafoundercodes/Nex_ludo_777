import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nex_ludo_777/ludo_game/res/app_router.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_text_field.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/policy_detail_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/auth_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class PremiumLudoLogin extends StatefulWidget {
  const PremiumLudoLogin({super.key});

  @override
  State<PremiumLudoLogin> createState() => _PremiumLudoLoginState();
}

class _PremiumLudoLoginState extends State<PremiumLudoLogin> {
  bool isLoginTab = true;

  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController confirmPassCtrl = TextEditingController();
  final TextEditingController referralCtrl = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  String? localErrorMsg;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;
  late final TapGestureRecognizer _refundRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = _onTermsTap;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _onPrivacyTap;
    _refundRecognizer = TapGestureRecognizer()..onTap = _onRefundTap;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileProvider>().fetchSettings();
      }
    });
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _refundRecognizer.dispose();
    phoneCtrl.dispose();
    passCtrl.dispose();
    nameCtrl.dispose();
    emailCtrl.dispose();
    confirmPassCtrl.dispose();
    referralCtrl.dispose();
    super.dispose();
  }

  void _onTermsTap() {
    final p = context.read<ProfileProvider>();
    _openPolicy(
      context,
      "Terms & Conditions",
      p.termsConditions.isNotEmpty
          ? p.termsConditions
          : 'Nex Ludo 777 Terms & Conditions details.',
    );
  }

  void _onPrivacyTap() {
    final p = context.read<ProfileProvider>();
    _openPolicy(
      context,
      "Privacy Policy",
      p.privacyPolicy.isNotEmpty
          ? p.privacyPolicy
          : 'Nex Ludo 777 Privacy Policy details.',
    );
  }

  void _onRefundTap() {
    final p = context.read<ProfileProvider>();
    _openPolicy(
      context,
      "Refund Policy",
      p.virtualCoinPolicy.isNotEmpty
          ? p.virtualCoinPolicy
          : (p.disclaimer.isNotEmpty
              ? p.disclaimer
              : 'Nex Ludo 777 Refund Policy details.'),
    );
  }

  void _openPolicy(BuildContext context, String title, String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PolicyDetailScreen(title: title, content: content),
      ),
    );
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final profile = context.read<ProfileProvider>();
    final telegramUrl = profile.telegramLink.isNotEmpty
        ? profile.telegramLink
        : 'https://t.me/+rZgmyLoYSaJiYjhl';

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).padding.bottom;
        return Container(
          padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset > 0 ? bottomInset + 16 : 24),
          decoration: const BoxDecoration(
            color: Color(0xFF130F2A),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF0284C7).withOpacity(0.3),
                  ),
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Color(0xFF38BDF8),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'To reset or change your password, please contact Admin or Customer Support on Telegram.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.4,
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    try {
                      final uri = Uri.parse(telegramUrl.trim());
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        await launchUrl(uri, mode: LaunchMode.platformDefault);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        AppToast.showError(context, 'Could not open Telegram link');
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                  label: const Text(
                    'CONTACT SUPPORT ON TELEGRAM',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'CLOSE',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _switchTab(bool login) {
    if (isLoginTab == login) return;
    setState(() {
      isLoginTab = login;
      localErrorMsg = null;
    });
    context.read<AuthProvider>().reset();
  }

  Future<void> _handleSubmit() async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final profileProvider = context.read<ProfileProvider>();

    final mobile = phoneCtrl.text.trim();
    final password = passCtrl.text.trim();

    setState(() {
      localErrorMsg = null;
    });

    if (mobile.isEmpty || mobile.length != 10) {
      setState(() {
        localErrorMsg = 'Please enter a valid 10-digit mobile number';
      });
      return;
    }

    if (password.isEmpty) {
      setState(() {
        localErrorMsg = 'Please enter password';
      });
      return;
    }

    if (isLoginTab) {
      final success = await authProvider.loginWithPassword(
        mobile: mobile,
        password: password,
        userProvider: userProvider,
        profileProvider: profileProvider,
      );

      if (!mounted) return;
      if (success) {
        context.go(AppRouter.home);
      }
    } else {
      final name = nameCtrl.text.trim();
      if (name.isEmpty) {
        setState(() {
          localErrorMsg = 'Please enter your Full Name';
        });
        return;
      }

      final confirmPass = confirmPassCtrl.text.trim();
      if (confirmPass != password) {
        setState(() {
          localErrorMsg = 'Passwords do not match';
        });
        return;
      }

      final success = await authProvider.registerUser(
        mobile: mobile,
        password: password,
        username: name,
        email: emailCtrl.text.trim(),
        referralCode: referralCtrl.text.trim(),
        userProvider: userProvider,
        profileProvider: profileProvider,
      );

      if (!mounted) return;
      if (success) {
        context.go(AppRouter.home);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (ctx, auth, _) {
        final isLoading = auth.state == AuthState.loading;
        final errorText = localErrorMsg ?? (auth.state == AuthState.error ? auth.errorMsg : null);

        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF060412),
                  Color(0xFF0E0926),
                  Color(0xFF160E36),
                  Color(0xFF090618),
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),

                      // ── Compact App Logo ──────────────────────────────────
                      Image.asset(
                        'assets/uiImage/ludo_logo.png',
                        height: 95,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 6),

                      ConstText(
                        text: "PREMIUM GAMING",
                        color: const Color(0xFF9E87F5),
                        fontSize: 11,
                        letterSpacing: 3.0,
                        fontWeight: FontWeight.w700,
                      ),

                      const SizedBox(height: 20),

                      // ── Enhanced Glassmorphic Card Container ───────────────
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: const Color(0xFF130F2A).withOpacity(0.92),
                          border: Border.all(
                            color: const Color(0xFF7C4DFF).withOpacity(0.22),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.7),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                            BoxShadow(
                              color: const Color(0xFF7C4DFF).withOpacity(0.18),
                              blurRadius: 25,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ── Tab Switcher (Login / Sign Up) ─────────────
                            Container(
                              height: 48,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A071E),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _switchTab(true),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          gradient: isLoginTab
                                              ? const LinearGradient(
                                                  colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                                                )
                                              : null,
                                          color: isLoginTab ? null : Colors.transparent,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          "Login",
                                          style: TextStyle(
                                            color: isLoginTab ? Colors.white : Colors.white60,
                                            fontWeight: isLoginTab ? FontWeight.bold : FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _switchTab(false),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          gradient: !isLoginTab
                                              ? const LinearGradient(
                                                  colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                                                )
                                              : null,
                                          color: !isLoginTab ? null : Colors.transparent,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          "Sign Up",
                                          style: TextStyle(
                                            color: !isLoginTab ? Colors.white : Colors.white60,
                                            fontWeight: !isLoginTab ? FontWeight.bold : FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            // ── Subtitle / Header inside Card ─────────────
                            Text(
                              isLoginTab ? "Welcome Back!" : "Create Account",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isLoginTab
                                  ? "Enter your mobile number & password to continue"
                                  : "Fill details below to register your account",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.55),
                                fontSize: 12,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // ── Reusable AppTextField Components ────────────
                            if (!isLoginTab) ...[
                              // Username Field
                              AppTextField(
                                controller: nameCtrl,
                                hintText: "Full Name",
                                prefixIcon: Icons.person_outline,
                                keyboardType: TextInputType.name,
                              ),
                              const SizedBox(height: 14),

                              // Email Field
                              AppTextField(
                                controller: emailCtrl,
                                hintText: "Email Address (Optional)",
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Mobile Number Field using AppTextField
                            AppTextField(
                              controller: phoneCtrl,
                              hintText: "Mobile Number",
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              prefixWidget: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 14),
                                    child: Text(
                                      "+91",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 20,
                                    color: Colors.white24,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Password Field using AppTextField
                            AppTextField(
                              controller: passCtrl,
                              hintText: "Password",
                              prefixIcon: Icons.lock_outline,
                              obscureText: obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                                  color: Colors.white60,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    obscurePassword = !obscurePassword;
                                  });
                                },
                              ),
                            ),

                            // Forgot Password Link (Only in Login Tab)
                            if (isLoginTab) ...[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () => _showForgotPasswordDialog(context),
                                  child: const Text(
                                    "Forgot Password?",
                                    style: TextStyle(
                                      color: Color(0xFF9E87F5),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            if (!isLoginTab) ...[
                              const SizedBox(height: 14),
                              // Confirm Password Field using AppTextField
                              AppTextField(
                                controller: confirmPassCtrl,
                                hintText: "Confirm Password",
                                prefixIcon: Icons.lock_outline,
                                obscureText: obscureConfirmPassword,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                    color: Colors.white60,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscureConfirmPassword = !obscureConfirmPassword;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                              // Referral Code Field (Optional)
                              AppTextField(
                                controller: referralCtrl,
                                hintText: "Referral Code (Optional)",
                                prefixIcon: Icons.card_giftcard_rounded,
                                textCapitalization: TextCapitalization.characters,
                              ),
                            ],

                            // Error Display
                            if (errorText != null && errorText.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.redAccent.withOpacity(0.35),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        errorText,
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 22),

                            // ── Theme-Matching Purple/Indigo Action Button ───
                            GestureDetector(
                              onTap: isLoading ? null : _handleSubmit,
                              child: Container(
                                height: 50,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF7C4DFF),
                                      Color(0xFF536DFE),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF7C4DFF).withOpacity(0.4),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Text(
                                        isLoginTab ? "LOGIN" : "REGISTER",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Terms & Policies Footer
                            Text.rich(
                              TextSpan(
                                text: "By continuing you agree to our ",
                                children: [
                                  TextSpan(
                                    text: "Terms",
                                    recognizer: _termsRecognizer,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  const TextSpan(text: " & "),
                                  TextSpan(
                                    text: "Privacy Policy",
                                    recognizer: _privacyRecognizer,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  const TextSpan(text: " • "),
                                  TextSpan(
                                    text: "Refund Policy",
                                    recognizer: _refundRecognizer,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.55),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
