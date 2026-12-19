import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityService extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  List<ConnectivityResult> _results = [
    ConnectivityResult.none,
  ];

  bool get hasNetwork {
    return _results.any(
          (result) => result != ConnectivityResult.none,
    );
  }

  String get connectionType {
    if (!hasNetwork) return 'Offline';

    if (_results.contains(ConnectivityResult.wifi)) {
      return 'Wi-Fi';
    }

    if (_results.contains(ConnectivityResult.mobile)) {
      return 'Mobile Data';
    }

    if (_results.contains(ConnectivityResult.ethernet)) {
      return 'Ethernet';
    }

    return 'Connected';
  }

  Future<void> initialize() async {
    await checkConnection();

    _subscription = _connectivity.onConnectivityChanged.listen(
          (results) {
        _results = results;
        notifyListeners();
      },
    );
  }

  Future<void> checkConnection() async {
    _results = await _connectivity.checkConnectivity();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}