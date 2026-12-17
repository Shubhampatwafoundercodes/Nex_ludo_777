import 'package:flutter/foundation.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/notification_model.dart';
import 'package:nex_ludo_777/ludo_game/repo/notification_repo.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repo = NotificationRepository();

  List<NotificationItemModel> _alerts = [];
  List<NotificationItemModel> _activity = [];
  int _unreadCount = 0;

  bool _isLoading = false;
  bool _isLoadingMoreAlerts = false;
  bool _isLoadingMoreActivity = false;

  bool _hasMoreAlerts = true;
  bool _hasMoreActivity = true;

  String? _errorMessage;

  static const int defaultLimit = 10;

  // ── Getters ──
  List<NotificationItemModel> get alerts => _alerts;
  List<NotificationItemModel> get activity => _activity;
  int get unreadCount => _unreadCount;

  bool get isLoading => _isLoading;
  bool get isLoadingMoreAlerts => _isLoadingMoreAlerts;
  bool get isLoadingMoreActivity => _isLoadingMoreActivity;

  bool get hasMoreAlerts => _hasMoreAlerts;
  bool get hasMoreActivity => _hasMoreActivity;

  String? get errorMessage => _errorMessage;

  /// Initial load or Pull-to-Refresh
  Future<void> fetchNotifications({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _repo.getNotifications(limit: defaultLimit, offset: 0);

      if (response.success && response.data != null) {
        final data = response.data!;
        _unreadCount = data.unreadCount;
        _alerts = List.from(data.alerts);
        _activity = List.from(data.activity);

        // Check hasMore flags from meta or fallback to list size check
        if (data.meta?.alertsMeta != null) {
          _hasMoreAlerts = data.meta!.alertsMeta!.hasMore;
        } else {
          _hasMoreAlerts = data.alerts.length >= defaultLimit;
        }

        if (data.meta?.activityMeta != null) {
          _hasMoreActivity = data.meta!.activityMeta!.hasMore;
        } else {
          _hasMoreActivity = data.activity.length >= defaultLimit;
        }

        _errorMessage = null;
      } else {
        _errorMessage = response.message;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in NotificationProvider.fetchNotifications: $e');
      }
      _errorMessage = 'Failed to load notifications';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Lazy loading (load next page) for ALERTS tab
  Future<void> fetchMoreAlerts() async {
    if (_isLoadingMoreAlerts || !_hasMoreAlerts || _isLoading) return;

    _isLoadingMoreAlerts = true;
    notifyListeners();

    try {
      final nextOffset = _alerts.length;
      final response = await _repo.getNotifications(
        limit: defaultLimit,
        offset: nextOffset,
      );

      if (response.success && response.data != null) {
        final data = response.data!;
        _unreadCount = data.unreadCount;

        if (data.alerts.isNotEmpty) {
          // Avoid duplicate items if pagination overlaps
          final existingIds = _alerts.map((e) => e.id).toSet();
          for (final item in data.alerts) {
            if (item.id == null || !existingIds.contains(item.id)) {
              _alerts.add(item);
            }
          }
        }

        if (data.meta?.alertsMeta != null) {
          _hasMoreAlerts = data.meta!.alertsMeta!.hasMore;
        } else {
          _hasMoreAlerts = data.alerts.length >= defaultLimit;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in NotificationProvider.fetchMoreAlerts: $e');
      }
    } finally {
      _isLoadingMoreAlerts = false;
      notifyListeners();
    }
  }

  /// Lazy loading (load next page) for ACTIVITY tab
  Future<void> fetchMoreActivity() async {
    if (_isLoadingMoreActivity || !_hasMoreActivity || _isLoading) return;

    _isLoadingMoreActivity = true;
    notifyListeners();

    try {
      final nextOffset = _activity.length;
      final response = await _repo.getNotifications(
        limit: defaultLimit,
        offset: nextOffset,
      );

      if (response.success && response.data != null) {
        final data = response.data!;
        _unreadCount = data.unreadCount;

        if (data.activity.isNotEmpty) {
          final existingIds = _activity.map((e) => e.id).toSet();
          for (final item in data.activity) {
            if (item.id == null || !existingIds.contains(item.id)) {
              _activity.add(item);
            }
          }
        }

        if (data.meta?.activityMeta != null) {
          _hasMoreActivity = data.meta!.activityMeta!.hasMore;
        } else {
          _hasMoreActivity = data.activity.length >= defaultLimit;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in NotificationProvider.fetchMoreActivity: $e');
      }
    } finally {
      _isLoadingMoreActivity = false;
      notifyListeners();
    }
  }

  /// Reset state
  void clear() {
    _alerts.clear();
    _activity.clear();
    _unreadCount = 0;
    _hasMoreAlerts = true;
    _hasMoreActivity = true;
    _isLoading = false;
    _isLoadingMoreAlerts = false;
    _isLoadingMoreActivity = false;
    _errorMessage = null;
    notifyListeners();
  }
}
