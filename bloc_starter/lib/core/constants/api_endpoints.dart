/// Every API path in one place. Paths are relative to `EnvConfig.baseUrl`.
class ApiEndpoints {
  ApiEndpoints._();

  // ---- Auth ----
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String currentUser = '/auth/me';

  // ---- Add feature endpoints below ----
  // static const String orders = '/orders';
  // static String orderById(String id) => '/orders/$id';
}
