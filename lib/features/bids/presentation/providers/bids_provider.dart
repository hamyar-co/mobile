import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/bids_repository.dart';
import '../../domain/bid_model.dart';

final bidsForRequestProvider = AsyncNotifierProvider.family<
    BidsForRequestNotifier,
    List<BidModel>,
    String>(
  BidsForRequestNotifier.new,
);

class BidsForRequestNotifier extends FamilyAsyncNotifier<List<BidModel>, String> {
  @override
  Future<List<BidModel>> build(String requestId) async {
    final repository = ref.read(bidsRepositoryProvider);
    return repository.getBidsForRequest(requestId);
  }

  Future<void> refresh() async {
    final requestId = arg;
    state = const AsyncValue.loading();
    final repository = ref.read(bidsRepositoryProvider);
    state = AsyncValue.data(await repository.getBidsForRequest(requestId));
  }

  void addBid(BidModel bid) {
    final currentBids = state.valueOrNull ?? [];
    state = AsyncValue.data([bid, ...currentBids]);
  }

  Future<void> createBid(Map<String, dynamic> data) async {
    final repository = ref.read(bidsRepositoryProvider);
    final bid = await repository.createBid(data);
    addBid(bid);
  }
}

final bidDetailProvider =
    AsyncNotifierProvider.family<BidDetailNotifier, BidModel?, String>(
  BidDetailNotifier.new,
);

class BidDetailNotifier extends FamilyAsyncNotifier<BidModel?, String> {
  @override
  Future<BidModel?> build(String id) async {
    final repository = ref.read(bidsRepositoryProvider);
    return repository.getBid(id);
  }

  Future<void> refresh() async {
    final id = arg;
    state = const AsyncValue.loading();
    final repository = ref.read(bidsRepositoryProvider);
    state = AsyncValue.data(await repository.getBid(id));
  }
}
