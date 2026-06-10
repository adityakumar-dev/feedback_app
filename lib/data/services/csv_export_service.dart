import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../models/feedback_model.dart';
import '../repositories/feedback_repository.dart';

abstract class CsvExportService {
  /// Reads all feedback records and writes a CSV file to the Downloads folder.
  /// Returns the absolute path of the saved file on success.
  Future<String> exportFeedbackToCsv();
}

class CsvExportServiceImpl implements CsvExportService {
  final FeedbackRepository _repository;

  CsvExportServiceImpl(this._repository);

  @override
  Future<String> exportFeedbackToCsv() async {
    final List<FeedbackModel> records = await _repository.getAllFeedback();

    // Build CSV rows
    // Header matches the required format:
    // Device Owner | User Details | Bug/Issue | User Device | Description and Media Links
    final List<List<dynamic>> rows = [
      [
        'ID',
        'Name',
        'Email',
        'Phone',
        'Bug Description',
        'Media Path',
        'Submitted At',
      ],
      ...records.map(
        (f) => [
          f.id ?? '',
          f.name,
          f.email,
          f.phone,
          f.bugDescription,
          f.mediaPath,
          f.createdAt.toIso8601String(),
        ],
      ),
    ];

    final String csvString = const ListToCsvConverter().convert(rows);

    // Save to app's external storage (visible in Files app / Downloads)
    final Directory dir = await _getExportDirectory();
    final String timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .substring(0, 19);
    final File file = File('${dir.path}/feedback_export_$timestamp.csv');
    await file.writeAsString(csvString);

    return file.path;
  }

  Future<Directory> _getExportDirectory() async {
    if (Platform.isAndroid) {
      // Use the public Downloads folder on Android
      final Directory? downloads = await getDownloadsDirectory();
      if (downloads != null) return downloads;
      // Fallback: app documents directory
      return await getApplicationDocumentsDirectory();
    }
    // iOS: documents directory (accessible via Files app)
    return await getApplicationDocumentsDirectory();
  }
}
