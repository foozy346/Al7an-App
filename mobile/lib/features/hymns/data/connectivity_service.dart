import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports whether the device currently has a network link.
///
/// Connectivity is only a hint: a link can exist while the server is
/// unreachable. The library treats it as one signal and still keeps cached
/// content available when the link drops.
abstract class ConnectivityService {
  Future<bool> isOnline();

  /// Emits whenever the online/offline state changes.
  Stream<bool> get onlineChanges;
}

class PlatformConnectivityService implements ConnectivityService {
  PlatformConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  Stream<bool>? _changes;

  @override
  Future<bool> isOnline() async {
    try {
      return _hasLink(await _connectivity.checkConnectivity());
    } catch (_) {
      // If the platform channel is unavailable, stay optimistic and let the
      // actual request decide whether the server is reachable.
      return true;
    }
  }

  @override
  Stream<bool> get onlineChanges {
    return _changes ??= _connectivity.onConnectivityChanged
        .map(_hasLink)
        .distinct()
        .handleError((Object _) {});
  }

  static bool _hasLink(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}

/// A service whose state is driven by the caller (used by previews/tests).
class StaticConnectivityService implements ConnectivityService {
  StaticConnectivityService({this.online = true});

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool online;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onlineChanges => _controller.stream;

  void setOnline(bool value) {
    if (online == value) {
      return;
    }
    online = value;
    _controller.add(value);
  }

  Future<void> dispose() => _controller.close();
}
