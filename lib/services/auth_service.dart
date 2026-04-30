import '../core/model/auth_response_model.dart';
import 'api_service.dart';
import 'session_service.dart';

class AuthService {
  AuthService(this._apiService, this._sessionService);

  final ApiService _apiService;
  final SessionService _sessionService;

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final result = AuthResponseModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
    _sessionService.saveSession(token: result.token, user: result.user);
    return result;
  }

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String gstNumber,
    required String role,
  }) async {
    final response = await _apiService.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'gstNumber': gstNumber,
        'role': role,
      },
    );

    final result = AuthResponseModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
    _sessionService.saveSession(token: result.token, user: result.user);
    return result;
  }
}
