import '../core/model/customer_model.dart';
import '../core/model/invoice_model.dart';
import '../core/model/product_model.dart';
import 'api_service.dart';

class PosService {
  PosService(this._apiService);

  final ApiService _apiService;

  Future<List<ProductModel>> fetchProducts({String? search}) async {
    final response = await _apiService.get(
      '/products',
      queryParameters: {
        'limit': 100,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    final items = (response['data']['items'] as List<dynamic>? ?? []);
    return items
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<CustomerModel>> fetchCustomers() async {
    final response =
        await _apiService.get('/customers', queryParameters: {'limit': 50});
    final items = (response['data']['items'] as List<dynamic>? ?? []);
    return items
        .map((item) => CustomerModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<InvoiceModel> createInvoice({
    required String paymentMethod,
    required double paidAmount,
    required double discount,
    required double taxPercent,
    required double previousBalanceUsed,
    String? customerId,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await _apiService.post(
      '/invoices',
      data: {
        'customer': customerId,
        'paymentMethod': paymentMethod,
        'paidAmount': paidAmount,
        'discount': discount,
        'taxPercent': taxPercent,
        'previousBalanceUsed': previousBalanceUsed,
        'items': items,
      },
    );

    return InvoiceModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}
