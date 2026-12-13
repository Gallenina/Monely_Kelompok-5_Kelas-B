import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:file_saver/file_saver.dart';

class CsvExportService {
  // FORMAT DATA CSV
  static String escapeCsv(Object? value) {
    if (value == null) return '""';

    if (value is num) {
      return value.toString();
    }

    String text = value.toString();

    // Mencegah teks dijalankan sebagai formula Excel
    if (RegExp(r'^\s*[=+\-@]').hasMatch(text) ||
        text.startsWith('\t') ||
        text.startsWith('\r')) {
      text = "'$text";
    }

    // Menangani tanda kutip, koma, dan baris baru
    text = text.replaceAll('"', '""');

    return '"$text"';
  }

  // EXPORT FILE CSV
  static Future<bool> exportTransactions({
    required String fileName,
    required List<List<Object?>> rows,
  }) async {
    final csvContent = rows
        .map((row) {
          return row.map(escapeCsv).join(';');
        })
        .join('\r\n');

    // UTF-8 BOM agar karakter terbaca di Excel
    final bytes = Uint8List.fromList(utf8.encode('\uFEFF$csvContent'));

    if (kIsWeb) {
      // DOWNLOAD MELALUI BROWSER
      await FileSaver.instance.saveFile(
        name: fileName,
        bytes: bytes,
        fileExtension: 'csv',
        mimeType: MimeType.csv,
      );

      return true;
    } else {
      // PILIH LOKASI PENYIMPANAN
      final result = await FileSaver.instance.saveAs(
        name: fileName,
        bytes: bytes,
        fileExtension: 'csv',
        mimeType: MimeType.csv,
      );

      return result != null && result.isNotEmpty;
    }
  }
}
