import '../../domain/models/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../services/auth_api_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;
  User? _currentUser;

  AuthRepositoryImpl(this._apiService);

  @override
  Future<User> login(String username, String password) async {
    final data = await _apiService.login(username, password);
    if (data['success'] == true) {
      _currentUser = User.fromJson(data);
      return _currentUser!;
    } else {
      throw Exception(data['message']);
    }
  }

  @override
  Future<User> register(String username, String email, String password) async {
    final data = await _apiService.register(username, email, password);
    if (data['success'] == true) {
      _currentUser = User.fromJson(data);
      return _currentUser!;
    } else {
      throw Exception(data['message']);
    }
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  User? getCurrentUser() {
    return _currentUser;
  }
}
