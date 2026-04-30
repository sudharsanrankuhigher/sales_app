import '../core/model/category_model.dart';
import 'api_service.dart';

class CategoryService {
  CategoryService(this._apiService);

  final ApiService _apiService;

  Future<List<CategoryModel>> fetchCategories() async {
    final response =
        await _apiService.get('/categories', queryParameters: {'limit': 100});
    final items = _extractItems(response);
    return items
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createCategory({
    required String name,
    required String description,
  }) async {
    await _apiService.post(
      '/categories',
      data: {
        'name': name,
        'description': description,
      },
    );
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String description,
  }) async {
    await _apiService.put(
      '/categories/$id',
      data: {
        'name': name,
        'description': description,
      },
    );
  }

  Future<void> deleteCategory(String id) async {
    await _apiService.delete('/categories/$id');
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
