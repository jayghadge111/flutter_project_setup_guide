/// Response of `POST /auth/login`: the user plus tokens.
class LoginResPayload {
  const LoginResPayload({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.image,
    this.accessToken,
    this.refreshToken,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;
  final String? accessToken;
  final String? refreshToken;

  String get fullName => '$firstName $lastName'.trim();

  factory LoginResPayload.fromJson(Map<String, dynamic> json) =>
      LoginResPayload(
        id: (json['id'] as num?)?.toInt() ?? 0,
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        image: json['image'] as String?,
        accessToken: json['accessToken'] as String?,
        refreshToken: json['refreshToken'] as String?,
      );

  /// Without tokens — tokens are stored separately.
  Map<String, dynamic> toUserJson() => {
    'id': id,
    'username': username,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
    'image': image,
  };
}
