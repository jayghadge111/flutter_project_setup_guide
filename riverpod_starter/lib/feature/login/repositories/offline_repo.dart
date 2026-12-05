import 'package:riverpod_starter/core/constants/app_constants.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/exceptions/app_exception.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';
import 'package:riverpod_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:riverpod_starter/feature/login/model/res_payload/login_res_payload.dart';
import 'package:riverpod_starter/feature/login/repositories/repo.dart';

/// Dummy authentication: accepts [AppConstants.demoUsername] /
/// [AppConstants.demoPassword] and never touches the network.
class OfflineLoginRepository implements LoginRepository {
  OfflineLoginRepository({required this._storage});

  final SessionStorage _storage;

  static const _dummyUser = LoginResPayload(
    id: 1,
    username: AppConstants.demoUsername,
    email: 'emily.johnson@example.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    accessToken: 'offline-access-token',
    refreshToken: 'offline-refresh-token',
  );

  @override
  Future<LoginResPayload> login(LoginReqPayload payload) async {
    await Future<void>.delayed(AppConstants.offlineLatency);

    final valid =
        payload.username.trim() == AppConstants.demoUsername &&
        payload.password == AppConstants.demoPassword;
    if (!valid) {
      throw AppException(code: 401, message: AppMessages.invalidCredentials);
    }

    await _storage.saveTokens(
      accessToken: _dummyUser.accessToken!,
      refreshToken: _dummyUser.refreshToken!,
    );
    await _storage.saveUser(_dummyUser.toUserJson());
    return _dummyUser;
  }

  @override
  Future<LoginResPayload?> restoreSession() async {
    final user = await _storage.readUser();
    return user == null ? null : LoginResPayload.fromJson(user);
  }

  @override
  Future<void> logout() => _storage.clearSession();
}
