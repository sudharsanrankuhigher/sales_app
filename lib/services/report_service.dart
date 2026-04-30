import '../core/model/report_model.dart';
import 'api_service.dart';

class ReportService {
  ReportService(this._apiService);

  final ApiService _apiService;

  Future<ReportModel> getReport({
    String? dateFrom,
    String? dateTo,
  }) async {
    final response = await _apiService.get(
      '/reports',
      queryParameters: {
        if (dateFrom != null && dateFrom.isNotEmpty) 'dateFrom': dateFrom,
        if (dateTo != null && dateTo.isNotEmpty) 'dateTo': dateTo,
      },
    );
    return ReportModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<int>> exportReport({
    required String type,
    required String format,
    String? dateFrom,
    String? dateTo,
  }) {
    return _apiService.getBytes(
      '/reports/export',
      queryParameters: {
        'type': type,
        'format': format,
        if (dateFrom != null && dateFrom.isNotEmpty) 'dateFrom': dateFrom,
        if (dateTo != null && dateTo.isNotEmpty) 'dateTo': dateTo,
      },
    );
  }
}
