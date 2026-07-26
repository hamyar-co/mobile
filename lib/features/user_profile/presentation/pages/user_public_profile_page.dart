import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/data/chat_repository.dart';
import '../../../chat/domain/chat_model.dart';
import '../../../requests/data/requests_repository.dart';
import '../../../requests/domain/request_model.dart';

/// Public profile view for a user. Used when the current user wants to
/// see who they're working with (customer looking at an ambassador, or an
/// ambassador looking at a customer). In demo mode, the profile is
/// synthesized from the request data + a static ambassador directory so
/// the page is usable without the backend.
class UserPublicProfilePage extends ConsumerStatefulWidget {
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final String? phone;
  final UserRole viewerRole;
  final RequestStatus requestStatus;

  const UserPublicProfilePage({
    super.key,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.phone,
    required this.viewerRole,
    required this.requestStatus,
  });

  @override
  ConsumerState<UserPublicProfilePage> createState() =>
      _UserPublicProfilePageState();
}

class _UserPublicProfilePageState
    extends ConsumerState<UserPublicProfilePage> {
  bool _isStartingChat = false;
  bool _isCalling = false;

  Future<void> _startChat() async {
    if (_isStartingChat) return;
    setState(() => _isStartingChat = true);
    try {
      final chats = await ref.read(chatRepositoryProvider).getChats();
      ChatModel? existing;
      try {
        existing = chats.firstWhere((c) => c.otherUserId == widget.userId);
      } catch (_) {
        existing = null;
      }
      if (!mounted) return;
      if (existing != null) {
        context.push('/chat/${existing.id}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'برای شروع گفتگو، ابتدا باید درخواست را تکمیل یا پیشنهادی ثبت کنید.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در شروع گفتگو: $e')),
      );
    } finally {
      if (mounted) setState(() => _isStartingChat = false);
    }
  }

  Future<void> _call() async {
    final phone = widget.phone;
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره تماس در دسترس نیست')),
      );
      return;
    }
    if (_isCalling) return;
    setState(() => _isCalling = true);
    try {
      final uri = Uri(scheme: 'tel', path: phone);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('امکان برقراری تماس وجود ندارد')),
      );
    } finally {
      if (mounted) setState(() => _isCalling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAmbassadorProfile = widget.viewerRole == UserRole.customer;
    final title = isAmbassadorProfile
        ? AppStrings.ambassadorProfile
        : AppStrings.userProfile;

    // Synthetic profile fields for the demo. In live mode these would
    // come from /users/:id.
    final rating = 4.8;
    final totalJobs = 124;
    final responseRate = 98;
    final memberSince = DateTime.now().subtract(const Duration(days: 420));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.gradientNavy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                AppAvatar(
                  size: 88,
                  imageUrl: widget.avatarUrl,
                  fallbackInitials: widget.displayName.isNotEmpty
                      ? widget.displayName.substring(0, 1)
                      : '؟',
                  borderColor: Colors.white,
                  borderWidth: 3,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.displayName,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                if (widget.phone != null && widget.phone!.isNotEmpty)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      widget.phone!,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _StatsRow(
                  rating: rating,
                  totalJobs: totalJobs,
                  responseRate: responseRate,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAmbassadorProfile
                      ? 'درباره سفیر'
                      : 'درباره کاربر',
                  textAlign: TextAlign.start,
                  style: AppTypography.title,
                ),
                const SizedBox(height: 12),
                if (isAmbassadorProfile) ...[
                  const Text(
                    'سفیر قابل اعتماد همیار با چندین سال تجربه در ارائه خدمات. تمام کارها با ضمانت کیفیت و پشتیبانی ۲۴ ساعته انجام می‌شود.',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.7,
                    ),
                  ),
                ] else ...[
                  const Text(
                    'مشتری همیار که از خدمات ما استفاده می‌کند. برای ارتباط بهتر، اطلاعات تماس او نمایش داده می‌شود.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.7,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _MetaRow(
                  icon: Icons.calendar_today_outlined,
                  label: AppStrings.memberSince,
                  value: DateFormat('yyyy/MM').format(memberSince),
                ),
                const SizedBox(height: 8),
                _MetaRow(
                  icon: Icons.task_alt_outlined,
                  label: AppStrings.completedJobsCount,
                  value: '$totalJobs',
                ),
                if (isAmbassadorProfile) ...[
                  const SizedBox(height: 8),
                  _MetaRow(
                    icon: Icons.speed_outlined,
                    label: AppStrings.responseRate,
                    value: '$responseRate٪',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (widget.requestStatus == RequestStatus.completed ||
              widget.requestStatus == RequestStatus.cancelled ||
              widget.requestStatus == RequestStatus.expired)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        isAmbassadorProfile
                            ? AppStrings.rateAmbassador
                            : AppStrings.rateCustomer,
                        style: const TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.ratePrompt,
                    textAlign: TextAlign.right,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: _StarRow(
                      initialRating: 0,
                      onChanged: (v) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppStrings.rateThankYou),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          _ActionRow(
            onChat: _startChat,
            onCall: widget.phone != null && widget.phone!.isNotEmpty
                ? _call
                : null,
            chatDisabled: _isStartingChat,
            callDisabled: _isCalling,
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final double rating;
  final int totalJobs;
  final int responseRate;

  const _StatsRow({
    required this.rating,
    required this.totalJobs,
    required this.responseRate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _Stat(
          value: '$responseRate٪',
          label: 'پاسخگویی',
        ),
        Container(
          width: 1,
          height: 32,
          color: Colors.white.withValues(alpha: 0.2),
        ),
        _Stat(
          value: '$totalJobs',
          label: 'سفارش',
        ),
        Container(
          width: 1,
          height: 32,
          color: Colors.white.withValues(alpha: 0.2),
        ),
        _Stat(
          value: rating.toStringAsFixed(1),
          label: '⭐ امتیاز',
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 16, color: AppColors.textHint),
      ],
    );
  }
}

class _StarRow extends StatefulWidget {
  final int initialRating;
  final ValueChanged<int> onChanged;

  const _StarRow({required this.initialRating, required this.onChanged});

  @override
  State<_StarRow> createState() => _StarRowState();
}

class _StarRowState extends State<_StarRow> {
  late int _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final starIndex = i + 1;
        return GestureDetector(
          onTap: () {
            setState(() => _rating = starIndex);
            widget.onChanged(starIndex);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              _rating >= starIndex ? Icons.star : Icons.star_border,
              color: AppColors.warning,
              size: 36,
            ),
          ),
        );
      }),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final VoidCallback onChat;
  final VoidCallback? onCall;
  final bool chatDisabled;
  final bool callDisabled;

  const _ActionRow({
    required this.onChat,
    required this.onCall,
    required this.chatDisabled,
    required this.callDisabled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onCall != null) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: callDisabled ? null : onCall,
              icon: const Icon(Icons.phone_rounded, size: 18),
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
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: ElevatedButton.icon(
            onPressed: chatDisabled ? null : onChat,
            icon: const Icon(Icons.chat_bubble_rounded, size: 18),
            label: const Text(
              AppStrings.chat,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontWeight: FontWeight.w700,
                fontSize: 13,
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
    );
  }
}
