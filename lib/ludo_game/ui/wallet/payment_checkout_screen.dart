import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class PaymentCheckoutScreen extends StatefulWidget {
  final int amount;
  final String? couponCode;

  const PaymentCheckoutScreen({
    super.key,
    required this.amount,
    this.couponCode,
  });

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  final AuthRepository _repo = AuthRepository();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  String? _base64Screenshot;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileProvider>().fetchPaymentMethods();
      }
    });
  }

  Future<void> _pickScreenshot() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1080,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      final base64Str = base64Encode(bytes);

      setState(() {
        _selectedImage = File(image.path);
        _base64Screenshot = 'data:image/png;base64,$base64Str';
      });

      if (mounted) {
        AppToast.showSuccess(context, 'Screenshot uploaded successfully!');
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, 'Failed to pick image: $e');
      }
    }
  }

  Future<void> _submitDeposit() async {
    if (_base64Screenshot == null || _base64Screenshot!.isEmpty) {
      AppToast.showError(context, 'Please upload a payment screenshot proof');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final res = await _repo.submitDepositApi(
        amount: widget.amount,
        screenshotBase64: _base64Screenshot!,
        couponCode: widget.couponCode,
      );

      if (!mounted) return;

      if (res.isSuccess) {
        AppToast.showSuccess(
          context,
          res.message.isNotEmpty
              ? res.message
              : 'Deposit request submitted successfully! Pending approval.',
        );
        context.read<ProfileProvider>().fetchProfile();
        Navigator.pop(context);
      } else {
        AppToast.showError(
          context,
          res.message.isNotEmpty ? res.message : 'Deposit submission failed',
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, 'Error submitting deposit: $e');
      }
    }

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _copyUpiId(String? upiId) {
    if (upiId == null || upiId.isEmpty) return;
    Clipboard.setData(ClipboardData(text: upiId));
    AppToast.showSuccess(context, 'UPI ID copied to clipboard!');
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final isLoadingMethods = profile.paymentMethodsLoading;
    final upiId = profile.paymentUpiId;
    final qrImageUrl = profile.paymentQrImageUrl;

    final bool isScreenshotUploaded = _base64Screenshot != null && _base64Screenshot!.isNotEmpty;
    final bool canSubmit = isScreenshotUploaded && !_isSubmitting;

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
          'Payment Checkout',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Summary Card ─────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DEPOSIT AMOUNT',
                          style: TextStyle(
                            color: Color(0xFFA5B4FC),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${widget.amount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    if (widget.couponCode != null && widget.couponCode!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF34D399)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.stars_rounded, color: Color(0xFF34D399), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              widget.couponCode!,
                              style: const TextStyle(
                                color: Color(0xFF34D399),
                                fontSize: 12,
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

              const SizedBox(height: 24),

              if (isLoadingMethods)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(color: Color(0xFF6366F1)),
                  ),
                )
              else ...[
                // ── UPI ID Card ──────────────────────────────────────
                if (upiId != null && upiId.isNotEmpty) ...[
                  const Text(
                    'PAY VIA UPI ID',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B35),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF818CF8), size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            upiId,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _copyUpiId(upiId),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4C1D95),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.copy_rounded, color: Colors.white, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'COPY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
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
                ],

                // ── QR Code Card ─────────────────────────────────────
                if (qrImageUrl != null && qrImageUrl.isNotEmpty) ...[
                  const Text(
                    'PAY VIA QR CODE',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: qrImageUrl,
                            height: 180,
                            width: 180,
                            fit: BoxFit.contain,
                            placeholder: (_, __) => const SizedBox(
                              height: 180,
                              width: 180,
                              child: Center(child: CircularProgressIndicator(color: Color(0xFF6366F1))),
                            ),
                            errorWidget: (_, __, ___) => const Icon(Icons.qr_code_2_rounded, size: 100, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Scan using GPay, PhonePe, Paytm, or any UPI App',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ── UPLOAD PAYMENT PROOF SECTION (Visible by Default) ──────
                const Text(
                  'UPLOAD PAYMENT PROOF',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),

                GestureDetector(
                  onTap: _pickScreenshot,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _selectedImage != null
                            ? const Color(0xFF10B981)
                            : const Color(0xFF334155),
                        width: _selectedImage != null ? 1.5 : 1.0,
                      ),
                    ),
                    child: _selectedImage != null
                        ? Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImage!,
                                  height: 60,
                                  width: 60,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Screenshot Selected',
                                      style: TextStyle(
                                        color: Color(0xFF10B981),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Tap to change image',
                                      style: TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11,
                                        fontFamily: 'Poppins',
                                      ),

                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 24),
                            ],
                          )
                        : const Column(
                            children: [
                              Icon(Icons.cloud_upload_rounded, color: Color(0xFF818CF8), size: 36),
                              SizedBox(height: 8),
                              Text(
                                'Tap to Upload Payment Screenshot',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Required to verify your deposit',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // Submit Payment Proof Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: canSubmit ? _submitDeposit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canSubmit ? const Color(0xFF10B981) : const Color(0xFF1E293B),
                      disabledBackgroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: canSubmit ? 4 : 0,
                    ),
                    child: _isSubmitting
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
                              Icon(
                                isScreenshotUploaded ? Icons.check_circle_rounded : Icons.lock_rounded,
                                color: canSubmit ? Colors.white : const Color(0xFF64748B),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isScreenshotUploaded
                                    ? 'SUBMIT PAYMENT PROOF'
                                    : 'UPLOAD SCREENSHOT TO SUBMIT',
                                style: TextStyle(
                                  color: canSubmit ? Colors.white : const Color(0xFF64748B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
