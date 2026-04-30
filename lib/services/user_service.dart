import '../core/model/user_model.dart';
import 'api_service.dart';

class UserService {
  UserService(this._apiService);

  final ApiService _apiService;

  Future<List<UserModel>> fetchUsers() async {
    final response =
        await _apiService.get('/users', queryParameters: {'limit': 100});
    final items = (response['data']['items'] as List<dynamic>? ?? []);
    return items
        .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    required String gstNumber,
    required bool isActive,
  }) async {
    await _apiService.post(
      '/users',
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
        'gstNumber': gstNumber,
        'isActive': isActive,
      },
    );
  }

  Future<void> updateUser({
    required String id,
    required String name,
    required String email,
    required String phone,
    required String role,
    required String gstNumber,
    required bool isActive,
    String? password,
  }) async {
    await _apiService.put(
      '/users/$id',
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'gstNumber': gstNumber,
        'isActive': isActive,
        if (password != null && password.isNotEmpty) 'password': password,
      },
    );
  }

  Future<void> deleteUser(String id) async {
    await _apiService.delete('/users/$id');
  }
}
