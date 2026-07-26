import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/demo_mode_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../requests/domain/request_model.dart';
import '../../../requests/presentation/providers/requests_provider.dart';
import '../../data/rating_repository.dart';

class RatingPage extends ConsumerStatefulWidget {
  final String orderId;

  const RatingPage({super.key, required this.orderId});

  @override
  ConsumerState<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends ConsumerState<RatingPage> {
  int _rating = 0;
  final _commentController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit(RequestModel? request) async {
    if (_rating < 1 || _submitting) return;
    setState(() => _submitting = true);
    try {
      final auth = ref.read(authNotifierProvider).valueOrNull;
      final me = auth is AuthStateAuthenticated ? auth.user : null;
      final isAmbassador = auth is AuthStateAuthenticated &&
          auth.activeRole == UserRole.ambassador;

      final toUserId = isAmbassador
          ? (request?.customerId ?? '')
          : (request?.ambassadorId ?? '');
      if (toUserId.isEmpty) {
        throw 'طرف مقابل مشخص نیست';
      }

      await ref.read(ratingRepositoryProvider).submitRating(
            requestId: widget.orderId,
            toUserId: toUserId,
            score: _rating,
            comment: _commentController.text.trim(),
            fromUserId: me?.id,
          );

      ref.invalidate(requestDetailProvider(widget.orderId));
      ref.invalidate(requestsListProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('امتیاز شما ثبت شد'),
          backgroundColor: AppColors.primary,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestAsync = ref.watch(requestDetailProvider(widget.orderId));
    final auth = ref.watch(authNotifierProvider).valueOrNull;
    final isAmbassador = auth is AuthStateAuthenticated &&
        auth.activeRole == UserRole.ambassador;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(title: AppStrings.ratingTitle),
        body: requestAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _buildBody(
            name: 'همیار',
            initials: 'ه',
            request: null,
          ),
          data: (request) {
            final name = isAmbassador
                ? (request?.customerName ?? 'مشتری')
                : (request?.ambassadorName ?? 'سفیر همیار');
            final avatar = isAmbassador
                ? request?.customerAvatar
                : request?.ambassadorAvatar;
            final initials =
                name.trim().isNotEmpty ? name.trim().substring(0, 1) : '؟';
            return _buildBody(
              name: name,
              initials: initials,
              avatarUrl: avatar,
              request: request,
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody({
    required String name,
    required String initials,
    String? avatarUrl,
    required RequestModel? request,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        children: [
          Text(
            AppStrings.ratingPrompt1,
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),
          Text(
            AppStrings.ratingPrompt2,
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppAvatar(
            size: 80,
            imageUrl: avatarUrl,
            fallbackInitials: initials,
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: AppTypography.heading.copyWith(color: AppColors.navy),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starIndex = index + 1;
              return GestureDetector(
                onTap: () => setState(() => _rating = starIndex),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    _rating >= starIndex ? Icons.star_rounded : Icons.star_border_rounded,
                    color: AppColors.warning,
                    size: 42,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          AppTextField(
            label: AppStrings.ratingComment,
            hint: AppStrings.ratingCommentHint,
            maxLines: 4,
            controller: _commentController,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: AppStrings.submitRating,
            isLoading: _submitting,
            onPressed: _rating > 0 ? () => _submit(request) : null,
          ),
          if (ref.watch(demoModeProvider)) ...[
            const SizedBox(height: 8),
            Text(
              'حالت دمو — امتیاز در حافظه ذخیره می‌شود',
              style: AppTypography.caption.copyWith(color: AppColors.textHint),
            ),
          ],
        ],
      ),
    );
  }
}
