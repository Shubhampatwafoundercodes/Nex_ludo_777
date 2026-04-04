import 'package:flutter/foundation.dart';
import 'package:ludo_game/ludo_game/repo/auth_repo.dart';

import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';

// enum AuthState { idle, loading, otpSent, verified, error }
//
// // ─────────────────────────────────────────────────────
// // AuthProvider — Login, OTP, Profile
// // ─────────────────────────────────────────────────────
// class AuthProvider extends ChangeNotifier {
//   final AuthRepository _repo = AuthRepository();
//
//   // ── Auth state ──
//   AuthState _state   = AuthState.idle;
//   String _errorMsg   = '';
//   String _phone      = '';
//   int _resendSeconds = 0;
//
//   // ── Profile state ──
//   ProfileModel? _profile;
//   bool _profileLoading = false;
//
//   // ── Auth getters ──
//   AuthState get state        => _state;
//   String    get errorMsg     => _errorMsg;
//   String    get phone        => _phone;
//   int       get resendSeconds => _resendSeconds;
//   bool      get isLoading    => _state == AuthState.loading;
//
//   // ── Profile getters — directly Data se ──
//   ProfileModel? get profile       => _profile;
//   bool          get profileLoading => _profileLoading;
//   Data?         get profileData   => _profile?.data;
//
//   String get userName    => _profile?.data?.username  ?? 'Ludo King';
//   String get userMobile  => _profile?.data?.mobile    ?? '';
//   String get userPhone   => userMobile.isNotEmpty ? '+91 $userMobile' : '';
//   int    get coins       => _profile?.data?.coins     ?? 0;
//   double get walletAmount => double.tryParse(_profile?.data?.wallet ?? '0') ?? 0.0;
//   int    get gamesPlayed => _profile?.data?.stats?.totalPlayed ?? 0;
//   int    get gamesWon    => _profile?.data?.stats?.totalWon    ?? 0;
//   int    get gamesLost   => _profile?.data?.stats?.totalLost   ?? 0;
//   String get winRate     => _profile?.data?.stats?.winRate     ?? '0%';
//   List<Avatar> get apiAvatars => _profile?.data?.avatars ?? [];
//
//   void _setState(AuthState s) {
//     _state = s;
//     notifyListeners();
//   }
//
//   // ── Step 1: Send OTP ──
//   Future<void> sendOtp(String phoneNumber) async {
//     if (phoneNumber.length != 10) {
//       _errorMsg = 'Enter valid 10-digit number';
//       _setState(AuthState.error);
//       return;
//     }
//     _phone = phoneNumber;
//     _setState(AuthState.loading);
//     try {
//       await _repo.loginApi({'mobile': phoneNumber});
//       _startResendTimer();
//       _setState(AuthState.otpSent);
//     } catch (e) {
//       _errorMsg = e.toString();
//       _setState(AuthState.error);
//     }
//   }
//
//   // ── Step 2: Verify OTP ──
//   Future<bool> verifyOtp(String otp, UserProvider userProvider) async {
//     if (otp.length < 4) return false;
//     _setState(AuthState.loading);
//     try {
//       final response = await _repo.verifyOtpApi(_phone, otp);
//       if (response['success'] == true) {
//         final data  = response['data'];
//         final user  = data['user'];
//         final token = data['token'].toString();
//         final userId = user['id'].toString();
//
//         // ✅ Sirf token + mobile SharedPrefs mein
//         await userProvider.saveUser(
//           userId: userId,
//           token:  token,
//           // mobile: _phone,
//         );
//
//         // ✅ Profile fetch karo
//         await fetchProfile();
//
//         _setState(AuthState.verified);
//         return true;
//       } else {
//         _errorMsg = response['message'] ?? 'OTP failed';
//         _setState(AuthState.error);
//         return false;
//       }
//     } catch (e) {
//       _errorMsg = e.toString();
//       _setState(AuthState.error);
//       return false;
//     }
//   }
//
//   // ── Profile fetch ──
//   Future<void> fetchProfile() async {
//     _profileLoading = true;
//     notifyListeners();
//     try {
//       _profile = await _repo.profileApi();
//     } catch (e) {
//       if (kDebugMode) print('fetchProfile error: $e');
//     }
//     _profileLoading = false;
//     notifyListeners();
//   }
//
//   void _startResendTimer() {
//     _resendSeconds = 30;
//     notifyListeners();
//     Future.doWhile(() async {
//       await Future.delayed(const Duration(seconds: 1));
//       if (_resendSeconds <= 0) return false;
//       _resendSeconds--;
//       notifyListeners();
//       return _resendSeconds > 0;
//     });
//   }
//
//   void reset() {
//     _state     = AuthState.idle;
//     _errorMsg  = '';
//     _profile   = null;
//     notifyListeners();
//   }
//   BetValueModel? _betValueModel;
//   bool _betLoading = false;
//   BetValueModel? get betValueModel  => _betValueModel;
//   bool         get betLoading     => _betLoading;
//
//
//
//   Future<void> fetchCoinPacks() async {
//     _betLoading = true;
//     notifyListeners();
//     try {
//       _betValueModel = await _repo.buyCoinsListApi();
//     } catch (e) {
//       if (kDebugMode) print('fetchCoinPacks error: $e');
//     }
//     _betLoading = false;
//     notifyListeners();
//   }
//
//
//
// }



// ─────────────────────────────────────────────────────
// Transaction model (wallet ke liye)
// ─────────────────────────────────────────────────────


import 'package:flutter/foundation.dart';
import 'package:ludo_game/ludo_game/repo/auth_repo.dart';
import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';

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
      _errorMsg = 'Enter valid 10-digit number';
      _setState(AuthState.error);
      return;
    }
    _phone = phoneNumber;
    _setState(AuthState.loading);
    try {
      await _repo.loginApi({'mobile': phoneNumber});
      _startResendTimer();
      _setState(AuthState.otpSent);
    } catch (e) {
      _errorMsg = e.toString();
      _setState(AuthState.error);
    }
  }

  // ── Step 2: Verify OTP ───────────────────
  // ProfileProvider pass karo — verify hone pe profile fetch hoga
  Future<bool> verifyOtp(
      String otp,
      UserProvider userProvider,
      ProfileProvider profileProvider,
      ) async {
    if (otp.length < 4) return false;
    _setState(AuthState.loading);
    try {
      final response = await _repo.verifyOtpApi(_phone, otp);
      if (response['success'] == true) {
        final data   = response['data'];
        final user   = data['user'];
        final token  = data['token'].toString();
        final userId = user['id'].toString();

        // Token + userId save karo
        await userProvider.saveUser(userId: userId, token: token);

        await profileProvider.fetchProfile();

        _setState(AuthState.verified);
        return true;
      } else {
        _errorMsg = response['message'] ?? 'Invalid OTP';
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

