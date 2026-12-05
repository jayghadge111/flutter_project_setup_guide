import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/constants/api_endpoints.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/exceptions/app_exception.dart';
import 'package:riverpod_starter/core/exceptions/error_mapper.dart';
import 'package:riverpod_starter/feature/home/model/res_payload/profile_res_payload.dart';
import 'package:riverpod_starter/feature/home/repositories/repo.dart';

class OnlineHomeRepository implements HomeRepository {
  OnlineHomeRepository(this._client);

  final Dio _client;

  @override
  Future<ProfileResPayload> fetchProfile() async {
    try {
      // The bearer token is added by AuthInterceptor.
      final response = await _client.get<Map<String, dynamic>>(
        ApiEndpoints.currentUser,
      );
      final data = response.data;
      if (data == null) {
        throw AppException(
          code: response.statusCode ?? -1,
          message: AppMessages.emptyResponse,
        );
      }
      return ProfileResPayload.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.unwrap(e);
    }
  }
}
