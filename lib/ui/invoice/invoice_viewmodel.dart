import 'package:stacked/stacked.dart';

import '../../app/app.locator.dart';
import '../../core/model/invoice_model.dart';
import '../../services/download_service.dart';
import '../../services/invoice_service.dart';

class InvoiceViewModel extends BaseViewModel {
  InvoiceViewModel() {
    loadInvoices();
  }

  final _invoiceService = locator<InvoiceService>();
  final _downloadService = locator<DownloadService>();

  List<InvoiceModel> invoices = [];
  InvoiceModel? selectedInvoice;
  String? statusMessage;
  bool isLoadingDetail = false;
  bool isDownloadingPdf = false;

  Future<void> loadInvoices() async {
    setBusy(true);
    notifyListeners();
    try {
      invoices = await _invoiceService.fetchInvoices();
      if (invoices.isNotEmpty) {
        await loadInvoiceDetail(invoices.first.id);
      }
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> loadInvoiceDetail(String id) async {
    isLoadingDetail = true;
    notifyListeners();
    try {
      selectedInvoice = await _invoiceService.fetchInvoiceById(id);
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> downloadSelectedInvoicePdf() async {
    final invoice = selectedInvoice;
    if (invoice == null) {
      statusMessage = 'Select an invoice first.';
      notifyListeners();
      return;
    }

    isDownloadingPdf = true;
    statusMessage = null;
    notifyListeners();

    try {
      final bytes = await _invoiceService.downloadInvoicePdf(invoice.id);
      await _downloadService.savePdf(name: invoice.invoiceNumber, bytes: bytes);
      statusMessage = 'Invoice PDF saved successfully.';
    } catch (error) {
      statusMessage = error.toString();
    } finally {
      isDownloadingPdf = false;
      notifyListeners();
    }
  }
}
