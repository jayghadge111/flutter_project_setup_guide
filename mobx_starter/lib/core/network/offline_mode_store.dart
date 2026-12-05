import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/config/app_config.dart';

part 'offline_mode_store.g.dart';

/// `true` → repositories use their offline (mock) implementation.
/// Starts from the flavor and can be toggled at runtime outside PROD.
class OfflineModeStore = OfflineModeStoreBase with _$OfflineModeStore;

abstract class OfflineModeStoreBase with Store {
  @observable
  bool isOffline = AppConfig.instance.isOffline;

  @action
  void set(bool value) => isOffline = value;
}
