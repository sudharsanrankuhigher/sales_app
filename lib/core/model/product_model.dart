import 'category_model.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.barcode,
    required this.image,
    required this.taxPercent,
    required this.costPrice,
    required this.isActive,
    this.category,
  });

  final String id;
  final String name;
  final double price;
  final int stock;
  final String barcode;
  final String image;
  final double taxPercent;
  final double costPrice;
  final bool isActive;
  final CategoryModel? category;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      barcode: json['barcode']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      taxPercent: (json['taxPercent'] as num?)?.toDouble() ?? 0,
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'stock': stock,
      'barcode': barcode,
      'image': image,
      'taxPercent': taxPercent,
      'costPrice': costPrice,
      'isActive': isActive,
      'category': category?.id,
    };
  }
}
