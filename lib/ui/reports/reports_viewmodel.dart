import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/report_model.dart';
import '../../services/download_service.dart';
import '../../services/report_service.dart';

class ReportsViewModel extends BaseViewModel {
  ReportsViewModel() {
    loadReports();
  }

  final _reportService = locator<ReportService>();
  final _downloadService = locator<DownloadService>();
  final _dateFormatter = DateFormat('yyyy-MM-dd');

  ReportModel? report;
  String? dateFrom;
  String? dateTo;
  String? statusMessage;
  bool isExportingCsv = false;
  bool isExportingPdf = false;
  bool isExportingXlsx = false;

  String get dateRangeLabel {
    final from = dateFrom ?? 'Beginning';
    final to = dateTo ?? 'Today';
    return '$from to $to';
  }

  void setDateFrom(DateTime? value) {
    dateFrom = value == null ? null : _dateFormatter.format(value);
    notifyListeners();
  }

  void setDateTo(DateTime? value) {
    dateTo = value == null ? null : _dateFormatter.format(value);
    notifyListeners();
  }

  void clearFilters() {
    dateFrom = null;
    dateTo = null;
    notifyListeners();
  }

  Future<void> loadReports() async {
    setBusy(true);
    statusMessage = null;
    notifyListeners();
    try {
      report =
          await _reportService.getReport(dateFrom: dateFrom, dateTo: dateTo);
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> exportCsv() async {
    await _export(format: 'csv');
  }

  Future<void> exportPdf() async {
    await _export(format: 'pdf');
  }

  Future<void> exportXlsx() async {
    await _export(format: 'xlsx');
  }

  Future<void> _export({required String format}) async {
    if (format == 'csv') {
      isExportingCsv = true;
    } else if (format == 'pdf') {
      isExportingPdf = true;
    } else {
      isExportingXlsx = true;
    }
    statusMessage = null;
    notifyListeners();

    try {
      final bytes = await _reportService.exportReport(
        type: 'date-wise-sales',
        format: format,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      final fileName =
          'date-wise-sales-${DateTime.now().toIso8601String().split('T').first}';
      if (format == 'csv') {
        await _downloadService.saveCsv(name: fileName, bytes: bytes);
      } else if (format == 'pdf') {
        await _downloadService.savePdf(name: fileName, bytes: bytes);
      } else {
        await _downloadService.saveXlsx(name: fileName, bytes: bytes);
      }
      statusMessage =
          'Date-wise sales ${format.toUpperCase()} saved successfully.';
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      isExportingCsv = false;
      isExportingPdf = false;
      isExportingXlsx = false;
      notifyListeners();
    }
  }
}
