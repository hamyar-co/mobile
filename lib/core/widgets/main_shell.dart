import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import 'bottom_nav.dart';

class MainShell extends ConsumerWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final role = auth.valueOrNull is AuthStateAuthenticated
        ? (auth.valueOrNull as AuthStateAuthenticated).activeRole
        : UserRole.customer;

    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _indexForLocation(location, role);

    return Scaffold(
      body: child,
      bottomNavigationBar: HamyarBottomNav(
        currentIndex: currentIndex,
        onTap: (index) => _onNavTap(context, index, role),
        role: role,
      ),
    );
  }

  int _indexForLocation(String location, UserRole role) {
    if (role == UserRole.ambassador) {
      if (location.startsWith('/home')) return 0;
      if (location.startsWith('/requests')) return 1;
      if (location.startsWith('/chat')) return 2;
      if (location.startsWith('/profile')) return 3;
    } else {
      if (location.startsWith('/home')) return 0;
      if (location.startsWith('/requests')) return 1;
      if (location.startsWith('/chat')) return 2;
      if (location.startsWith('/wallet')) return 3;
      if (location.startsWith('/profile')) return 4;
    }
    return 0;
  }

  void _onNavTap(BuildContext context, int index, UserRole role) {
    if (role == UserRole.ambassador) {
      switch (index) {
        case 0:
          context.go('/home');
          break;
        case 1:
          context.go('/requests');
          break;
        case 2:
          context.go('/chat');
          break;
        case 3:
          context.go('/profile');
          break;
      }
    } else {
      switch (index) {
        case 0:
          context.go('/home');
          break;
        case 1:
          context.go('/requests');
          break;
        case 2:
          context.go('/chat');
          break;
        case 3:
          context.go('/wallet');
          break;
        case 4:
          context.go('/profile');
          break;
      }
    }
  }
}
