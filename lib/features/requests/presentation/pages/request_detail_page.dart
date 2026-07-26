import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/hamyar_map_tile_layer.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/request_model.dart';
import '../providers/requests_provider.dart';
import '../widgets/cancel_request_sheet.dart';

class RequestDetailPage extends ConsumerWidget {
  final String requestId;

  const RequestDetailPage({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final requestAsync = ref.watch(requestDetailProvider(requestId));
    final isSafir = auth.valueOrNull is AuthStateAuthenticated &&
        (auth.valueOrNull as AuthStateAuthenticated).activeRole ==
            UserRole.ambassador;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: HamyarAppBar(
          title: isSafir
              ? AppStrings.orderDetailTitle
              : AppStrings.requestDetailTitle,
        ),
        body: requestAsync.when(
          loading: () => const ShimmerLoading(),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColors.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'خطا در بارگذاری درخواست',
                  style: AppTypography.body,
                ),
                TextButton(
                  onPressed: () => ref
                      .read(requestDetailProvider(requestId).notifier)
                      .refresh(requestId),
                  child: Text(
                    AppStrings.retry,
                    style: AppTypography.link,
                  ),
                ),
              ],
            ),
          ),
          data: (request) {
            if (request == null) {
              return const EmptyState(
                icon: Icons.error_outline,
                title: 'درخواست یافت نشد',
              );
            }
            return isSafir
                ? _SafirView(
                    context: context,
                    ref: ref,
                    request: request,
                  )
                : _CustomerView(
                    context: context,
                    ref: ref,
                    request: request,
                  );
          },
        ),
      ),
    );
  }
}

// ─── Customer view ──────────────────────────────────────────────────────

class _CustomerView extends ConsumerWidget {
  final BuildContext context;
  final WidgetRef ref;
  final RequestModel request;

  const _CustomerView({
    required this.context,
    required this.ref,
    required this.request,
  });

  bool get _isReadOnly =>
      request.status == RequestStatus.cancelled ||
      request.status == RequestStatus.expired ||
      request.status == RequestStatus.disputed ||
      request.status == RequestStatus.completed ||
      request.status == RequestStatus.pendingCancellation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatusBanner(status: request.status),
                const SizedBox(height: 12),
                _RequestRoadmap(status: request.status),
                const SizedBox(height: 12),
                _TitleCard(
                  title: request.title,
                  description: request.description,
                ),
                const SizedBox(height: 12),
                if (request.ambassadorId != null)
                  _AmbassadorSummary(
                    request: request,
                    onViewProfile: () => _openAmbassadorProfile(context),
                  ),
                if (request.ambassadorId != null) const SizedBox(height: 12),
                _InfoSection(request: request),
                const SizedBox(height: 12),
                _RouteMapSection(request: request),
                const SizedBox(height: 12),
                _PriceCard(
                  budgetMin: request.budgetMin,
                  finalPrice: request.finalPrice,
                ),
              ],
            ),
          ),
        ),
        if (!_isReadOnly)
          _CustomerActionBar(
            request: request,
            onCancel: () => _showCancelSheet(context, ref),
            onShare: () => _shareRequest(context),
          )
        else
          _TerminalActionBar(
            onShare: () => _shareRequest(context),
            onSupport: () => context.push('/support/new'),
            showRate: request.status == RequestStatus.completed &&
                request.hasRated != true &&
                request.ambassadorId != null,
            onRate: () => context.push('/rating/${request.id}'),
          ),
      ],
    );
  }

  void _openAmbassadorProfile(BuildContext context) {
    final auth = ref.read(authNotifierProvider).valueOrNull;
    final viewerRole = auth is AuthStateAuthenticated
        ? auth.activeRole
        : UserRole.customer;
    context.push(
      '/profile/user',
      extra: {
        'userId': request.ambassadorId!,
        'displayName': request.ambassadorName ?? 'سفیر همیار',
        'avatarUrl': request.ambassadorAvatar,
        'phone': request.ambassadorPhone,
        'viewerRole': viewerRole,
        'requestStatus': request.status.value,
        'rating': request.ambassadorRating,
      },
    );
  }

  void _showCancelSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CancelRequestSheet(
        onSubmit: (reason) async {
          Navigator.of(ctx).pop();
          try {
            final updated = await ref
                .read(requestDetailProvider(request.id).notifier)
                .cancelRequest(request.id, reason: reason);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(AppStrings.requestCancelledPending),
                backgroundColor: AppColors.warning,
                duration: const Duration(seconds: 4),
              ),
            );
            ref.invalidate(requestsListProvider);
            if (updated.status == RequestStatus.pendingCancellation) {
              // intentionally empty
            }
          } catch (e) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('خطا در ثبت لغو: $e')),
            );
          }
        },
      ),
    );
  }

  Future<void> _shareRequest(BuildContext context) async {
    final uri = Uri(
      scheme: 'https',
      host: 'hamyar.ir',
      path: '/r/${request.id}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اشتراک‌گذاری انجام نشد')),
      );
    }
  }
}

// ─── Ambassador view ───────────────────────────────────────────────────

class _SafirView extends ConsumerWidget {
  final BuildContext context;
  final WidgetRef ref;
  final RequestModel request;

  const _SafirView({
    required this.context,
    required this.ref,
    required this.request,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatusBanner(status: request.status),
                const SizedBox(height: 12),
                _RequestRoadmap(status: request.status),
                const SizedBox(height: 12),
                _TitleCard(
                  title: request.title,
                  description: request.description,
                ),
                const SizedBox(height: 12),
                _CustomerSummary(
                  request: request,
                  onViewProfile: () => _openCustomerProfile(context),
                  onCall: () => _callCustomer(context),
                ),
                const SizedBox(height: 12),
                _InfoSection(request: request),
                const SizedBox(height: 12),
                _RouteMapSection(request: request),
              ],
            ),
          ),
        ),
        if (request.status == RequestStatus.accepted ||
            request.status == RequestStatus.inProgress ||
            request.status == RequestStatus.pendingConfirmation)
          _SafirActionBar(
            request: request,
            onStart: () => _onStart(context),
            onComplete: () => _onComplete(context),
            onProblem: () => _onProblem(context),
          )
        else
          _TerminalActionBar(
            onShare: null,
            onSupport: () => _onProblem(context),
            showRate: request.status == RequestStatus.completed &&
                request.hasRated != true,
            onRate: () => context.push('/rating/${request.id}'),
          ),
      ],
    );
  }

  void _openCustomerProfile(BuildContext context) {
    final auth = ref.read(authNotifierProvider).valueOrNull;
    final viewerRole = auth is AuthStateAuthenticated
        ? auth.activeRole
        : UserRole.ambassador;
    context.push(
      '/profile/user',
      extra: {
        'userId': request.customerId,
        'displayName': request.customerName ?? 'مشتری',
        'avatarUrl': request.customerAvatar,
        'phone': request.customerPhone,
        'viewerRole': viewerRole,
        'requestStatus': request.status.value,
      },
    );
  }

  Future<void> _callCustomer(BuildContext context) async {
    final phone = request.customerPhone;
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره تماس در دسترس نیست')),
      );
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('امکان برقراری تماس وجود ندارد')),
      );
    }
  }

  void _onStart(BuildContext context) {
    if (!request.status.canStartWork) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('شروع کار ثبت شد')),
    );
  }

  void _onComplete(BuildContext context) {
    if (!request.status.canCompleteWork) return;
    if (request.hasRated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('کار تکمیل شد')),
      );
      return;
    }
    context.push('/rating/${request.id}');
  }

  void _onProblem(BuildContext context) {
    context.push('/support/new');
  }
}

// ─── Status banner ────────────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  final RequestStatus status;
  const _StatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _statusConfig(status);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: config.fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              config.label,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: config.fg,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: config.fg.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(config.icon, color: config.fg, size: 18),
          ),
        ],
      ),
    );
  }
}

class _StatusConfig {
  final Color bg;
  final Color fg;
  final String label;
  final IconData icon;
  const _StatusConfig(
    this.bg,
    this.fg,
    this.label,
    this.icon,
  );
}

_StatusConfig _statusConfig(RequestStatus s) {
  switch (s) {
    case RequestStatus.open:
      return _StatusConfig(
        AppColors.primaryLight,
        AppColors.primary,
        'منتظر سفیر',
        Icons.hourglass_top_rounded,
      );
    case RequestStatus.bidding:
      return _StatusConfig(
        AppColors.primaryLight,
        AppColors.primary,
        'دریافت پیشنهاد',
        Icons.local_offer_rounded,
      );
    case RequestStatus.accepted:
      return _StatusConfig(
        const Color(0xFFE0F2FE),
        const Color(0xFF0369A1),
        'تأیید شد',
        Icons.check_circle_rounded,
      );
    case RequestStatus.inProgress:
      return _StatusConfig(
        const Color(0xFFE0F2FE),
        const Color(0xFF0369A1),
        'در حال انجام',
        Icons.delivery_dining_rounded,
      );
    case RequestStatus.pendingConfirmation:
      return _StatusConfig(
        const Color(0xFFFFF7E6),
        const Color(0xFFB45309),
        'در انتظار تأیید نهایی',
        Icons.verified_outlined,
      );
    case RequestStatus.completed:
      return _StatusConfig(
        const Color(0xFFECFDF5),
        const Color(0xFF047857),
        'تکمیل شد',
        Icons.task_alt_rounded,
      );
    case RequestStatus.cancelled:
      return _StatusConfig(
        const Color(0xFFFEE2E2),
        AppColors.error,
        'لغو شد',
        Icons.cancel_rounded,
      );
    case RequestStatus.pendingCancellation:
      return _StatusConfig(
        const Color(0xFFFFF7E6),
        const Color(0xFFB45309),
        'در انتظار تأیید لغو',
        Icons.hourglass_bottom_rounded,
      );
    case RequestStatus.expired:
      return _StatusConfig(
        const Color(0xFFFEE2E2),
        AppColors.error,
        'منقضی شد',
        Icons.timer_off_rounded,
      );
    case RequestStatus.disputed:
      return _StatusConfig(
        const Color(0xFFFEE2E2),
        AppColors.error,
        'اختلاف',
        Icons.gavel_rounded,
      );
  }
}

// ─── Title + description card ──────────────────────────────────────────

class _TitleCard extends StatelessWidget {
  final String title;
  final String description;
  const _TitleCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: TextAlign.start,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.right,
              style: AppTypography.body.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.7,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Ambassador / customer summary ────────────────────────────────────

class _AmbassadorSummary extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onViewProfile;
  const _AmbassadorSummary({
    required this.request,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    final name = request.ambassadorName ?? 'سفیر همیار';
    final rating = request.ambassadorRating;
    return _ParticipantCard(
      title: AppStrings.yourSafir,
      subtitle: rating != null
          ? '$name  ·  ${rating.toStringAsFixed(1)}⭐'
          : name,
      icon: Icons.delivery_dining_rounded,
      avatarUrl: request.ambassadorAvatar,
      onViewProfile: onViewProfile,
    );
  }
}

class _CustomerSummary extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onViewProfile;
  final VoidCallback onCall;
  const _CustomerSummary({
    required this.request,
    required this.onViewProfile,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return _ParticipantCard(
      title: AppStrings.requestCustomer,
      subtitle: request.customerName ?? 'مشتری',
      icon: Icons.person_outline_rounded,
      avatarUrl: request.customerAvatar,
      onViewProfile: onViewProfile,
      onCall: onCall,
    );
  }
}

// ─── Status roadmap (ثبت → پیشنهاد → پذیرفته → انجام → تکمیل/لغو) ─────

class _RequestRoadmap extends StatelessWidget {
  final RequestStatus status;
  const _RequestRoadmap({required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps(status);
    final current = steps.indexWhere((s) => s.status == StepStatus.active);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: StepProgress(
        steps: steps,
        currentStep: current < 0 ? 0 : current,
      ),
    );
  }

  List<StepItem> _buildSteps(RequestStatus s) {
    final cancelled = s == RequestStatus.cancelled ||
        s == RequestStatus.pendingCancellation ||
        s == RequestStatus.expired ||
        s == RequestStatus.disputed;

    int activeIndex;
    if (s == RequestStatus.open) {
      activeIndex = 0;
    } else if (s == RequestStatus.bidding) {
      activeIndex = 1;
    } else if (s == RequestStatus.accepted) {
      activeIndex = 2;
    } else if (s == RequestStatus.inProgress ||
        s == RequestStatus.pendingConfirmation) {
      activeIndex = 3;
    } else if (s == RequestStatus.completed || cancelled) {
      activeIndex = 4;
    } else {
      activeIndex = 0;
    }

    final labels = [
      'ثبت',
      'پیشنهاد',
      'پذیرفته',
      'در حال انجام',
      cancelled ? 'لغو' : 'تکمیل',
    ];

    return List.generate(labels.length, (i) {
      final StepStatus st;
      if (cancelled && i == 4) {
        st = StepStatus.active;
      } else if (i < activeIndex) {
        st = StepStatus.completed;
      } else if (i == activeIndex) {
        st = s == RequestStatus.completed
            ? StepStatus.completed
            : StepStatus.active;
      } else {
        st = StepStatus.pending;
      }
      return StepItem(label: labels[i], timestamp: '', status: st);
    });
  }
}

class _TerminalActionBar extends StatelessWidget {
  final VoidCallback? onShare;
  final VoidCallback? onSupport;
  final bool showRate;
  final VoidCallback? onRate;

  const _TerminalActionBar({
    this.onShare,
    this.onSupport,
    this.showRate = false,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (onShare != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text(
                    'اشتراک',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            if (onShare != null && onSupport != null) const SizedBox(width: 8),
            if (onSupport != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onSupport,
                  icon: const Icon(Icons.support_agent_rounded, size: 18),
                  label: const Text(
                    'پشتیبانی',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.info,
                    side: const BorderSide(color: AppColors.info),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            if (showRate && onRate != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onRate,
                  icon: const Icon(Icons.star_rounded, size: 18),
                  label: const Text(
                    'امتیازدهی',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? avatarUrl;
  final VoidCallback onViewProfile;
  final VoidCallback? onCall;

  const _ParticipantCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onViewProfile,
    this.avatarUrl,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final initial = subtitle.isNotEmpty ? subtitle.substring(0, 1) : '؟';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(
                size: 52,
                imageUrl: avatarUrl,
                fallbackInitials: initial,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (onCall != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCall,
                    icon: const Icon(
                      Icons.phone_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      AppStrings.call,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onViewProfile,
                  icon: const Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                  ),
                  label: const Text(
                    AppStrings.viewProfile,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Info section ─────────────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final RequestModel request;
  const _InfoSection({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.requestInfo,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.location_on_rounded,
            label: AppStrings.requestLocationLabel,
            value: request.originAddress,
            iconColor: AppColors.primary,
          ),
          const SizedBox(height: 8),
          if (request.description.isNotEmpty)
            _InfoRow(
              icon: Icons.description_outlined,
              label: AppStrings.requestDescriptionLabel,
              value: request.description,
              iconColor: AppColors.info,
            ),
          if (request.description.isNotEmpty) const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            label: AppStrings.requestBudgetLabel,
            value:
                '${_formatNumber(request.budgetMin.round())} ${AppStrings.toman}',
            iconColor: AppColors.warning,
            ltr: true,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: AppStrings.requestCreatedAtLabel,
            value: DateFormat('yyyy/MM/dd - HH:mm')
                .format(request.createdAt.toLocal()),
            iconColor: AppColors.textSecondary,
            ltr: true,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.timer_outlined,
            label: AppStrings.requestExpiresAtLabel,
            value: DateFormat('yyyy/MM/dd - HH:mm')
                .format(request.expiresAt.toLocal()),
            iconColor: AppColors.error,
            ltr: true,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.location_city_rounded,
            label: AppStrings.requestCity,
            value: request.city,
            iconColor: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final bool ltr;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.ltr = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueText = ltr
        ? Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 13,
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          );
    return Row(
      children: [
        Expanded(child: valueText),
        const SizedBox(width: 8),
        Text(
          '$label:',
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            color: AppColors.textHint,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
      ],
    );
  }
}

String _formatNumber(int n) =>
    NumberFormat('#,###').format(n);

// ─── Route map (OpenStreetMap with attribution + User-Agent) ────────────

class _RouteMapSection extends StatefulWidget {
  final RequestModel request;
  const _RouteMapSection({required this.request});

  @override
  State<_RouteMapSection> createState() => _RouteMapSectionState();
}

class _RouteMapSectionState extends State<_RouteMapSection> {
  final _mapController = MapController();
  bool _showFullRoute = false;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final origin = LatLng(request.originLat, request.originLng);
    final destination = (request.destLat != null && request.destLng != null)
        ? LatLng(request.destLat!, request.destLng!)
        : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                if (destination != null)
                  IconButton(
                    icon: const Icon(Icons.alt_route_rounded, size: 20),
                    color: AppColors.primary,
                    tooltip: 'مشاهده مسیر کامل',
                    onPressed: () {
                      setState(() => _showFullRoute = !_showFullRoute);
                      if (_showFullRoute) {
                        final bounds = LatLngBounds.fromPoints([origin, destination]);
                        _mapController.fitCamera(
                          CameraFit.bounds(
                            bounds: bounds,
                            padding: const EdgeInsets.all(40),
                          ),
                        );
                      } else {
                        _mapController.move(origin, 14);
                      }
                    },
                  ),
                const Spacer(),
                const Text(
                  AppStrings.mapRoute,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadiusDirectional.vertical(
              bottom: Radius.circular(16),
            ),
            child: SizedBox(
              height: 220,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: origin,
                      initialZoom: 14,
                      minZoom: 10,
                      maxZoom: 18,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      const HamyarMapTileLayer(),
                      if (_showFullRoute && destination != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: [origin, destination],
                              color: AppColors.primary,
                              strokeWidth: 4,
                              borderColor: Colors.white,
                              borderStrokeWidth: 2,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: origin,
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.location_on,
                              color: AppColors.primary,
                              size: 36,
                            ),
                          ),
                          if (destination != null)
                            Marker(
                              point: destination,
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.flag_rounded,
                                color: AppColors.success,
                                size: 32,
                              ),
                            ),
                        ],
                      ),
                      const HamyarMapAttribution(),
                    ],
                  ),
                  if (destination != null)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '(${request.originLat.toStringAsFixed(4)}, ${request.originLng.toStringAsFixed(4)})',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Price card ───────────────────────────────────────────────────────

class _PriceCard extends StatelessWidget {
  final double budgetMin;
  final double? finalPrice;
  const _PriceCard({required this.budgetMin, required this.finalPrice});

  @override
  Widget build(BuildContext context) {
    final amount = (finalPrice ?? budgetMin).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payments_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مبلغ نهایی',
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatNumber(amount)} ${AppStrings.toman}',
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Customer action bar ──────────────────────────────────────────────

class _CustomerActionBar extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onCancel;
  final VoidCallback onShare;
  const _CustomerActionBar({
    required this.request,
    required this.onCancel,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_rounded, size: 18),
                label: const Text(
                  AppStrings.share,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: request.status.canCancel ? onCancel : null,
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text(
                  AppStrings.cancelRequest,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Ambassador action bar ────────────────────────────────────────────

class _SafirActionBar extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onStart;
  final VoidCallback onComplete;
  final VoidCallback onProblem;

  const _SafirActionBar({
    required this.request,
    required this.onStart,
    required this.onComplete,
    required this.onProblem,
  });

  @override
  Widget build(BuildContext context) {
    final canStart = request.status.canStartWork;
    final canComplete = request.status.canCompleteWork;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onProblem,
                icon: const Icon(
                  Icons.report_problem_outlined,
                  size: 18,
                ),
                label: const Text(
                  AppStrings.requestReportProblem,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error, width: 1.2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (canComplete)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onComplete,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text(
                    AppStrings.requestCompleteWork,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              )
            else if (canStart)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text(
                    AppStrings.requestStartWork,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
