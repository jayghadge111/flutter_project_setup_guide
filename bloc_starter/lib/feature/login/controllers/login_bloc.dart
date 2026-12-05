import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/constants/app_messages.dart';
import 'package:bloc_starter/feature/login/controllers/auth_cubit.dart';
import 'package:bloc_starter/feature/login/controllers/login_event.dart';
import 'package:bloc_starter/feature/login/controllers/login_state.dart';
import 'package:bloc_starter/feature/login/repositories/repo.dart';
import 'package:bloc_starter/shared/utils/global_snackbar.dart';

/// Handles the login form submission.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this._repository, required this._authCubit})
    : super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginRepository _repository;
  final AuthCubit _authCubit;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state is LoginLoading) return;
    emit(const LoginLoading());
    try {
      final user = await _repository.login(event.payload);
      emit(const LoginSuccess());
      _authCubit.setAuthenticated(user);
      GlobalSnackbar.showSuccess(AppMessages.loginSuccess);
    } catch (error, stackTrace) {
      emit(LoginFailure(error));
      addError(error, stackTrace);
    }
  }
}
