import '../core/model/customer_model.dart';
import '../core/model/invoice_model.dart';
import 'api_service.dart';

class CustomerService {
  CustomerService(this._apiService);

  final ApiService _apiService;

  Future<List<CustomerModel>> fetchCustomers() async {
    final response =
        await _apiService.get('/customers', queryParameters: {'limit': 100});
    final items = (response['data']['items'] as List<dynamic>? ?? []);
    return items
        .map((item) => CustomerModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createCustomer({
    required String name,
    required String phone,
    required String email,
    required String address,
    required String gstNumber,
    required double openingBalance,
  }) async {
    await _apiService.post(
      '/customers',
      data: {
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'gstNumber': gstNumber,
        'openingBalance': openingBalance,
      },
    );
  }

  Future<void> updateCustomer({
    required String id,
    required String name,
    required String phone,
    required String email,
    required String address,
    required String gstNumber,
    required double openingBalance,
  }) async {
    await _apiService.put(
      '/customers/$id',
      data: {
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'gstNumber': gstNumber,
        'openingBalance': openingBalance,
      },
    );
  }

  Future<void> deleteCustomer(String id) async {
    await _apiService.delete('/customers/$id');
  }

  Future<List<InvoiceModel>> fetchCustomerInvoices(String id) async {
    final response = await _apiService
        .get('/customers/$id/invoices', queryParameters: {'limit': 50});
    final items =
        (response['data']['invoices']['items'] as List<dynamic>? ?? []);
    return items
        .map((item) => InvoiceModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
