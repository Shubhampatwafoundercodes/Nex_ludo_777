import 'package:flutter/material.dart';

enum AuthState { idle, loading, otpSent, verified, error }

class AuthProvider extends ChangeNotifier {
  AuthState _state = AuthState.idle;
  String _phone = '';
  String _enteredOtp = '';
  String _errorMsg = '';
  int _resendSeconds = 30;

  AuthState get state => _state;
  String get phone => _phone;
  String get errorMsg => _errorMsg;
  int get resendSeconds => _resendSeconds;

  /// Step 1 → Send OTP
  Future<void> sendOtp(String phone) async {
    _phone = phone;
    _state = AuthState.loading;
    _errorMsg = '';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2)); // simulate API

    if (phone.length != 10) {
      _state = AuthState.error;
      _errorMsg = 'Enter a valid 10-digit number';
    } else {
      _state = AuthState.otpSent;
      _startResendTimer();
    }
    notifyListeners();
  }

  /// Step 2 → Verify OTP
  Future<bool> verifyOtp(String otp) async {
    _state = AuthState.loading;
    _errorMsg = '';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // simulate API

    // Demo: accept "1234" as valid OTP
    if (otp == '1234') {
      _state = AuthState.verified;
      notifyListeners();
      return true;
    } else {
      _state = AuthState.error;
      _errorMsg = 'Invalid OTP. Try 1234 for demo.';
      notifyListeners();
      return false;
    }
  }

  void _startResendTimer() {
    _resendSeconds = 30;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (_resendSeconds > 0) {
        _resendSeconds--;
        notifyListeners();
        return true;
      }
      return false;
    });
  }

  void reset() {
    _state = AuthState.idle;
    _phone = '';
    _enteredOtp = '';
    _errorMsg = '';
    notifyListeners();
  }
}



class Transaction {
  final String type; // '+' or '-'
  final int amount;
  final String desc;
  final String time;

  const Transaction({
    required this.type,
    required this.amount,
    required this.desc,
    required this.time,
  });
}

class UserProvider extends ChangeNotifier {
  // ── Profile ──────────────────────────────────────────────
  String _userName = 'Ludo King';
  String _userPhone = '+91 98765 43210';
  String _avatarEmoji = '👑';
  int _gamesPlayed = 47;
  int _gamesWon = 23;

  String get userName => _userName;
  String get userPhone => _userPhone;
  String get avatarEmoji => _avatarEmoji;
  int get gamesPlayed => _gamesPlayed;
  int get gamesWon => _gamesWon;

  void updateName(String name) {
    if (name.trim().isEmpty) return;
    _userName = name.trim();
    notifyListeners();
  }

  void updateAvatar(String emoji) {
    _avatarEmoji = emoji;
    notifyListeners();
  }

  void setPhone(String phone) {
    _userPhone = '+91 $phone';
    notifyListeners();
  }

  // ── Wallet ────────────────────────────────────────────────
  int _coins = 1250;

  int get coins => _coins;

  final List<Transaction> _transactions = [
    Transaction(type: '+', amount: 500, desc: 'Coins added', time: '2h ago'),
    Transaction(type: '-', amount: 50, desc: 'Game entry fee', time: '5h ago'),
    Transaction(type: '+', amount: 200, desc: 'Win reward', time: '1d ago'),
    Transaction(type: '-', amount: 50, desc: 'Game entry fee', time: '1d ago'),
    Transaction(type: '+', amount: 100, desc: 'Coins added', time: '2d ago'),
  ];

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  bool _buyingCoins = false;
  bool get buyingCoins => _buyingCoins;

  Future<void> buyCoins(int amount, String desc) async {
    _buyingCoins = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2)); // simulate payment

    _coins += amount;
    _transactions.insert(
      0,
      Transaction(
        type: '+',
        amount: amount,
        desc: desc,
        time: 'Just now',
      ),
    );
    _buyingCoins = false;
    notifyListeners();
  }

  void spendCoins(int amount, String desc) {
    if (_coins < amount) return;
    _coins -= amount;
    _transactions.insert(
      0,
      Transaction(
        type: '-',
        amount: amount,
        desc: desc,
        time: 'Just now',
      ),
    );
    notifyListeners();
  }

  // ── Logout ────────────────────────────────────────────────
  void logout() {
    _userName = 'Ludo King';
    _userPhone = '';
    _avatarEmoji = '👑';
    _gamesPlayed = 0;
    _gamesWon = 0;
    _coins = 0;
    _transactions.clear();
    notifyListeners();
  }
}