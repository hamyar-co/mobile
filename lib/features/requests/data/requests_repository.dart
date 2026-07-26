import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/demo_data.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import '../domain/request_model.dart';
import 'requests_api.dart';

final requestsRepositoryProvider = Provider<RequestsRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return RequestsRepository(RequestsApi(dio), ref);
});

class RequestsRepository {
  final RequestsApi _api;
  final Ref _ref;

  RequestsRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<RequestsListResult> getRequests({
    int page = 1,
    int limit = 20,
    String? status,
    String? category,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      var rows = DemoData.requests();
      if (status != null) {
        rows = rows.where((r) => r['status'] == status).toList();
      }
      if (category != null) {
        rows = rows.where((r) => r['category'] == category).toList();
      }
      return RequestsListResult(
        requests: rows.map(RequestModel.fromJson).toList(),
        total: rows.length,
        page: page,
      );
    }
    final response = await _api.getRequests(
      page: page,
      limit: limit,
      status: status,
      category: category,
    );
    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>?;
    return RequestsListResult(
      requests: data
          .map((e) => RequestModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta?['total'] as int? ?? data.length,
      page: int.tryParse(meta?['page']?.toString() ?? '') ?? page,
    );
  }

  Future<RequestModel> getRequest(String id) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return RequestModel.fromJson(DemoData.request(id));
    }
    final response = await _api.getRequest(id);
    final data = response['data'] as Map<String, dynamic>;
    return RequestModel.fromJson(data);
  }

  Future<RequestModel> createRequest(Map<String, dynamic> data) async {
    final response = await _api.createRequest(data);
    final responseData = response['data'] as Map<String, dynamic>;
    return RequestModel.fromJson(responseData);
  }

  Future<RequestModel> updateRequest(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.updateRequest(id, data);
    final responseData = response['data'] as Map<String, dynamic>;
    return RequestModel.fromJson(responseData);
  }

  Future<RequestModel> cancelRequest(String id, {String? reason}) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final current = await getRequest(id);
      return RequestModel(
        id: current.id,
        customerId: current.customerId,
        ambassadorId: current.ambassadorId,
        title: current.title,
        description: current.description,
        category: current.category,
        status: RequestStatus.pendingCancellation,
        budgetMin: current.budgetMin,
        finalPrice: current.finalPrice,
        originLat: current.originLat,
        originLng: current.originLng,
        originAddress: current.originAddress,
        destLat: current.destLat,
        destLng: current.destLng,
        city: current.city,
        expiresAt: current.expiresAt,
        createdAt: current.createdAt,
        updatedAt: DateTime.now(),
        customerName: current.customerName,
        customerAvatar: current.customerAvatar,
      );
    }
    final response = await _api.cancelRequest(id, reason: reason);
    final responseData = response['data'] as Map<String, dynamic>;
    return RequestModel.fromJson(responseData);
  }
}

class RequestsListResult {
  final List<RequestModel> requests;
  final int total;
  final int page;

  const RequestsListResult({
    required this.requests,
    required this.total,
    required this.page,
  });
}
