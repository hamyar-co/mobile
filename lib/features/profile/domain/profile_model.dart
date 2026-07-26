class ProfileModel {
  final String id;
  final String phone;
  final String? name;
  final String? email;
  final String? avatarUrl;
  final String? nationalId;
  final bool isAmbassadorApproved;
  final double rating;
  final int totalJobs;
  final int totalRequests;
  final DateTime createdAt;

  const ProfileModel({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    this.avatarUrl,
    this.nationalId,
    this.isAmbassadorApproved = false,
    this.rating = 0,
    this.totalJobs = 0,
    this.totalRequests = 0,
    required this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      nationalId: json['nationalId'] as String?,
      isAmbassadorApproved: json['isAmbassadorApproved'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalJobs: json['totalJobs'] as int? ?? 0,
      totalRequests: json['totalRequests'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'nationalId': nationalId,
      'isAmbassadorApproved': isAmbassadorApproved,
      'rating': rating,
      'totalJobs': totalJobs,
      'totalRequests': totalRequests,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
