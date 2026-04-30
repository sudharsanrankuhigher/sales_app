class InvoiceItemModel {
  const InvoiceItemModel({
    required this.name,
    required this.quantity,
    required this.price,
    required this.discount,
    required this.taxPercent,
  });

  final String name;
  final int quantity;
  final double price;
  final double discount;
  final double taxPercent;

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      name: json['name']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      taxPercent: (json['taxPercent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.customerName,
    required this.paymentMethod,
    required this.createdAt,
    required this.grandTotal,
    required this.paidAmount,
    required this.dueAmount,
    required this.gstNumber,
    required this.items,
  });

  final String id;
  final String invoiceNumber;
  final String customerName;
  final String paymentMethod;
  final DateTime? createdAt;
  final double grandTotal;
  final double paidAmount;
  final double dueAmount;
  final String gstNumber;
  final List<InvoiceItemModel> items;

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? 'Walk-in Customer',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0,
      gstNumber: json['gstNumber']?.toString() ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
              (item) => InvoiceItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
