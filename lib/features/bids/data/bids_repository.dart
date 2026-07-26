import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/demo_data.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import '../domain/bid_model.dart';
import 'bids_api.dart';

final bidsRepositoryProvider = Provider<BidsRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return BidsRepository(BidsApi(dio), ref);
});

class BidsRepository {
  final BidsApi _api;
  final Ref _ref;

  BidsRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<BidModel> createBid(Map<String, dynamic> data) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return BidModel.fromJson({
        'id': 'demo-bid-${DateTime.now().millisecondsSinceEpoch}',
        'requestId': data['requestId'],
        'ambassadorId': AppConfig.mockUserId,
        'ambassadorName': AppConfig.mockUserName,
        'price': data['price'],
        'message': data['message'],
        'etaMinutes': data['etaMinutes'],
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
    final response = await _api.createBid(data);
    final responseData = response['data'] as Map<String, dynamic>;
    return BidModel.fromJson(responseData);
  }

  Future<List<BidModel>> getBidsForRequest(String requestId) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return DemoData.bids(requestId).map(BidModel.fromJson).toList();
    }
    final response = await _api.getBidsForRequest(requestId);
    final data = response['data'] as List<dynamic>;
    return data
        .map((e) => BidModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BidModel> getBid(String id) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return BidModel.fromJson(DemoData.bid(id));
    }
    final response = await _api.getBid(id);
    final data = response['data'] as Map<String, dynamic>;
    return BidModel.fromJson(data);
  }

  Future<void> acceptBid(String id) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return;
    }
    await _api.acceptBid(id);
  }

  Future<void> rejectBid(String id) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return;
    }
    await _api.rejectBid(id);
  }
}
