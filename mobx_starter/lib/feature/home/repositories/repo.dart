import 'package:mobx_starter/feature/home/model/res_payload/profile_res_payload.dart';

abstract class HomeRepository {
  Future<ProfileResPayload> fetchProfile();
}
