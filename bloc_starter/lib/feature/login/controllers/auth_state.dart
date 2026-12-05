import 'package:equatable/equatable.dart';
import 'package:bloc_starter/feature/login/model/auth_status.dart';
import 'package:bloc_starter/feature/login/model/res_payload/login_res_payload.dart';

class AuthState extends Equatable {
  const AuthState({required this.status, this.user});

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  final AuthStatus status;
  final LoginResPayload? user;

  @override
  List<Object?> get props => [status, user?.id];
}
