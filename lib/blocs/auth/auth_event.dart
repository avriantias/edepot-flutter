part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class RegisterEvent extends AuthEvent {
  final RegisterRequest request;

  RegisterEvent(this.request);

  @override
  List<Object?> get props => [request];
}

class LoginEvent extends AuthEvent {
  final LoginRequest request;

  LoginEvent(this.request);

  @override
  List<Object?> get props => [request];
}
