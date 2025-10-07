// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:edepot/models/signin_form_model.dart';
import 'package:edepot/models/signup_form_model.dart';
import 'package:edepot/services/auth_service.dart';
import 'package:equatable/equatable.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;

  AuthBloc(this.authService) : super(AuthInitial()) {
    on<RegisterEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        final message = await authService.register(event.request);
        emit(AuthRegisterSuccess(message));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });
    on<LoginEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        final role = await authService.login(event.request);
        emit(AuthSuccess(role));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });
  }
}
