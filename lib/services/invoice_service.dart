import '../core/model/invoice_model.dart';
import 'api_service.dart';

class InvoiceService {
  InvoiceService(this._apiService);

  final ApiService _apiService;

  Future<List<InvoiceModel>> fetchInvoices() async {
    final response =
        await _apiService.get('/invoices', queryParameters: {'limit': 100});
    final items = (response['data']['items'] as List<dynamic>? ?? []);
    return items
        .map((item) => InvoiceModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<InvoiceModel> fetchInvoiceById(String id) async {
    final response = await _apiService.get('/invoices/$id');
    return InvoiceModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<int>> downloadInvoicePdf(String id) {
    return _apiService.getBytes('/invoices/$id/pdf');
  }
}
