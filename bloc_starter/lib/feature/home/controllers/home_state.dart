import 'package:equatable/equatable.dart';
import 'package:bloc_starter/feature/home/model/res_payload/profile_res_payload.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded(this.profile);

  final ProfileResPayload profile;

  @override
  List<Object?> get props => [profile.id, profile.email];
}

final class HomeError extends HomeState {
  const HomeError(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}
