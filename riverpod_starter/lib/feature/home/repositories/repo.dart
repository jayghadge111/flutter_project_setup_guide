import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/providers/core_providers.dart';
import 'package:riverpod_starter/feature/home/repositories/offline_repo.dart';
import 'package:riverpod_starter/feature/home/repositories/online_repo.dart';
import 'package:riverpod_starter/feature/home/model/res_payload/profile_res_payload.dart';

abstract class HomeRepository {
  Future<ProfileResPayload> fetchProfile();
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final isOffline = ref.watch(offlineModeStateProvider);
  if (isOffline) {
    return OfflineHomeRepository(storage: ref.watch(sessionStorageProvider));
  } else {
    return OnlineHomeRepository(ref.watch(dioProvider));
  }
});
