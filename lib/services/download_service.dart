import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

class DownloadService {
  Future<void> savePdf({
    required String name,
    required List<int> bytes,
  }) async {
    await FileSaver.instance.saveFile(
      name: name,
      bytes: Uint8List.fromList(bytes),
      ext: 'pdf',
      mimeType: MimeType.pdf,
    );
  }

  Future<void> saveCsv({
    required String name,
    required List<int> bytes,
  }) async {
    await FileSaver.instance.saveFile(
      name: name,
      bytes: Uint8List.fromList(bytes),
      ext: 'csv',
      mimeType: MimeType.csv,
    );
  }

  Future<void> saveJson({
    required String name,
    required List<int> bytes,
  }) async {
    await FileSaver.instance.saveFile(
      name: name,
      bytes: Uint8List.fromList(bytes),
      ext: 'json',
      mimeType: MimeType.json,
    );
  }

  Future<void> saveXlsx({
    required String name,
    required List<int> bytes,
  }) async {
    await FileSaver.instance.saveFile(
      name: name,
      bytes: Uint8List.fromList(bytes),
      ext: 'xlsx',
      mimeType: MimeType.microsoftExcel,
    );
  }
}
