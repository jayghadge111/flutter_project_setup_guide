import 'package:equatable/equatable.dart';
import 'package:bloc_starter/feature/login/model/req_payload/login_req_payload.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted(this.payload);

  final LoginReqPayload payload;

  @override
  List<Object?> get props => [payload.username];
}
