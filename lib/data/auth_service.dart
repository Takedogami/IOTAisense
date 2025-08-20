import '../domain/login_request.dart';

class AuthService {
  Future<bool> login(LoginRequest request) async {
    await Future.delayed(const Duration(seconds: 1)); // Simula rede

    if (request.domain == 'admin' &&
        request.username == 'admin' &&
        request.password == 'admin') {
      return true;
    }
    return false;
  }
}
