import 'user_model.dart';

sealed class AuthState {
  const AuthState();
}

class AuthStateAuthenticated extends AuthState {
  final String userId;
  final List<String> roles;
  final UserRole activeRole;
  final bool isAmbassadorApproved;
  final UserModel? user;

  const AuthStateAuthenticated({
    required this.userId,
    required this.roles,
    required this.activeRole,
    this.isAmbassadorApproved = false,
    this.user,
  });
}

class AuthStateUnauthenticated extends AuthState {
  const AuthStateUnauthenticated();
}

class AuthStateLoading extends AuthState {
  const AuthStateLoading();
}
