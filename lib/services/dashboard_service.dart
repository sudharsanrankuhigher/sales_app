import '../core/model/dashboard_model.dart';
import 'api_service.dart';

class DashboardService {
  DashboardService(this._apiService);

  final ApiService _apiService;

  Future<DashboardModel> getDashboard() async {
    final response = await _apiService.get('/dashboard');
    return DashboardModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}
