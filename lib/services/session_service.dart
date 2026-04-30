import '../core/model/user_model.dart';

class SessionService {
  String? _token;
  UserModel? _currentUser;

  String? get token => _token;
  UserModel? get currentUser => _currentUser;

  void saveSession({
    required String token,
    required UserModel user,
  }) {
    _token = token;
    _currentUser = user;
  }

  void clear() {
    _token = null;
    _currentUser = null;
  }
}
