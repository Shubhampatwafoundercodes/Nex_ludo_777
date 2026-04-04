import 'package:flutter/foundation.dart';
import 'package:ludo_game/ludo_game/repo/auth_repo.dart';
import 'package:ludo_game/ludo_game/repo/model/buy_coins_list_model.dart';
import 'package:ludo_game/ludo_game/repo/model/profile_model.dart';
import 'package:ludo_game/ludo_game/res/api_urls.dart';


// ─────────────────────────────────────────────────────
class ProfileProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  // ── Profile state ─────────────────────────
  ProfileModel? _profile;
  bool          _profileLoading = false;

  // ── Edit profile state ────────────────────
  bool    _editLoading = false;
  bool    _editSuccess = false;
  // ── Avatar state ──────────────────────────
  bool    _avatarLoading = false;

  // ── Coin packs state ─────────────────────
  BetValueModel? _betValueModel;
  bool           _betLoading = false;

  // ═════════════════════════════════════════
  //  GETTERS — Profile
  // ═════════════════════════════════════════
  ProfileModel? get profile        => _profile;
  bool          get profileLoading => _profileLoading;
  Data?         get profileData    => _profile?.data;

  // Common shortcuts
  String get userName     => _profile?.data?.username ?? 'Ludo King';
  String get userMobile   => _profile?.data?.mobile   ?? '';
  String get userPhone    => userMobile.isNotEmpty ? '+91 $userMobile' : '';
  int    get coins        => _profile?.data?.coins    ?? 0;
  double get walletAmount => double.tryParse(_profile?.data?.wallet ?? '0') ?? 0.0;

  // Stats shortcuts
  int    get gamesPlayed => _profile?.data?.stats?.totalPlayed ?? 0;
  int    get gamesWon    => _profile?.data?.stats?.totalWon    ?? 0;
  int    get gamesLost   => _profile?.data?.stats?.totalLost   ?? 0;
  String get winRate     => _profile?.data?.stats?.winRate     ?? '0%';

  // Avatars
  List<Avatar> get apiAvatars     => _profile?.data?.avatars ?? [];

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
    return '${ApiUrls.baseUrl}$path';
  }


  String get currentAvatarUrl => avatarUrl(selectedAvatar?.avatar);

  void selectAvatarLocally(Avatar avatar) {
    _selectedAvatar = avatar;
    notifyListeners();
  }







  // ── Edit profile getters ──────────────────
  bool    get editLoading => _editLoading;
  bool    get editSuccess => _editSuccess;

  // ── Avatar getters ────────────────────────
  bool    get avatarLoading => _avatarLoading;

  // ── Coin pack getters ─────────────────────
  BetValueModel? get betValueModel => _betValueModel;
  bool           get betLoading    => _betLoading;

  // ═════════════════════════════════════════
  //  FETCH PROFILE
  // ═════════════════════════════════════════
  Future<void> fetchProfile() async {
    _profileLoading = true;
    notifyListeners();
    try {
      _profile = await _repo.profileApi();
    } catch (e) {
      if (kDebugMode) print('fetchProfile error: $e');
    }
    _profileLoading = false;
    notifyListeners();
  }



  // ── Refresh (pull-to-refresh etc) ─────────
  Future<void> refreshProfile() => fetchProfile();


  Future<bool> updateProfile({
    String? username,
  }) async
  {
    if (selectedAvatar == null) return false;

    _editLoading = true;
    _editSuccess = false;
    notifyListeners();
    try {
      final body = <String, dynamic>{
        'avatar_id': selectedAvatar!.id,
      };
      if (username != null && username.trim().isNotEmpty) {
        body['username'] = username.trim();
      }
      await _repo.updateProfileAPi(body);
      await fetchProfile();
      _editSuccess = true;
      _editLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _editLoading = false;
      notifyListeners();
      return false;
    }
  }

  void resetEditState() {
    _editSuccess = false;
    notifyListeners();
  }





  // ═════════════════════════════════════════
  //  COIN PACKS
  // ═════════════════════════════════════════
  Future<void> fetchCoinPacks() async {
    _betLoading = true;
    notifyListeners();
    try {
      _betValueModel = await _repo.buyCoinsListApi();
    } catch (e) {
      if (kDebugMode) print('fetchCoinPacks error: $e');
    }
    _betLoading = false;
    notifyListeners();
  }

  // ═════════════════════════════════════════
  //  LOCAL COIN UPDATE

  // ═════════════════════════════════════════
  void updateCoinsLocally(int newCoins) {
    if (_profile?.data == null) return;
    // _profile!.data!.coins = newCoins;
    notifyListeners();
  }

  // ═════════════════════════════════════════
  //  CLEAR — Logout pe call karo
  // ═════════════════════════════════════════
  void clear() {
    _profile       = null;
    _editSuccess   = false;
    _betValueModel = null;
    notifyListeners();
  }
}