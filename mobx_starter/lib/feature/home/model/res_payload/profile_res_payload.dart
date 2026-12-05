/// Response of `GET /auth/me`.
class ProfileResPayload {
  const ProfileResPayload({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.image,
    this.gender,
    this.role,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? image;
  final String? gender;
  final String? role;

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final first = firstName.isNotEmpty ? firstName[0] : '';
    final last = lastName.isNotEmpty ? lastName[0] : '';
    final value = '$first$last'.toUpperCase();
    return value.isEmpty ? '?' : value;
  }

  factory ProfileResPayload.fromJson(Map<String, dynamic> json) =>
      ProfileResPayload(
        id: (json['id'] as num?)?.toInt() ?? 0,
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        phone: json['phone'] as String?,
        image: json['image'] as String?,
        gender: json['gender'] as String?,
        role: json['role'] as String?,
      );
}
