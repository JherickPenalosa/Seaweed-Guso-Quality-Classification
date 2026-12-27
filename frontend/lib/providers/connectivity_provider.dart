import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/connectivity_service.dart';

class ConnectivityProvider extends ChangeNotifier {
  ConnectivityProvider({ConnectivityService? connectivityService})
    : _connectivityService = connectivityService ?? ConnectivityService() {
    _initialize();
  }

  final ConnectivityService _connectivityService;

  StreamSubscription<bool>? _connectionSubscription;

  bool _isOnline = true;
  bool _isInitialized = false;

  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;
  bool get isInitialized => _isInitialized;

  bool _disposed = false;
  int _revision = 0;

  void _update(bool online) {
    if (_disposed) return;
    _revision++;
    if (_isInitialized && _isOnline == online) return;
    _isInitialized = true;
    _isOnline = online;
    notifyListeners();
  }

  void _initialize() {
    try {
      _connectionSubscription = _connectivityService.connectionStream.listen(
        _update,
        onError: (Object error) => debugPrint('Connection monitor: $error'),
      );
    } catch (error) {
      debugPrint('Connection monitor: $error');
    }
    unawaited(refreshConnection());
  }

  Future<void> refreshConnection() async {
    final revision = ++_revision;
    try {
      final online = await _connectivityService.hasConnection();
      // A newer browser event takes precedence over a pending check.
      if (revision == _revision) _update(online);
    } catch (_) {
      if (revision == _revision && !_isInitialized) _update(_isOnline);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _connectionSubscription?.cancel();
    super.dispose();
  }
}
