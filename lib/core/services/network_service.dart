import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Network connectivity status
enum NetworkStatus {
  online,
  offline,
  unknown,
}

/// Network connectivity service provider
final networkServiceProvider = Provider<NetworkService>((ref) {
  return NetworkService();
});

/// Stream of network status changes
final networkStatusProvider = StreamProvider<NetworkStatus>((ref) {
  final service = ref.read(networkServiceProvider);
  return service.statusStream;
});

/// Check if device is currently connected
final isConnectedProvider = FutureProvider<bool>((ref) async {
  final service = ref.read(networkServiceProvider);
  return service.isConnected();
});

class NetworkService {
  final Connectivity _connectivity = Connectivity();

  Stream<NetworkStatus> get statusStream {
    return _connectivity.onConnectivityChanged.map((result) {
      return result == ConnectivityResult.none
          ? NetworkStatus.offline
          : NetworkStatus.online;
    });
  }

  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      print('[NetworkService] Error checking connectivity: $e');
      return true; // Assume online if check fails
    }
  }

  Future<NetworkStatus> getStatus() async {
    try {
      final isOnline = await isConnected();
      return isOnline ? NetworkStatus.online : NetworkStatus.offline;
    } catch (e) {
      print('[NetworkService] Error getting status: $e');
      return NetworkStatus.unknown;
    }
  }
}
