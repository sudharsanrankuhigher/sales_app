import '../core/model/product_model.dart';
import 'api_service.dart';

class InventoryResponse {
  const InventoryResponse({
    required this.items,
    required this.totalProducts,
    required this.totalUnits,
    required this.inventoryValue,
    required this.lowStockItems,
  });

  final List<ProductModel> items;
  final int totalProducts;
  final int totalUnits;
  final double inventoryValue;
  final int lowStockItems;
}

class ProductService {
  ProductService(this._apiService);

  final ApiService _apiService;

  Future<List<ProductModel>> fetchProducts({String? search}) async {
    final response = await _apiService.get(
      '/products',
      queryParameters: {
        'limit': 100,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    final items = _extractItems(response);
    return items
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<InventoryResponse> fetchInventory({
    String? search,
    bool lowStockOnly = false,
    int? stockBelow,
  }) async {
    final response = await _apiService.get(
      '/products/inventory',
      queryParameters: {
        'limit': 100,
        if (search != null && search.isNotEmpty) 'search': search,
        if (lowStockOnly) 'lowStock': 'true',
        if (stockBelow != null) 'stockBelow': stockBelow,
      },
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final items = (data['items'] as List<dynamic>? ?? [])
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
    final summary = data['summary'] as Map<String, dynamic>? ?? {};

    return InventoryResponse(
      items: items,
      totalProducts: (summary['totalProducts'] as num?)?.toInt() ?? 0,
      totalUnits: (summary['totalUnits'] as num?)?.toInt() ?? 0,
      inventoryValue: (summary['inventoryValue'] as num?)?.toDouble() ?? 0,
      lowStockItems: (summary['lowStockItems'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> createProduct({
    required String name,
    required double price,
    required int stock,
    required String barcode,
    required String image,
    required double taxPercent,
    String? categoryId,
  }) async {
    await _apiService.post(
      '/products',
      data: {
        'name': name,
        'price': price,
        'stock': stock,
        'barcode': barcode,
        'image': image,
        'taxPercent': taxPercent,
        if (categoryId != null && categoryId.isNotEmpty) 'category': categoryId,
      },
    );
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    required double price,
    required int stock,
    required String barcode,
    required String image,
    required double taxPercent,
    String? categoryId,
  }) async {
    await _apiService.put(
      '/products/$id',
      data: {
        'name': name,
        'price': price,
        'stock': stock,
        'barcode': barcode,
        'image': image,
        'taxPercent': taxPercent,
        'category': categoryId,
      },
    );
  }

  Future<void> addStock({
    required String id,
    required int quantity,
    String note = '',
  }) async {
    await _apiService.post(
      '/products/$id/stock/add',
      data: {
        'quantity': quantity,
        'note': note,
      },
    );
  }

  Future<void> removeStock({
    required String id,
    required int quantity,
    String note = '',
  }) async {
    await _apiService.post(
      '/products/$id/stock/remove',
      data: {
        'quantity': quantity,
        'note': note,
      },
    );
  }

  Future<void> setStock({
    required String id,
    required int stock,
    String note = '',
  }) async {
    await _apiService.put(
      '/products/$id/stock',
      data: {
        'stock': stock,
        'note': note,
      },
    );
  }

  Future<void> deleteProduct(String id) async {
    await _apiService.delete('/products/$id');
  }

  List<dynamic> _extractItems(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is List<dynamic>) {
      return data;
    }
    if (data is Map<String, dynamic>) {
      final items = data['items'];
      if (items is List<dynamic>) {
        return items;
      }
    }
    return const [];
  }
}
