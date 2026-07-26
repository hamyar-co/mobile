enum UserRole {
  customer,
  ambassador,
  superAdmin;

  String get value {
    switch (this) {
      case UserRole.customer:
        return 'customer';
      case UserRole.ambassador:
        return 'ambassador';
      case UserRole.superAdmin:
        return 'super_admin';
    }
  }

  String get label {
    switch (this) {
      case UserRole.customer:
        return 'مشتری';
      case UserRole.ambassador:
        return 'سفیر';
      case UserRole.superAdmin:
        return 'مدیر سیستم';
    }
  }

  static UserRole fromString(String role) {
    switch (role) {
      case 'customer':
        return UserRole.customer;
      case 'ambassador':
        return UserRole.ambassador;
      case 'super_admin':
        return UserRole.superAdmin;
      default:
        throw ArgumentError('Unknown role: $role');
    }
  }
}

class UserModel {
  final String id;
  final String phone;
  final String? name;
  final List<UserRole> roles;
  final UserRole activeRole;
  final bool isAmbassadorApproved;
  final String? avatarUrl;
  final double rating;
  final int totalJobs;

  const UserModel({
    required this.id,
    required this.phone,
    this.name,
    required this.roles,
    required this.activeRole,
    this.isAmbassadorApproved = false,
    this.avatarUrl,
    this.rating = 0,
    this.totalJobs = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String?,
      roles: (json['roles'] as List<dynamic>)
          .map((e) => UserRole.fromString(e as String))
          .toList(),
      activeRole: json['activeRole'] != null
          ? UserRole.fromString(json['activeRole'] as String)
          : UserRole.customer,
      isAmbassadorApproved: json['isAmbassadorApproved'] as bool? ?? false,
      avatarUrl: json['avatarUrl'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalJobs: json['totalJobs'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'roles': roles.map((e) => e.value).toList(),
      'activeRole': activeRole.value,
      'isAmbassadorApproved': isAmbassadorApproved,
      'avatarUrl': avatarUrl,
      'rating': rating,
      'totalJobs': totalJobs,
    };
  }
}
