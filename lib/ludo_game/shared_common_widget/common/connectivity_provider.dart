import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = true;
  bool get isOnline => _isOnline;

  bool _isServerDown = false;
  bool get isServerDown => _isServerDown;

  Timer? _timer;

  ConnectivityProvider() {
    _startMonitoring();
  }

  void _startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      await checkConnection();
    });
  }

  Future<void> checkConnection() async {
    bool online = false;
    try {
      // Lookup reliable public DNS IP directly to avoid emulator DNS resolution issues
      final result = await InternetAddress.lookup('8.8.8.8');
      online = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      try {
        // Fallback to domain lookup
        final result = await InternetAddress.lookup('google.com');
        online = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      } on SocketException catch (_) {
        online = false;
      }
    }

    if (_isOnline != online) {
      _isOnline = online;
      // If we go offline, we don't necessarily want to say "Server Down" yet,
      // because the problem is local internet.
      if (!_isOnline) {
        _isServerDown = false;
      }
      notifyListeners();
    }
  }

  /// Called from API Services or Socket Service when 5xx errors or server disconnects occur
  void setServerDown(bool status) {
    if (_isServerDown != status) {
      _isServerDown = status;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

