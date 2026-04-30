import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/dashboard_model.dart';
import '../../services/dashboard_service.dart';

class DashboardViewModel extends FutureViewModel<void> {
  final _dashboardService = locator<DashboardService>();

  DashboardModel? dashboard;
  String? errorMessage;

  @override
  Future<void> futureToRun() async {
    try {
      dashboard = await _dashboardService.getDashboard();
    } catch (error) {
      errorMessage = error.toString();
    }
  }
}
