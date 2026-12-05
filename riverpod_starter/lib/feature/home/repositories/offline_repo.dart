import 'package:riverpod_starter/core/constants/app_constants.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';
import 'package:riverpod_starter/feature/home/model/res_payload/profile_res_payload.dart';
import 'package:riverpod_starter/feature/home/repositories/repo.dart';

class OfflineHomeRepository implements HomeRepository {
  OfflineHomeRepository({required this._storage});

  final SessionStorage _storage;

  @override
  Future<ProfileResPayload> fetchProfile() async {
    await Future<void>.delayed(AppConstants.offlineLatency);
    final user = await _storage.readUser() ?? const {};
    return ProfileResPayload.fromJson({
      ...user,
      'phone': '+1 555 0100',
      'gender': 'female',
      'role': 'admin',
    });
  }
}
