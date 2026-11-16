import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = true;
  bool get isOnline => _isOnline;

  Timer? _timer;

  ConnectivityProvider() {
    _startMonitoring();
  }

  void _startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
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
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
