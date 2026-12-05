import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/constants/app_constants.dart';
import 'package:riverpod_starter/core/exceptions/api_exception.dart';
import 'package:riverpod_starter/core/exceptions/app_exception.dart';
import 'package:riverpod_starter/core/exceptions/error_mapper.dart';
import 'package:riverpod_starter/core/exceptions/no_internet_exception.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';
import 'package:riverpod_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:riverpod_starter/feature/login/repositories/offline_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('AppConfig', () {
    test('offline flavor boots without a .env file', () {
      AppConfig.initialize(AppEnvironment.offline);
      expect(AppConfig.instance.name, 'OFFLINE');
      expect(AppConfig.instance.isOffline, isTrue);
    });

    test('dev flavor without .env fails fast on the required base URL', () {
      expect(() => AppConfig.initialize(AppEnvironment.dev), throwsStateError);
    });
  });

  group('ApiException', () {
    Response<dynamic> response(int status, dynamic data) => Response(
      requestOptions: RequestOptions(path: '/x'),
      statusCode: status,
      data: data,
    );

    test('prefers the server message', () {
      final e = ApiException.fromResponse(
        response(400, {'message': 'Invalid credentials'}),
      );
      expect(e.message, 'Invalid credentials');
    });

    test('falls back to a status message', () {
      expect(ApiException.fromResponse(response(503, '')).message,
          'Service unavailable');
    });
  });

  group('ErrorMapper', () {
    test('unwraps the typed error attached to a DioException', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/x'),
        error: NoInternetException(),
      );
      expect(ErrorMapper.unwrap(dioError), isA<NoInternetException>());
      expect(ErrorMapper.isConnectivityError(dioError), isTrue);
    });
  });

  group('OfflineLoginRepository', () {
    late OfflineLoginRepository repo;

    setUp(() => repo = OfflineLoginRepository(storage: SessionStorage()));

    test('logs in with the demo account and restores the session', () async {
      final user = await repo.login(
        const LoginReqPayload(
          username: AppConstants.demoUsername,
          password: AppConstants.demoPassword,
        ),
      );
      expect(user.username, AppConstants.demoUsername);
      expect((await repo.restoreSession())?.id, user.id);

      await repo.logout();
      expect(await repo.restoreSession(), isNull);
    });

    test('rejects wrong credentials', () {
      expect(
        repo.login(const LoginReqPayload(username: 'x', password: 'wrong!')),
        throwsA(isA<AppException>()),
      );
    });
  });
}
