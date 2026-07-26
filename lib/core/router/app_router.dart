import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/requests/presentation/pages/create_request_page.dart';
import '../../features/requests/presentation/pages/request_detail_page.dart';
import '../../features/requests/presentation/pages/request_list_page.dart';
import '../../features/requests/presentation/pages/map_picker_page.dart';
import '../../features/bids/presentation/pages/bid_detail_page.dart';
import '../../features/chat/presentation/pages/chat_list_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/payment/presentation/pages/wallet_page.dart';
import '../../features/payment/presentation/pages/wallet_history_page.dart';
import '../../features/payment/presentation/pages/transaction_detail_page.dart';
import '../../features/payment/presentation/pages/add_bank_account_page.dart';
import '../../features/payment/presentation/pages/charge_wallet_page.dart';
import '../../features/payment/presentation/pages/payment_page.dart';
import '../../features/payment/domain/transaction_model.dart';
import '../../features/profile/presentation/pages/personal_info_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/terms_page.dart';
import '../../features/profile/presentation/pages/privacy_page.dart';
import '../../features/profile/presentation/pages/support_page.dart';
import '../../features/rating/presentation/pages/rating_page.dart';
import '../../features/support/presentation/pages/new_support_ticket_page.dart';
import '../../features/support/presentation/pages/support_ticket_detail_page.dart';
import '../../features/support/presentation/pages/support_tickets_page.dart';
import '../../features/user_profile/presentation/pages/user_public_profile_page.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/requests/domain/request_model.dart' as domain;
import '../../features/splash/pages/splash_page.dart';
import '../../features/onboarding/pages/onboarding_page.dart';
import '../widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class _AuthRouterNotifier extends ChangeNotifier {
  void notify() {
    notifyListeners();
  }
}

final _authChangeNotifier = _AuthRouterNotifier();

/// Smooth slide/fade transition for page changes.
Page<T> _smoothTransition<T>(Widget child) {
  return CustomTransitionPage<T>(
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        )),
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  ref.listen(authNotifierProvider, (prev, next) {
    _authChangeNotifier.notify();
  });

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: _authChangeNotifier,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authValue = ref.read(authNotifierProvider).valueOrNull;
      final isAuthenticated = authValue is AuthStateAuthenticated;
      final isPublicRoute = state.matchedLocation == '/landing' ||
          state.matchedLocation == '/splash' ||
          state.matchedLocation == '/onboarding' ||
          state.matchedLocation == '/' ||
          state.matchedLocation == '/login' ||
          state.matchedLocation.startsWith('/otp');

      if (!isAuthenticated && !isPublicRoute) return '/login';
      if (isAuthenticated && isPublicRoute && state.matchedLocation != '/')
        return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _smoothTransition(const SplashPage()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            _smoothTransition(const OnboardingPage()),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _smoothTransition(const LandingPage()),
      ),
      GoRoute(
        path: '/landing',
        pageBuilder: (context, state) => _smoothTransition(const LandingPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _smoothTransition(const LoginPage()),
      ),
      GoRoute(
        path: '/otp',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: OtpPage(phone: state.extra as String),
        ),
      ),
      GoRoute(
        path: '/role-selection',
        pageBuilder: (context, state) =>
            _smoothTransition(const RoleSelectionPage()),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => _smoothTransition(const HomePage()),
          ),
          GoRoute(
            path: '/requests',
            pageBuilder: (context, state) =>
                _smoothTransition(const RequestListPage()),
          ),
          GoRoute(
            path: '/chat',
            pageBuilder: (context, state) =>
                _smoothTransition(const ChatListPage()),
          ),
          GoRoute(
            path: '/wallet',
            pageBuilder: (context, state) => _smoothTransition(const WalletPage()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => _smoothTransition(const ProfilePage()),
          ),
        ],
      ),
      GoRoute(
        path: '/requests/create',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const CreateRequestPage(),
        ),
      ),
      GoRoute(
        path: '/requests/map-picker',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const MapPickerPage(),
        ),
      ),
      GoRoute(
        path: '/requests/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            key: state.pageKey,
            child: RequestDetailPage(requestId: id),
          );
        },
      ),
      GoRoute(
        path: '/bids/:requestId',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final requestId = state.pathParameters['requestId']!;
          return MaterialPage(
            key: state.pageKey,
            child: BidDetailPage(requestId: requestId),
          );
        },
      ),
      GoRoute(
        path: '/chat/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            key: state.pageKey,
            child: ChatPage(chatId: id),
          );
        },
      ),
      GoRoute(
        path: '/wallet/charge',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ChargeWalletPage(),
        ),
      ),
      GoRoute(
        path: '/wallet/history',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const WalletHistoryPage(),
        ),
      ),
      GoRoute(
        path: '/wallet/transaction',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final txn = state.extra as TransactionModel;
          return MaterialPage(
            key: state.pageKey,
            child: TransactionDetailPage(transaction: txn),
          );
        },
      ),
      GoRoute(
        path: '/wallet/bank-accounts',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const AddBankAccountPage(),
        ),
      ),
      GoRoute(
        path: '/profile/personal-info',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const PersonalInfoPage(),
        ),
      ),
      GoRoute(
        path: '/profile/settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const SettingsPage(),
        ),
      ),
      GoRoute(
        path: '/profile/settings/terms',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const TermsPage(),
        ),
      ),
      GoRoute(
        path: '/profile/settings/privacy',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const PrivacyPage(),
        ),
      ),
      GoRoute(
        path: '/profile/settings/support',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const SupportPage(),
        ),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const NotificationsPage(),
        ),
      ),
      GoRoute(
        path: '/payment',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const PaymentPage(),
        ),
      ),
      GoRoute(
        path: '/rating/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            key: state.pageKey,
            child: RatingPage(orderId: id),
          );
        },
      ),
      GoRoute(
        path: '/support',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            const MaterialPage(child: SupportTicketsPage()),
      ),
      GoRoute(
        path: '/support/new',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            const MaterialPage(child: NewSupportTicketPage()),
      ),
      GoRoute(
        path: '/support/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            key: state.pageKey,
            child: SupportTicketDetailPage(ticketId: id),
          );
        },
      ),
      GoRoute(
        path: '/profile/user',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? const {};
          return MaterialPage(
            key: state.pageKey,
            child: UserPublicProfilePage(
              userId: (extra['userId'] as String?) ?? '',
              displayName: (extra['displayName'] as String?) ?? 'کاربر',
              avatarUrl: extra['avatarUrl'] as String?,
              phone: extra['phone'] as String?,
              viewerRole: (extra['viewerRole'] as UserRole?) ?? UserRole.customer,
              requestStatus: (extra['requestStatus'] as String?) == 'completed'
                  ? domain.RequestStatus.completed
                  : (extra['requestStatus'] as String?) == 'cancelled'
                      ? domain.RequestStatus.cancelled
                      : (extra['requestStatus'] as String?) == 'expired'
                          ? domain.RequestStatus.expired
                          : domain.RequestStatus.inProgress,
            ),
          );
        },
      ),
    ],
  );
});
