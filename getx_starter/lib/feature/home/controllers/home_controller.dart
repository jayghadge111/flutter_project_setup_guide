import 'package:get/get.dart';
import 'package:getx_starter/core/exceptions/error_logger.dart';
import 'package:getx_starter/feature/home/model/res_payload/profile_res_payload.dart';
import 'package:getx_starter/feature/home/repositories/repo.dart';

class HomeController extends GetxController {
  HomeController({required this._repository, required this._errorLogger});

  /// Resolved on every call so the offline / online switch is honoured.
  final HomeRepository Function() _repository;
  final ErrorLogger _errorLogger;

  final RxBool isLoading = true.obs;
  final Rxn<ProfileResPayload> profile = Rxn<ProfileResPayload>();
  final Rxn<Object> error = Rxn<Object>();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    error.value = null;
    try {
      profile.value = await _repository().fetchProfile();
    } catch (e, stackTrace) {
      _errorLogger.logError(e, stackTrace);
      error.value = e;
    } finally {
      isLoading.value = false;
    }
  }
}
