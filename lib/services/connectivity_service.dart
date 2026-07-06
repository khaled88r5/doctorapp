import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Monitors network connectivity and exposes online/offline status.
///
/// Singleton service used app-wide to determine if the device can reach
/// the internet. Used by SyncService to trigger pending uploads.
class ConnectivityService with ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  ConnectivityService() {
    _init();
  }

  Future<void> _init() async {
    // Check initial state
    final results = await _connectivity.checkConnectivity();
    _isOnline = _isConnected(results);
    notifyListeners();

    // Listen for changes
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = _isConnected(results);

      if (wasOnline != _isOnline) {
        debugPrint('Connectivity changed: ${_isOnline ? "ONLINE" : "OFFLINE"}');
        notifyListeners();
      }
    });
  }

  /// Returns true if any connectivity result indicates an active connection.
  bool _isConnected(List<ConnectivityResult> results) {
    return results.any((result) =>
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet);
  }

  /// Stream that emits `true` when coming online and `false` when going offline.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(
      (results) => _isConnected(results),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
