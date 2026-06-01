class Profile {
  final String id;
  final String phoneNumber;
  final String? fullName;
  final String role;
  final String? businessId;
  final String? avatarUrl;

  const Profile({
    required this.id,
    required this.phoneNumber,
    this.fullName,
    required this.role,
    this.businessId,
    this.avatarUrl,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        phoneNumber: json['phone_number'] as String,
        fullName: json['full_name'] as String?,
        role: json['role'] as String,
        businessId: json['business_id'] as String?,
        avatarUrl: json['avatar_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'full_name': fullName,
        'role': role,
        'business_id': businessId,
        'avatar_url': avatarUrl,
      };
}
