import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/requests_repository.dart';
import '../../domain/request_model.dart';

final requestsListProvider =
    AsyncNotifierProvider<RequestsListNotifier, RequestsListState>(
  RequestsListNotifier.new,
);

class RequestsListState {
  final List<RequestModel> requests;
  final bool isLoadingMore;
  final int currentPage;
  final int total;
  final String? statusFilter;
  final String? categoryFilter;

  const RequestsListState({
    this.requests = const [],
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.total = 0,
    this.statusFilter,
    this.categoryFilter,
  });

  RequestsListState copyWith({
    List<RequestModel>? requests,
    bool? isLoadingMore,
    int? currentPage,
    int? total,
    String? statusFilter,
    String? categoryFilter,
  }) {
    return RequestsListState(
      requests: requests ?? this.requests,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      total: total ?? this.total,
      statusFilter: statusFilter ?? this.statusFilter,
      categoryFilter: categoryFilter ?? this.categoryFilter,
    );
  }
}

class RequestsListNotifier extends AsyncNotifier<RequestsListState> {
  @override
  Future<RequestsListState> build() async {
    return _fetchRequests();
  }

  Future<RequestsListState> _fetchRequests({bool loadMore = false}) async {
    final repository = ref.read(requestsRepositoryProvider);
    final currentState = state.valueOrNull ?? const RequestsListState();

    final page = loadMore ? currentState.currentPage + 1 : 1;

    final result = await repository.getRequests(
      page: page,
      limit: 20,
      status: currentState.statusFilter,
      category: currentState.categoryFilter,
    );

    return RequestsListState(
      requests: loadMore
          ? [...currentState.requests, ...result.requests]
          : result.requests,
      currentPage: page,
      total: result.total,
      statusFilter: currentState.statusFilter,
      categoryFilter: currentState.categoryFilter,
    );
  }

  Future<void> loadMore() async {
    state = AsyncValue.data(
      (state.valueOrNull ?? const RequestsListState()).copyWith(
        isLoadingMore: true,
      ),
    );
    state = AsyncValue.data(await _fetchRequests(loadMore: true));
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetchRequests());
  }

  void setStatusFilter(String? status) {
    state = AsyncValue.data(
      (state.valueOrNull ?? const RequestsListState()).copyWith(
        statusFilter: status,
      ),
    );
    refresh();
  }

  void setCategoryFilter(String? category) {
    state = AsyncValue.data(
      (state.valueOrNull ?? const RequestsListState()).copyWith(
        categoryFilter: category,
      ),
    );
    refresh();
  }
}

final requestDetailProvider =
    AsyncNotifierProvider.family<RequestDetailNotifier, RequestModel?, String>(
  RequestDetailNotifier.new,
);

class RequestDetailNotifier extends FamilyAsyncNotifier<RequestModel?, String> {
  @override
  Future<RequestModel?> build(String id) async {
    final repository = ref.read(requestsRepositoryProvider);
    return repository.getRequest(id);
  }

  Future<void> refresh(String id) async {
    state = const AsyncValue.loading();
    final repository = ref.read(requestsRepositoryProvider);
    state = AsyncValue.data(await repository.getRequest(id));
  }

  Future<RequestModel> cancelRequest(String id, {String? reason}) async {
    final repository = ref.read(requestsRepositoryProvider);
    final updated = await repository.cancelRequest(id, reason: reason);
    state = AsyncValue.data(updated);
    return updated;
  }

  void updateFromSocket(RequestModel request) {
    state = AsyncValue.data(request);
  }
}
