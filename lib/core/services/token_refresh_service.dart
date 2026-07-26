import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../config/app_config.dart';
import '../storage/app_storage.dart';
import '../storage/secure_storage.dart';

final tokenRefreshServiceProvider = Provider<TokenRefreshService>((ref) {
  final storage = ref.read(secureStorageProvider);
  return TokenRefreshService(storage);
});

class TokenRefreshService {
  final AppStorage _storage;
  Timer? _refreshTimer;

  static const _tokenRefreshInterval = Duration(hours: 24);

  TokenRefreshService(this._storage);

  /// Check if token is expired
  Future<bool> isTokenExpired() async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null || token.isEmpty) return true;

      // Demo tokens don't expire
      if (token.startsWith('demo_')) return false;

      // Check JWT expiry
      return JwtDecoder.isExpired(token);
    } catch (e) {
      print('[TokenRefreshService] Error checking token expiry: $e');
      return true;
    }
  }

  /// Get remaining time until token expires (in milliseconds)
  Future<Duration?> getTokenTimeRemaining() async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null || token.isEmpty) return null;

      // Demo tokens don't expire
      if (token.startsWith('demo_')) return const Duration(days: 30);

      // Get expiry from JWT
      final expiryDate = JwtDecoder.getExpirationDate(token);
      final now = DateTime.now();

      if (expiryDate.isBefore(now)) {
        return Duration.zero; // Already expired
      }

      return expiryDate.difference(now);
    } catch (e) {
      print('[TokenRefreshService] Error getting token time: $e');
      return null;
    }
  }

  /// Start periodic token refresh
  void startPeriodicRefresh(Future<void> Function() onRefresh) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_tokenRefreshInterval, (_) async {
      print('[TokenRefreshService] Periodic token refresh triggered');
      await onRefresh();
    });
  }

  /// Stop periodic token refresh
  void stopPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  /// Dispose resources
  void dispose() {
    stopPeriodicRefresh();
  }
}

