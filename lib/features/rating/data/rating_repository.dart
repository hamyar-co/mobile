import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';

final ratingRepositoryProvider = Provider<RatingRepository>((ref) {
  return RatingRepository(ref.read(dioClientProvider), ref);
});

/// In-memory demo ratings keyed by requestId.
final Map<String, _DemoRating> _demoRatings = {};

class _DemoRating {
  final String requestId;
  final String fromUserId;
  final String toUserId;
  final int score;
  final String? comment;
  final DateTime createdAt;

  _DemoRating({
    required this.requestId,
    required this.fromUserId,
    required this.toUserId,
    required this.score,
    this.comment,
    required this.createdAt,
  });
}

class RatingRepository {
  final Dio _dio;
  final Ref _ref;

  RatingRepository(this._dio, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<void> submitRating({
    required String requestId,
    required String toUserId,
    required int score,
    String? comment,
    String? fromUserId,
  }) async {
    if (score < 1 || score > 5) {
      throw 'امتیاز باید بین ۱ تا ۵ باشد';
    }
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (_demoRatings.containsKey(requestId)) {
        throw 'برای این درخواست قبلاً امتیاز ثبت شده است';
      }
      _demoRatings[requestId] = _DemoRating(
        requestId: requestId,
        fromUserId: fromUserId ?? 'demo-user',
        toUserId: toUserId,
        score: score,
        comment: comment,
        createdAt: DateTime.now(),
      );
      return;
    }
    await _dio.post<Map<String, dynamic>>(
      '/ratings',
      data: {
        'requestId': requestId,
        'toUserId': toUserId,
        'score': score,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
      },
    );
  }

  Future<Map<String, dynamic>?> getPublicProfile(String userId) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final ratings =
          _demoRatings.values.where((r) => r.toUserId == userId).toList();
      final avg = ratings.isEmpty
          ? 4.8
          : ratings.map((r) => r.score).reduce((a, b) => a + b) /
              ratings.length;
      return {
        'id': userId,
        'name': userId.startsWith('demo-amb') ? 'سفیر همیار' : 'کاربر همیار',
        'rating': avg,
        'totalJobs': ratings.length + 10,
      };
    }
    final r = await _dio.get<Map<String, dynamic>>('/users/$userId/public');
    return r.data?['data'] as Map<String, dynamic>?;
  }

  bool hasRatedDemo(String requestId) => _demoRatings.containsKey(requestId);
}
