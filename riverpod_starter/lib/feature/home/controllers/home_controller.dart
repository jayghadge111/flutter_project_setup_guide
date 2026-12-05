import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/feature/home/model/res_payload/profile_res_payload.dart';
import 'package:riverpod_starter/feature/home/repositories/repo.dart';

/// The signed-in user's profile. `ref.invalidate(profileProvider)` reloads.
final profileProvider = FutureProvider.autoDispose<ProfileResPayload>((
  ref,
) async {
  return ref.watch(homeRepositoryProvider).fetchProfile();
});
