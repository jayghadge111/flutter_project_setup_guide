/// Body of `POST /auth/login`.
class LoginReqPayload {
  const LoginReqPayload({
    required this.username,
    required this.password,
    this.expiresInMins = 30,
  });

  final String username;
  final String password;
  final int expiresInMins;

  Map<String, dynamic> toJson() => {
    'username': username.trim(),
    'password': password,
    'expiresInMins': expiresInMins,
  };
}
