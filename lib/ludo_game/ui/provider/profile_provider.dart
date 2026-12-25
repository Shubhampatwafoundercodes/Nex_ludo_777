import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/banner_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/buy_coins_list_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/get_coin_value_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/payout_details_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/profile_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/transaction_history_model.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────────────
class ProfileProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  // ── Profile state ─────────────────────────
  ProfileModel? _profile;
  bool _profileLoading = false;

  // ── Edit profile state ────────────────────
  bool _editLoading = false;
  bool _editSuccess = false;
  String? _updateErrorMessage;
  // ── Avatar state ──────────────────────────
  bool _avatarLoading = false;

  // ── Banners state ─────────────────────────
  List<BannerModel> _banners = [];
  List<BannerModel> get banners => _banners;
  bool _bannersLoading = false;
  bool get bannersLoading => _bannersLoading;

  // ── Coin packs state ─────────────────────
  List<BetValueModel>? _betValueModel;
  List<GetCoinValueModel>? _getCoinsValueModel;
  bool _betLoading = false;
  bool _addCoinLoading = false;

  // ═════════════════════════════════════════
  //  GETTERS — Profile
  // ═════════════════════════════════════════
  bool get profileLoading => _profileLoading;
  ProfileModel? get profileData => _profile;

  // Active match shortcuts
  ActiveMatchModel? get activeMatch => _profile?.activeMatch;
  bool get hasActiveMatch => activeMatch?.hasActiveMatch == true && activeMatch?.roomCode?.isNotEmpty == true;
  String? get activeMatchRoomCode => activeMatch?.roomCode;

  // Common shortcuts
  String get userId => _profile?.id?.toString() ?? '';
  String get userName => _profile?.username ?? 'Ludo For All';
  String get userMobile => _profile?.mobile ?? '';
  String get userPhone => userMobile.isNotEmpty ? '+91 $userMobile' : '';
  dynamic get coins => _profile?.coins ?? 0;
  double get walletAmount => double.tryParse(_profile?.wallet ?? '0') ?? 0.0;

  // Wallet Amounts & Limits Shortcuts
  double get cashbackAmount => _profile?.cashbackAmount ?? 0.0;
  double get winningAmount => _profile?.winningAmount ?? 0.0;
  int get minDepositAmount => _profile?.minDepositAmount ?? 10;
  int get maxDepositAmount => _profile?.maxDepositAmount ?? 50000;
  int get minWithdrawalAmount => _profile?.minWithdrawalAmount ?? 50;
  int get maxWithdrawalAmount => _profile?.maxWithdrawalAmount ?? 25000;

  // Deposit Coupon Shortcuts
  DepositCouponModel? get depositCoupon => _profile?.depositCoupon;
  String get depositCouponCode => _profile?.depositCouponCode ?? _profile?.depositCoupon?.code ?? '';
  bool get isCouponClaimed => _profile?.depositCoupon?.alreadyClaimed == true;

  bool get hasValidCoupon {
    if (_profile == null) return false;
    final code = depositCouponCode.trim();
    if (code.isEmpty) return false;

    final coupon = depositCoupon;
    if (coupon == null) return false;
    if (!coupon.isActive) return false;
    if (coupon.alreadyClaimed) return false;

    return true;
  }

  // Referral & Account shortcuts
  String get referralCode => _profile?.referralCode ?? _profile?.uniqueUid ?? _profile?.id?.toString() ?? '';
  int get friendsJoined => _profile?.friendsJoined ?? 0;
  num get totalEarned => _profile?.totalEarned ?? 0;
  String get uniqueUid => _profile?.uniqueUid ?? '';

  // Stats shortcuts
  dynamic get gamesPlayed => _profile?.stats?.totalPlayed ?? 0;
  dynamic get gamesWon => _profile?.stats?.totalWon ?? 0;
  dynamic get gamesLost => _profile?.stats?.totalLost ?? 0;
  dynamic get level => _profile?.stats?.level ?? 0;
  String get winRate => _profile?.stats?.winRate ?? '0%';

  // Avatars
  List<Avatar> get apiAvatars {
    if (_profile?.avatars != null && _profile!.avatars.isNotEmpty) {
      return _profile!.avatars;
    }
    return List.generate(
      20,
      (i) => Avatar(
        id: i + 1,
        name: 'Avatar ${i + 1}',
        avatar: 'avatars/${i + 1}.png',
        price: 0,
        isDefault: i == 0 ? 1 : 0,
        isSelected: (_selectedAvatar?.id == i + 1) ? 1 : 0,
      ),
    );
  }

  Avatar? _selectedAvatar;

  Avatar? get selectedAvatar {
    if (_selectedAvatar != null) return _selectedAvatar;
    if (apiAvatars.isEmpty) return null;
    final selected = apiAvatars.where((a) => a.isSelected == 1).toList();
    if (selected.isNotEmpty) return selected.first;
    return apiAvatars.first;
  }

  String avatarUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final cleanBase = ApiUrls.baseUrl.endsWith('/')
        ? ApiUrls.baseUrl.substring(0, ApiUrls.baseUrl.length - 1)
        : ApiUrls.baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$cleanBase$cleanPath';
  }

  String get currentAvatarUrl => avatarUrl(selectedAvatar?.avatar);

  void selectAvatarLocally(Avatar avatar) {
    _selectedAvatar = avatar;
    notifyListeners();
  }

  // ── Edit profile getters ──────────────────
  bool get editLoading => _editLoading;
  bool get editSuccess => _editSuccess;
  String? get updateErrorMessage => _updateErrorMessage;

  // ── Avatar getters ────────────────────────
  bool get avatarLoading => _avatarLoading;

  // ── Coin pack getters ─────────────────────
  List<BetValueModel>? get betValueModel => _betValueModel;
  List<GetCoinValueModel>? get getCoinsValueModel => _getCoinsValueModel;
  bool get betLoading => _betLoading;
  bool get addCoinLoading => _addCoinLoading;

  // ═════════════════════════════════════════
  //  FETCH PROFILE
  // ═════════════════════════════════════════
  Future<void> fetchProfile() async {
    _profileLoading = true;
    notifyListeners();
    try {
      final data = await _repo.profileApi();
      if (data.statusCode == 200) {
        _profile = data.data;
      } else {}
    } catch (e) {
      if (kDebugMode) print('fetchProfile error: $e');
    }
    _profileLoading = false;
    notifyListeners();
  }

  // ── Payout Details State & Methods ────────────────────────────────
  PayoutDetailsModel? _payoutDetails;
  bool _payoutLoading = false;

  PayoutDetailsModel? get payoutDetails => _payoutDetails;
  bool get payoutLoading => _payoutLoading;
  bool get hasPayoutDetails => _payoutDetails != null && _payoutDetails!.isNotEmpty;

  String get savedUpiId => _payoutDetails?.upiId ?? '';
  String get savedBankName => _payoutDetails?.bankName ?? '';
  String get savedAccountNumber => _payoutDetails?.accountNumber ?? '';
  String get savedAccountHolderName => _payoutDetails?.accountHolderName ?? '';
  String get savedIfscCode => _payoutDetails?.ifscCode ?? '';
  int? get savedAccountId => _payoutDetails?.id;

  bool _payoutFetched = false;

  Future<void> fetchPayoutDetails({bool force = false}) async {
    if (!force && _payoutFetched) return;
    if (_payoutLoading) return;

    _payoutLoading = true;
    notifyListeners();
    try {
      final res = await _repo.getPayoutDetailsApi();
      _payoutFetched = true;
      if (res.isSuccess && res.data != null) {
        _payoutDetails = res.data;
      } else {
        _payoutDetails = null;
      }
    } catch (e) {
      if (kDebugMode) print('fetchPayoutDetails error: $e');
      _payoutDetails = null;
    }
    _payoutLoading = false;
    notifyListeners();
  }

  Future<bool> savePayoutDetails(BuildContext context, Map<String, dynamic> data) async {
    _payoutLoading = true;
    notifyListeners();
    try {
      final res = await _repo.savePayoutDetailsApi(data);
      final isSuccess = res.isSuccess && res.data != null && res.data!.isNotEmpty;
      final serverMsg = res.message.isNotEmpty ? res.message : 'Failed to save payout details';

      if (isSuccess) {
        _payoutDetails = res.data;
        _payoutLoading = false;
        notifyListeners();
        if (context.mounted) AppToast.showSuccess(context, serverMsg);
        return true;
      } else {
        if (context.mounted) AppToast.showError(context, serverMsg);
      }
    } catch (e) {
      if (kDebugMode) print('savePayoutDetails error: $e');
      final errorMsg = e.toString().replaceAll('Exception:', '').trim();
      if (context.mounted) AppToast.showError(context, errorMsg.isNotEmpty ? errorMsg : 'Failed to save payout details');
    }
    _payoutLoading = false;
    notifyListeners();
    return false;
  }

  // ── Refresh (pull-to-refresh etc) ─────────
  Future<void> refreshProfile() => fetchProfile();

  Future<bool> updateProfile({String? username, String? email}) async {
    _editLoading = true;
    _editSuccess = false;
    _updateErrorMessage = null;
    notifyListeners();
    try {
      final body = <String, dynamic>{};
      if (username != null && username.trim().isNotEmpty) {
        body['username'] = username.trim();
      }
      if (email != null && email.trim().isNotEmpty) {
        body['email'] = email.trim();
      }
      if (selectedAvatar?.avatar != null && selectedAvatar!.avatar!.isNotEmpty) {
        body['avatar'] = selectedAvatar!.avatar;
      } else if (_profile?.avatar != null && _profile!.avatar!.isNotEmpty) {
        body['avatar'] = _profile!.avatar;
      }

      final response = await _repo.updateProfileAPi(body);
      
      if (response.isSuccess) {
        await fetchProfile();
        _editSuccess = true;
        _editLoading = false;
        notifyListeners();
        return true;
      } else {
        _updateErrorMessage = response.message;
        _editLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _updateErrorMessage = e.toString();
      _editLoading = false;
      notifyListeners();
      return false;
    }
  }

  void resetToCurrentAvatar() {
    _selectedAvatar = null;
    notifyListeners();
  }

  void resetEditState() {
    _editSuccess = false;
    notifyListeners();
  }

  // ═════════════════════════════════════════
  //  COIN PACKS & ADD COINS
  // ═════════════════════════════════════════
  Future<void> fetchCoinPacks() async {
    _betLoading = true;
    notifyListeners();

    try {
      final response = await _repo.buyCoinsListApi();

      if (response.isSuccess) {
        _betValueModel = response.data;
      } else {
        if (kDebugMode) {
          print("Coin Error: ${response.message}");
        }
      }
    } catch (e) {
      if (kDebugMode) print('fetchCoinPacks error: $e');
    }

    _betLoading = false;
    notifyListeners();
  }

  Future<bool> addCoins(String amount) async {
    if (amount.isEmpty) return false;
    _addCoinLoading = true;
    notifyListeners();

    try {
      final parsedCoins = int.tryParse(amount) ?? 0;
      final currentUserId = int.tryParse(userId) ?? 1;

      final body = {
        "user_id": currentUserId,
        "coins": parsedCoins,
        "description": "Added coins via wallet",
      };

      final response = await _repo.addCoinsApi(body);

      if (response.isSuccess) {
        await fetchProfile();
        // await fetchTransactionHistory(reset: true);
        _addCoinLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) print('addCoins error: $e');
    }

    _addCoinLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> getCoinValueApi() async {
    _betLoading = true;
    notifyListeners();

    try {
      final response = await _repo.getCoinsValueApi();

      if (response.isSuccess) {
        _getCoinsValueModel = response.data;
      } else {
        if (kDebugMode) {
          print("Coin Error: ${response.message}");
        }
      }
    } catch (e) {
      if (kDebugMode) print('fetchCoinPacks error: $e');
    }

    _betLoading = false;
    notifyListeners();
  }

  Future<void> fetchBanners({BuildContext? context}) async {
    _bannersLoading = true;
    notifyListeners();

    try {
      final response = await _repo.getBannersApi();

      if (response.isSuccess && response.data != null) {
        final list = response.data is List
            ? response.data as List
            : (response.data is Map && response.data['data'] is List)
                ? response.data['data'] as List
                : [];

        _banners = list
            .map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
            .where((b) => b.isActive == 1)
            .toList();
      } else {
        if (context != null) {
          AppToast.showError(context, "Something went wrong, please try after some time");
        }
      }
    } catch (e) {
      if (kDebugMode) print('fetchBanners error: $e');
      if (context != null) {
        AppToast.showError(context, "Something went wrong, please try after some time");
      }
    }

    _bannersLoading = false;
    notifyListeners();
  }

  BannerModel? get topBanner {
    final top = _banners.where((b) => b.position == 'home_top').toList();
    if (top.isNotEmpty) return top.first;
    return _banners.isNotEmpty ? _banners.first : null;
  }

  BannerModel? getBannerByTitle(String titleKey) {
    final matches = _banners.where((b) =>
      b.title.toLowerCase().trim() == titleKey.toLowerCase().trim() ||
      b.title.toLowerCase().contains(titleKey.toLowerCase())
    ).toList();
    return matches.isNotEmpty ? matches.first : null;
  }

  // ═════════════════════════════════════════
  //  LOCAL COIN UPDATE
  // ═════════════════════════════════════════
  void updateCoinsLocally(int newCoins) {
    if (_profile == null) return;
    notifyListeners();
  }

  // ═════════════════════════════════════════
  //  CLEAR — Logout pe call karo
  // ═════════════════════════════════════════
  void clear() {
    _profile = null;
    _payoutDetails = null;
    _payoutFetched = false;
    _editSuccess = false;
    _betValueModel = null;
    _getCoinsValueModel = null;
    _transactionHistory = null;
    notifyListeners();
  }

  // ── Transaction History State ──
  TransactionHistoryModel? _transactionHistory;
  TransactionHistoryModel? get transactionHistory => _transactionHistory;

  bool _txLoading = false;
  bool get txLoading => _txLoading;

  bool _txHasMore = true;
  bool get txHasMore => _txHasMore;

  int _txCurrentPage = 1;
  final int _txLimit = 20;

  Future<void> fetchTransactionHistory({bool reset = false}) async {
    if (_txLoading) return;

    if (reset) {
      _txCurrentPage = 1;
      _txHasMore = true;
    }

    if (!_txHasMore) return;

    _txLoading = true;
    notifyListeners();

    try {
      final response = await _repo.getTransactionHistoryApi(
        page: _txCurrentPage.toString(),
        limit: _txLimit.toString(),
      );

      if (response.isSuccess && response.data != null) {
        final newData = response.data!;

        if (reset || _transactionHistory == null) {
          _transactionHistory = newData;
        } else {
          final existingList = _transactionHistory?.transactions ?? [];
          final incomingList = newData.transactions;

          _transactionHistory = TransactionHistoryModel(
            transactions: [...existingList, ...incomingList],
            meta: newData.meta,
          );
        }

        if (newData.transactions.length < _txLimit) {
          _txHasMore = false;
        } else {
          _txCurrentPage++;
        }
      } else {
        if (kDebugMode) print('TX Error: ${response.message}');
      }
    } catch (e) {
      if (kDebugMode) print('fetchTransactionHistory error: $e');
    } finally {
      _txLoading = false;
      notifyListeners();
    }
  }

  // ── Settings / Legal State ──
  String _privacyPolicy = '';
  String get privacyPolicy => _parseHtml(_privacyPolicy);

  String _termsConditions = '';
  String get termsConditions => _parseHtml(_termsConditions);

  String _childSafety = '';
  String get childSafety => _parseHtml(_childSafety);

  String _virtualCoinPolicy = '';
  String get virtualCoinPolicy => _parseHtml(_virtualCoinPolicy);

  String _accountDeletionPolicy = '';
  String get accountDeletionPolicy => _parseHtml(_accountDeletionPolicy);

  String _disclaimer = '';
  String get disclaimer => _parseHtml(_disclaimer);

  String _gameInstructions = '';
  String get gameInstructions => _parseHtml(_gameInstructions);

  String _aboutUs = '';
  String get aboutUs => _parseHtml(_aboutUs);

  String _supportEmail = '';
  String get supportEmail => _supportEmail.isNotEmpty ? _supportEmail : 'support@ludogame.com';

  String _supportPhone = '';
  String get supportPhone => _supportPhone.isNotEmpty ? _supportPhone : '+910000000000';

  String _supportWhatsapp = '';
  String get supportWhatsapp => _supportWhatsapp.isNotEmpty ? _supportWhatsapp : '+910000000000';

  String _telegramLink = '';
  String get telegramLink => _telegramLink.isNotEmpty ? _telegramLink : 'https://t.me/+rZgmyLoYSaJiYjhl';

  // ── App Update Settings ──
  String _apkLink = '';
  String get apkLink => _apkLink;

  String _appVersion = '1';
  String get latestAppVersion => _appVersion;

  bool _forceUpdate = false;
  bool get forceUpdate => _forceUpdate;

  String _appNameSetting = '';
  String get appNameSetting => _appNameSetting;

  bool _settingsLoading = false;
  bool get settingsLoading => _settingsLoading;

  Future<void> fetchSettings({bool force = false}) async {
    if (!force && _privacyPolicy.isNotEmpty && _termsConditions.isNotEmpty && _apkLink.isNotEmpty) return;
    _settingsLoading = true;
    notifyListeners();

    try {
      final response = await _repo.getAllSettingsApi();
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final map = resData is Map ? resData['data'] ?? resData : null;
        if (map is Map) {
          _privacyPolicy = map['privacy_policy']?.toString() ?? '';
          _termsConditions = map['terms_conditions']?.toString() ?? '';
          _childSafety = map['child_safety']?.toString() ?? map['child_policy']?.toString() ?? '';
          _virtualCoinPolicy = map['virtual_amount_policy']?.toString() ?? map['virtual_coin_policy']?.toString() ?? '';
          _accountDeletionPolicy = map['account_deletion_policy']?.toString() ?? '';
          _disclaimer = map['disclaimer']?.toString() ?? '';
          _gameInstructions = map['game_instructions']?.toString() ?? '';
          _aboutUs = map['about_us']?.toString() ?? '';
          _supportEmail = map['support_email']?.toString() ?? '';
          _supportPhone = map['support_phone']?.toString() ?? '';
          _supportWhatsapp = map['support_whatsapp']?.toString() ?? '';
          _telegramLink = map['telegram_link']?.toString() ?? '';
          _apkLink = map['apk_link']?.toString() ?? map['apk_url']?.toString() ?? map['download_url']?.toString() ?? '';
          _appVersion = map['app_version']?.toString() ?? map['latest_version']?.toString() ?? '1';
          _forceUpdate = map['force_update'] == true || map['force_update'] == 1 || map['force_update']?.toString().toLowerCase() == 'true';
          _appNameSetting = map['app_name']?.toString() ?? 'Nex Ludo 777';

          if (map['banners'] is List && (map['banners'] as List).isNotEmpty) {
            _banners = (map['banners'] as List)
                .map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
                .where((b) => b.isActive == 1)
                .toList();
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('fetchSettings error: $e');
    }

    _settingsLoading = false;
    notifyListeners();
  }

  // ── Payment Methods State & Methods ──
  List<dynamic> _paymentMethods = [];
  bool _paymentMethodsLoading = false;
  String? _paymentUpiId;
  String? _paymentQrImageUrl;

  List<dynamic> get paymentMethods => _paymentMethods;
  bool get paymentMethodsLoading => _paymentMethodsLoading;
  String? get paymentUpiId => _paymentUpiId;
  String? get paymentQrImageUrl => _paymentQrImageUrl;

  Future<void> fetchPaymentMethods({bool force = false}) async {
    if (!force && _paymentUpiId != null && _paymentQrImageUrl != null) return;
    _paymentMethodsLoading = true;
    notifyListeners();

    try {
      final res = await _repo.getPaymentMethodsApi();
      if (res.isSuccess && res.data != null) {
        final List rawData = res.data is List
            ? res.data as List
            : (res.data is Map && res.data['data'] is List)
                ? res.data['data'] as List
                : [];

        _paymentMethods = rawData;

        if (rawData.isNotEmpty) {
          final activeItem = rawData.firstWhere(
            (item) => item is Map && (item['is_active'] == true || item['is_active'] == 1),
            orElse: () => rawData.first,
          );

          if (activeItem is Map) {
            _paymentUpiId = activeItem['upi_id']?.toString();
            final rawQr = activeItem['qr_image']?.toString() ?? '';
            if (rawQr.isNotEmpty) {
              final cleanBase = ApiUrls.baseUrl.endsWith('/')
                  ? ApiUrls.baseUrl.substring(0, ApiUrls.baseUrl.length - 1)
                  : ApiUrls.baseUrl;
              final cleanPath = rawQr.startsWith('/') ? rawQr : '/$rawQr';
              _paymentQrImageUrl = rawQr.startsWith('http') ? rawQr : '$cleanBase$cleanPath';
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('fetchPaymentMethods error: $e');
    }

    _paymentMethodsLoading = false;
    notifyListeners();
  }

  // ── Change Password State & Methods ──
  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _changePasswordLoading = false;

  bool get obscureOldPassword => _obscureOldPassword;
  bool get obscureNewPassword => _obscureNewPassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  bool get changePasswordLoading => _changePasswordLoading;

  void toggleOldPasswordVisibility() {
    _obscureOldPassword = !_obscureOldPassword;
    notifyListeners();
  }

  void toggleNewPasswordVisibility() {
    _obscureNewPassword = !_obscureNewPassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  void resetPasswordVisibility() {
    _obscureOldPassword = true;
    _obscureNewPassword = true;
    _obscureConfirmPassword = true;
    _changePasswordLoading = false;
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
    required BuildContext context,
  }) async {
    if (oldPassword.trim().isEmpty) {
      AppToast.showError(context, 'Please enter your current password');
      return false;
    }

    if (newPassword.trim().isEmpty) {
      AppToast.showError(context, 'Please enter a new password');
      return false;
    }

    if (newPassword.trim().length < 6) {
      AppToast.showError(context, 'New password must be at least 6 characters');
      return false;
    }

    if (confirmPassword.trim().isEmpty) {
      AppToast.showError(context, 'Please confirm your new password');
      return false;
    }

    if (newPassword.trim() != confirmPassword.trim()) {
      AppToast.showError(context, 'New passwords do not match');
      return false;
    }

    _changePasswordLoading = true;
    notifyListeners();

    try {
      final res = await _repo.changePasswordApi(
        oldPassword: oldPassword.trim(),
        newPassword: newPassword.trim(),
        confirmPassword: confirmPassword.trim(),
      );

      _changePasswordLoading = false;
      notifyListeners();

      if (res.isSuccess) {
        // Extract new session token from API response
        final dataMap = res.data is Map ? res.data : null;
        final tokenObj = dataMap != null ? dataMap['data'] ?? dataMap : null;
        final newToken = tokenObj is Map ? tokenObj['token']?.toString() : null;

        if (newToken != null && newToken.isNotEmpty && context.mounted) {
          await context.read<UserProvider>().updateToken(newToken);
        }

        if (context.mounted) {
          AppToast.showSuccess(
            context,
            res.message.isNotEmpty ? res.message : 'Password changed successfully',
          );
        }
        return true;
      } else {
        if (context.mounted) {
          AppToast.showError(
            context,
            res.message.isNotEmpty ? res.message : 'Failed to change password',
          );
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('changePassword error: $e');
      _changePasswordLoading = false;
      notifyListeners();

      if (context.mounted) {
        AppToast.showError(context, 'Failed to update password: $e');
      }
      return false;
    }
  }

  String _parseHtml(String htmlString) {
    if (htmlString.isEmpty) return '';
    final exp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: true);
    return htmlString
        .replaceAll(exp, '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
