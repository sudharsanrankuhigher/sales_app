class RevenuePoint {
  const RevenuePoint({required this.label, required this.value});

  final String label;
  final double value;

  factory RevenuePoint.fromJson(Map<String, dynamic> json) {
    return RevenuePoint(
      label: json['label']?.toString() ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DashboardModel {
  const DashboardModel({
    required this.dailySales,
    required this.weeklySales,
    required this.monthlySales,
    required this.revenueSummary,
  });

  final double dailySales;
  final double weeklySales;
  final double monthlySales;
  final List<RevenuePoint> revenueSummary;

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final sales = json['sales'] as Map<String, dynamic>? ?? {};
    return DashboardModel(
      dailySales: (sales['daily'] as num?)?.toDouble() ?? 0,
      weeklySales: (sales['weekly'] as num?)?.toDouble() ?? 0,
      monthlySales: (sales['monthly'] as num?)?.toDouble() ?? 0,
      revenueSummary: (json['revenueSummary'] as List<dynamic>? ?? [])
          .map((item) => RevenuePoint.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
