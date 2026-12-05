import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/exceptions/error_logger.dart';
import 'package:mobx_starter/feature/home/model/res_payload/profile_res_payload.dart';
import 'package:mobx_starter/feature/home/repositories/repo.dart';

part 'home_store.g.dart';

class HomeStore = HomeStoreBase with _$HomeStore;

abstract class HomeStoreBase with Store {
  HomeStoreBase({required this.repository, required this.errorLogger});

  /// Resolved on every call so the offline / online switch is honoured.
  final HomeRepository Function() repository;
  final ErrorLogger errorLogger;

  @observable
  bool isLoading = true;

  @observable
  ProfileResPayload? profile;

  @observable
  Object? error;

  @action
  Future<void> loadProfile() async {
    isLoading = true;
    error = null;
    try {
      profile = await repository().fetchProfile();
    } catch (e, stackTrace) {
      errorLogger.logError(e, stackTrace);
      error = e;
    } finally {
      isLoading = false;
    }
  }
}
