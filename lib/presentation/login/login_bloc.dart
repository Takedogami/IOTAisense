import 'package:flutter_bloc/flutter_bloc.dart';
import '../../application/auth_repository.dart';
import 'login_event.dart';
import 'login_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository repository;

  LoginBloc(this.repository) : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  Future<void> _onLoginSubmitted(
  LoginSubmitted event,
  Emitter<LoginState> emit,
) async {
  emit(LoginLoading());
  final success = await repository.login(event.request);
  if (success) {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', event.request.username);
    await prefs.setString('domain', event.request.domain);
    emit(LoginSuccess());
  } else {
    emit(LoginFailure());
  }
}
}
