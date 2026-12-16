import 'package:flutter/foundation.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';

enum AuthState { idle, loading, otpSent, verified, error }

// ─────────────────────────────────────────────────────
//  AuthProvider — SIRF Login / OTP / Logout logic
//  Profile ka kuch bhi nahi hai yahan
// ─────────────────────────────────────────────────────
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  AuthState _state      = AuthState.idle;
  String    _errorMsg   = '';
  String    _phone      = '';
  int       _resendSeconds = 0;

  // ── Getters ──────────────────────────────
  AuthState get state          => _state;
  String    get errorMsg       => _errorMsg;
  String    get phone          => _phone;
  int       get resendSeconds  => _resendSeconds;
  bool      get isLoading      => _state == AuthState.loading;

  void _setState(AuthState s) {
    _state = s;
    notifyListeners();
  }

  // ── Step 1: Send OTP ─────────────────────
  Future<void> sendOtp(String phoneNumber) async {
    if (phoneNumber.length != 10) {
      _errorMsg = 'Enter valid number';
      _setState(AuthState.error);
      return;
    }

    _phone = phoneNumber;
    _setState(AuthState.loading);

    try {
      final response = await _repo.loginApi({'mobile': phoneNumber});

      if (response.isSuccess) {
        _startResendTimer();
        _setState(AuthState.otpSent);
      } else {
        _errorMsg = response.message;
        _setState(AuthState.error);
      }
    } catch (e) {
      _errorMsg = e.toString();
      _setState(AuthState.error);
    }
  }

  Future<bool> verifyOtp(
      String otp,
      UserProvider userProvider,
      ProfileProvider profileProvider,
      ) async {
    if (otp.length < 4) return false;

    _setState(AuthState.loading);

    try {
      final response = await _repo.verifyOtpApi(_phone, otp);

      if (response.isSuccess) {
        final data = response.data;

        final user = data['user'];
        final token = data['token'].toString();
        final userId = user['id'].toString();

        await userProvider.saveUser(userId: userId, token: token);

        await profileProvider.fetchProfile();

        _setState(AuthState.verified);
        return true;
      } else {
        _errorMsg = response.message;
        _setState(AuthState.error);
        return false;
      }
    } catch (e) {
      _errorMsg = e.toString();
      _setState(AuthState.error);
      return false;
    }
  }

  void _startResendTimer() {
    _resendSeconds = 30;
    notifyListeners();
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (_resendSeconds <= 0) return false;
      _resendSeconds--;
      notifyListeners();
      return _resendSeconds > 0;
    });
  }

  // ── Password Login ───────────────────────
  Future<bool> loginWithPassword({
    required String mobile,
    required String password,
    required UserProvider userProvider,
    required ProfileProvider profileProvider,
  }) async {
    if (mobile.trim().length != 10) {
      _errorMsg = 'Enter valid 10-digit mobile number';
      _setState(AuthState.error);
      return false;
    }
    if (password.trim().isEmpty) {
      _errorMsg = 'Please enter password';
      _setState(AuthState.error);
      return false;
    }

    _setState(AuthState.loading);

    try {
      final response = await _repo.loginWithPasswordApi(
        mobile.trim(),
        password.trim(),
      );

      if (response.isSuccess) {
        final data = response.data;
        final user = data['user'];
        final token = data['token'].toString();
        final userId = user['id'].toString();

        await userProvider.saveUser(userId: userId, token: token);
        await profileProvider.fetchProfile();

        _setState(AuthState.verified);
        return true;
      } else {
        _errorMsg = response.message.isNotEmpty ? response.message : 'Login failed';
        _setState(AuthState.error);
        return false;
      }
    } catch (e) {
      _errorMsg = e.toString();
      _setState(AuthState.error);
      return false;
    }
  }

  // ── Register User ────────────────────────
  Future<bool> registerUser({
    required String mobile,
    required String password,
    String username = '',
    String email = '',
    String referralCode = '',
    required UserProvider userProvider,
    required ProfileProvider profileProvider,
  }) async {
    if (username.trim().isEmpty) {
      _errorMsg = 'Please enter your Full Name';
      _setState(AuthState.error);
      return false;
    }
    if (mobile.trim().length != 10) {
      _errorMsg = 'Enter valid 10-digit mobile number';
      _setState(AuthState.error);
      return false;
    }
    if (password.trim().isEmpty) {
      _errorMsg = 'Please enter password';
      _setState(AuthState.error);
      return false;
    }

    _setState(AuthState.loading);

    try {
      final response = await _repo.registerApi(
        mobile: mobile.trim(),
        password: password.trim(),
        username: username.trim(),
        email: email.trim(),
        referralCode: referralCode.trim(),
      );

      if (response.isSuccess) {
        final data = response.data;
        final user = data['user'];
        final token = data['token'].toString();
        final userId = user['id'].toString();

        await userProvider.saveUser(userId: userId, token: token);
        await profileProvider.fetchProfile();

        _setState(AuthState.verified);
        return true;
      } else {
        _errorMsg = response.message.isNotEmpty ? response.message : 'Registration failed';
        _setState(AuthState.error);
        return false;
      }
    } catch (e) {
      _errorMsg = e.toString();
      _setState(AuthState.error);
      return false;
    }
  }

  // ── Reset (logout ya back) ────────────────
  void reset() {
    _state    = AuthState.idle;
    _errorMsg = '';
    _phone    = '';
    notifyListeners();
  }
}


// ─────────────────────────────────────────────────────
//  Transaction model (wallet history ke liye)
// ─────────────────────────────────────────────────────
class Transaction {
  final String type;
  final int    amount;
  final String desc;
  final String time;

  const Transaction({
    required this.type,
    required this.amount,
    required this.desc,
    required this.time,
  });
}

