import 'package:mobx_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:mobx_starter/feature/login/model/res_payload/login_res_payload.dart';

/// Contract for authentication. [OnlineLoginRepository] talks to the API,
/// [OfflineLoginRepository] returns dummy data — the controller never knows
/// which one it has.
abstract class LoginRepository {
  /// Signs in and persists the session. Throws on bad credentials.
  Future<LoginResPayload> login(LoginReqPayload payload);

  /// The stored user if a session exists, otherwise `null`.
  Future<LoginResPayload?> restoreSession();

  Future<void> logout();
}
