import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../payment/presentation/providers/payment_provider.dart';
import '../../presentation/providers/profile_provider.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/role_switcher.dart';
import '../widgets/wallet_section.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final profileAsync = ref.watch(profileProvider);

    final role = auth.valueOrNull is AuthStateAuthenticated
        ? (auth.valueOrNull as AuthStateAuthenticated).activeRole
        : UserRole.customer;

    final profile = profileAsync.valueOrNull;

    // Fall back to the locally-cached user (from the auth/JWT) when the
    // /auth/profile call fails — keeps the page usable offline / when the
    // backend is down instead of showing blank fields.
    final authState = auth.valueOrNull;
    final authUser = authState is AuthStateAuthenticated ? authState.user : null;
    final displayName = (profile?.name?.isNotEmpty == true
            ? profile!.name
            : null) ??
        (authUser?.name?.isNotEmpty == true ? authUser!.name : null) ??
        'کاربر همیار';
    final displayAvatar = profile?.avatarUrl ?? authUser?.avatarUrl;
    final displayPhone = profile?.phone ?? authUser?.phone ?? '';
    final displayRating = profile?.rating ?? authUser?.rating ?? 0;
    final displayTotalJobs = profile?.totalJobs ?? authUser?.totalJobs ?? 0;
    final displayTotalRequests = profile?.totalRequests ?? 0;
    final displayInitials = displayName.isNotEmpty ? displayName[0] : 'ک';

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(profileProvider.notifier).refresh();
          await ref.read(walletProvider.notifier).refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ─── Header gradient ──────────────────────────────────────
              Container(
                decoration: const BoxDecoration(gradient: AppColors.gradientNavy),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: Colors.white),
                                onPressed: () =>
                                    context.push('/profile/personal-info'),
                                tooltip: AppStrings.editProfile,
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.settings,
                                    color: Colors.white),
                                onPressed: () => context.push('/profile/settings'),
                                tooltip: AppStrings.settings,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Stack(
                          children: [
                            AppAvatar(
                              size: 80,
                              imageUrl: displayAvatar,
                              fallbackInitials: displayInitials,
                              borderColor: Colors.white,
                              borderWidth: 3,
                            ),
                            PositionedDirectional(
                              bottom: 0,
                              end: 0,
                              child: GestureDetector(
                                onTap: () =>
                                    context.push('/profile/personal-info'),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        profileAsync.when(
                          loading: () => const ShimmerLoading(
                            itemCount: 1,
                            itemHeight: 22,
                          ),
                          error: (_, __) => Text(
                            displayName,
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          data: (_) => Text(
                            displayName,
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            role == UserRole.ambassador
                                ? AppStrings.ambassadorUser
                                : AppStrings.regularUser,
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (displayPhone.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              displayPhone,
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // ─── Stats card ───────────────────────────────────────────
              Transform.translate(
                offset: const Offset(0, -20),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: profileAsync.when(
                    loading: () => const ShimmerLoading(
                        itemCount: 1, itemHeight: 40),
                    error: (_, __) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem('$displayTotalRequests',
                            AppStrings.profileStatsOrders),
                        _statItem('$displayTotalJobs',
                            AppStrings.profileStatsCompleted),
                        _statItem(
                          displayRating > 0
                              ? '${displayRating.toStringAsFixed(1)} ⭐'
                              : '—',
                          AppStrings.profileStatsScore,
                        ),
                      ],
                    ),
                    data: (p) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem(
                            '${p?.totalRequests ?? displayTotalRequests}',
                            AppStrings.profileStatsOrders),
                        _statItem(
                            '${p?.totalJobs ?? displayTotalJobs}',
                            AppStrings.profileStatsCompleted),
                        _statItem(
                          (p?.rating != null && p!.rating > 0)
                              ? '${p.rating.toStringAsFixed(1)} ⭐'
                              : (displayRating > 0
                                  ? '${displayRating.toStringAsFixed(1)} ⭐'
                                  : '—'),
                          AppStrings.profileStatsScore,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ─── Wallet section (moved from /wallet) ──────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: const WalletSection(),
              ),

              const SizedBox(height: 12),

              // ─── Role switcher ────────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: const RoleSwitcher(),
              ),

              const SizedBox(height: 16),

              // ─── Menu ──────────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ProfileMenuItem(
                      icon: Icons.person_outline,
                      label: AppStrings.personalInfo,
                      onTap: () => context.push('/profile/personal-info'),
                    ),
                    const Divider(height: 1, indent: 56, color: AppColors.border),
                    ProfileMenuItem(
                      icon: Icons.support_agent_outlined,
                      label: AppStrings.ticketList,
                      onTap: () => context.push('/support'),
                    ),
                    const Divider(height: 1, indent: 56, color: AppColors.border),
                    ProfileMenuItem(
                      icon: Icons.help_outline,
                      label: AppStrings.faq,
                      onTap: () => context.push('/profile/settings'),
                    ),
                    const Divider(height: 1, indent: 56, color: AppColors.border),
                    ProfileMenuItem(
                      icon: Icons.settings_outlined,
                      label: AppStrings.settings,
                      onTap: () => context.push('/profile/settings'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ─── Level badge card ──────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Text('🏅', style: TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.levelBadge, style: AppTypography.title),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.levelProgress,
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}
