import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/services/biometric_service.dart';
import '../../../data/services/csv_export_service.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final BiometricService _biometricService;
  final CsvExportService _csvExportService;

  FeedbackBloc({
    required BiometricService biometricService,
    required CsvExportService csvExportService,
  })  : _biometricService = biometricService,
        _csvExportService = csvExportService,
        super(const FeedbackInitial()) {
    on<ExportCsvRequested>(_onExportCsvRequested);
    on<FeedbackEventReset>(_onReset);
  }

  Future<void> _onExportCsvRequested(
    ExportCsvRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    emit(const FeedbackExporting());

    try {
      // Step 1: Biometric / device credential gate
      final authenticated = await _biometricService.authenticate(
        reason: 'Verify your identity to export feedback data as CSV',
      );

      if (!authenticated) {
        emit(const FeedbackAuthDenied());
        return;
      }

      // Step 2: Generate and save the CSV
      final filePath = await _csvExportService.exportFeedbackToCsv();
      emit(FeedbackExportSuccess(filePath));
    } catch (e) {
      emit(FeedbackExportFailure('Export failed: $e'));
    }
  }

  void _onReset(FeedbackEventReset event, Emitter<FeedbackState> emit) {
    emit(const FeedbackInitial());
  }
}
