import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/constants/api_endpoints.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/exceptions/app_exception.dart';
import 'package:riverpod_starter/core/exceptions/error_mapper.dart';
import 'package:riverpod_starter/core/network/interceptors/auth_interceptor.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';
import 'package:riverpod_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:riverpod_starter/feature/login/model/res_payload/login_res_payload.dart';
import 'package:riverpod_starter/feature/login/repositories/repo.dart';

class OnlineLoginRepository implements LoginRepository {
  OnlineLoginRepository(this._client, {required this._storage});

  final Dio _client;
  final SessionStorage _storage;

  @override
  Future<LoginResPayload> login(LoginReqPayload payload) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: payload.toJson(),
        options: Options(extra: {AuthInterceptor.skipAuth: true}),
      );

      final data = response.data;
      if (data == null) {
        throw AppException(
          code: response.statusCode ?? -1,
          message: AppMessages.emptyResponse,
        );
      }

      final result = LoginResPayload.fromJson(data);
      final accessToken = result.accessToken;
      if (accessToken == null) {
        throw AppException(
          code: response.statusCode ?? -1,
          message: AppMessages.unexpectedFormat,
        );
      }

      await _storage.saveTokens(
        accessToken: accessToken,
        refreshToken: result.refreshToken ?? '',
      );
      await _storage.saveUser(result.toUserJson());
      return result;
    } on DioException catch (e) {
      throw ErrorMapper.unwrap(e);
    }
  }

  @override
  Future<LoginResPayload?> restoreSession() async {
    final token = await _storage.readAccessToken();
    final user = await _storage.readUser();
    if (token == null || user == null) return null;
    return LoginResPayload.fromJson(user);
  }

  @override
  Future<void> logout() async {
    // If your backend has a logout / revoke endpoint, call it here first.
    await _storage.clearSession();
  }
}
