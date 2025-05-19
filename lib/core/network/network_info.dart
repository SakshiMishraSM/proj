import 'package:connectivity_plus/connectivity_plus.dart';

// For checking internet connectivity
abstract class NetworkInfoI {
  Future<bool> isConnected();
  Stream<bool> get onConnectivityChanged;
}

class NetworkInfo implements NetworkInfoI {
  final Connectivity _connectivity;

  NetworkInfo(this._connectivity);

  /// Checks if there is an active internet connection
  /// Returns [true] if internet is connected
  /// else it will return [false]
  @override
  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();
    // Check if the list contains any valid connection type
    return results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.ethernet);
  }

  /// Stream that emits connectivity status changes
  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((results) {
      return results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.ethernet);
    });
  }
}