class ReportMetricPoint {
  const ReportMetricPoint({
    required this.label,
    required this.value,
    this.count = 0,
  });

  final String label;
  final double value;
  final int count;

  factory ReportMetricPoint.fromJson(Map<String, dynamic> json) {
    return ReportMetricPoint(
      label:
          json['paymentMethod']?.toString() ?? json['date']?.toString() ?? '',
      value: (json['total'] as num?)?.toDouble() ??
          (json['totalSales'] as num?)?.toDouble() ??
          0,
      count: (json['count'] as num?)?.toInt() ??
          (json['invoices'] as num?)?.toInt() ??
          0,
    );
  }
}

class ProductPerformanceModel {
  const ProductPerformanceModel({
    required this.productId,
    required this.name,
    required this.soldQuantity,
    required this.revenue,
    required this.estimatedCost,
    required this.estimatedProfit,
  });

  final String productId;
  final String name;
  final int soldQuantity;
  final double revenue;
  final double estimatedCost;
  final double estimatedProfit;

  factory ProductPerformanceModel.fromJson(Map<String, dynamic> json) {
    return ProductPerformanceModel(
      productId: json['productId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      soldQuantity: (json['soldQuantity'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble() ?? 0,
      estimatedProfit: (json['estimatedProfit'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DateWiseSalesModel {
  const DateWiseSalesModel({
    required this.date,
    required this.invoiceNumber,
    required this.customerName,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.salesAmount,
    required this.paymentMethod,
  });

  final String date;
  final String invoiceNumber;
  final String customerName;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double salesAmount;
  final String paymentMethod;

  factory DateWiseSalesModel.fromJson(Map<String, dynamic> json) {
    return DateWiseSalesModel(
      date: json['date']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      salesAmount: (json['salesAmount'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['paymentMethod']?.toString() ?? '',
    );
  }
}

class ProfitLossModel {
  const ProfitLossModel({
    required this.inventoryValue,
    required this.grossRevenue,
    required this.estimatedCostOfGoodsSold,
    required this.estimatedProfit,
  });

  final double inventoryValue;
  final double grossRevenue;
  final double estimatedCostOfGoodsSold;
  final double estimatedProfit;

  factory ProfitLossModel.fromJson(Map<String, dynamic> json) {
    return ProfitLossModel(
      inventoryValue: (json['inventoryValue'] as num?)?.toDouble() ?? 0,
      grossRevenue: (json['grossRevenue'] as num?)?.toDouble() ?? 0,
      estimatedCostOfGoodsSold:
          (json['estimatedCostOfGoodsSold'] as num?)?.toDouble() ?? 0,
      estimatedProfit: (json['estimatedProfit'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SalesReportModel {
  const SalesReportModel({
    required this.totalSales,
    required this.totalPaid,
    required this.totalDue,
    required this.totalTax,
    required this.totalDiscount,
    required this.invoiceCount,
    required this.averageOrderValue,
    required this.paymentBreakdown,
    required this.salesTimeline,
  });

  final double totalSales;
  final double totalPaid;
  final double totalDue;
  final double totalTax;
  final double totalDiscount;
  final int invoiceCount;
  final double averageOrderValue;
  final List<ReportMetricPoint> paymentBreakdown;
  final List<ReportMetricPoint> salesTimeline;

  factory SalesReportModel.fromJson(Map<String, dynamic> json) {
    return SalesReportModel(
      totalSales: (json['totalSales'] as num?)?.toDouble() ?? 0,
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0,
      totalDue: (json['totalDue'] as num?)?.toDouble() ?? 0,
      totalTax: (json['totalTax'] as num?)?.toDouble() ?? 0,
      totalDiscount: (json['totalDiscount'] as num?)?.toDouble() ?? 0,
      invoiceCount: (json['invoiceCount'] as num?)?.toInt() ?? 0,
      averageOrderValue: (json['averageOrderValue'] as num?)?.toDouble() ?? 0,
      paymentBreakdown: (json['paymentBreakdown'] as List<dynamic>? ?? [])
          .map((item) =>
              ReportMetricPoint.fromJson(item as Map<String, dynamic>))
          .toList(),
      salesTimeline: (json['salesTimeline'] as List<dynamic>? ?? [])
          .map((item) =>
              ReportMetricPoint.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ReportModel {
  const ReportModel({
    required this.salesReport,
    required this.productPerformance,
    required this.dateWiseSales,
    required this.profitLoss,
  });

  final SalesReportModel salesReport;
  final List<ProductPerformanceModel> productPerformance;
  final List<DateWiseSalesModel> dateWiseSales;
  final ProfitLossModel profitLoss;

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      salesReport: SalesReportModel.fromJson(
        json['salesReport'] as Map<String, dynamic>? ?? {},
      ),
      productPerformance: (json['productPerformance'] as List<dynamic>? ?? [])
          .map((item) =>
              ProductPerformanceModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      dateWiseSales: (json['dateWiseSales'] as List<dynamic>? ?? [])
          .map((item) =>
              DateWiseSalesModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      profitLoss: ProfitLossModel.fromJson(
        json['profitLoss'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
