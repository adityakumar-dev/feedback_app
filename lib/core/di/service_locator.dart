import 'package:get_it/get_it.dart';
import '../../data/database/database_helper.dart';
import '../../data/repositories/feedback_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/biometric_service.dart';
import '../../data/services/csv_export_service.dart';
import '../../presentations/bloc/feedback_bloc/feedback_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // ── Database ────────────────────────────────────────────────────────────────
  sl.registerSingleton<DatabaseHelper>(DatabaseHelper.instance);

  // ── Repository ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(sl<DatabaseHelper>()),
  );

  // ── Services ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthService>(() => AuthServiceImpl());

  sl.registerLazySingleton<BiometricService>(() => BiometricServiceImpl());

  sl.registerLazySingleton<CsvExportService>(
    () => CsvExportServiceImpl(sl<FeedbackRepository>()),
  );

  // ── BLoCs ────────────────────────────────────────────────────────────────────
  // FeedbackBloc is registered as a factory so each screen gets a fresh instance.
  sl.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(
      biometricService: sl<BiometricService>(),
      csvExportService: sl<CsvExportService>(),
    ),
  );
}
