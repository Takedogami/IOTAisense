import '../data/auth_service.dart';
import '../domain/login_request.dart';

class AuthRepository {
  final AuthService _service = AuthService();

  Future<bool> login(LoginRequest request) async {
    return _service.login(request);
  }
}
