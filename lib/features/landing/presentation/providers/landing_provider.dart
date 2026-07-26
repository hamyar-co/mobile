import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/landing_repository.dart';

final landingProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.read(landingRepositoryProvider);
  return repository.getLanding();
});
