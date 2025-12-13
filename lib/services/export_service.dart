import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/activity_model.dart';
import '../utils/app_localizations.dart';

class ExportService {
  static Future<String> generateCSV(List<ActivityModel> logs) async {
    // 1. Request Permission (Android 10+ usually doesn't need explicit storage permission for app-specific files,
    // but good practice if saving to general Downloads folder if using older API levels or specific scopes)
    // For simplicity in Android 11+ Scoped Storage, we'll save to App Documents/External Files dir which needs no permission.

    // 2. Build CSV String
    final headers = [
      'Date',
      'Time',
      'Activity Type',
      'Input Name',
      'Quantity',
      'Unit',
      'Notes',
    ];

    StringBuffer csvBuffer = StringBuffer();
    csvBuffer.writeln(headers.join(','));

    for (var log in logs) {
      final date = DateTime.fromMillisecondsSinceEpoch(log.timestamp);
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final timeStr = DateFormat('HH:mm').format(date);

      final row = [
        dateStr,
        timeStr,
        _escape(log.activityType),
        _escape(log.inputName),
        log.quantity.toString(),
        log.unit,
        _escape(log.notes ?? ''),
      ];
      csvBuffer.writeln(row.join(','));
    }

    // 3. Save to File
    try {
      final directory = await getExternalStorageDirectory();
      // Use Downloads directory or generic external storage if available/preferred for user access
      // For widest compatibility without extra permissions logic in this snippet:
      // We will define path in simpler terms.
      // Note: On Android, getExternalStorageDirectory() returns /storage/emulated/0/Android/data/com.package/files/
      // Users can access this via File Manager.

      // Attempting to use a more visible path if usage allows, but sticking to safe path first.
      final path =
          directory?.path ?? (await getApplicationDocumentsDirectory()).path;

      final fileName =
          "DurianGAPLog_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv";
      final file = File('$path/$fileName');

      await file.writeAsString(csvBuffer.toString());

      return file.path;
    } catch (e) {
      throw Exception("Failed to save file: $e");
    }
  }

  static String _escape(String val) {
    if (val.contains(',') || val.contains('"') || val.contains('\n')) {
      return '"${val.replaceAll('"', '""')}"';
    }
    return val;
  }
}
