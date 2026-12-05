import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/feature/home/controllers/home_state.dart';
import 'package:bloc_starter/feature/home/repositories/repo.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required this._repository}) : super(const HomeLoading());

  /// Resolved on every call so the offline / online switch is honoured.
  final HomeRepository Function() _repository;

  Future<void> loadProfile() async {
    emit(const HomeLoading());
    try {
      emit(HomeLoaded(await _repository().fetchProfile()));
    } catch (error, stackTrace) {
      emit(HomeError(error));
      addError(error, stackTrace);
    }
  }
}
