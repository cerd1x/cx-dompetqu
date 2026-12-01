import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/infra/logger/app_logger.dart';
import 'package:dompetqu/infra/logger/log_level.dart';
import 'package:dompetqu/infra/logger/log_record.dart';
import 'package:dompetqu/features/reports/view/stores/reports_use_case_provider.dart';

part 'generated/reports_store.g.dart';

/// State untuk fitur reports / peninjauan log AppLogger.
class ReportsState {
  const ReportsState({
    this.searchQuery = '',
    this.filterLevel,
    this.maxRecords = 200,
    this.submitting = false,
    this.submitError,
    this.submitSuccess = false,
  });

  final String searchQuery;
  final LogLevel? filterLevel;
  final int maxRecords;
  final bool submitting;
  final String? submitError;
  final bool submitSuccess;

  ReportsState copyWith({
    String? searchQuery,
    LogLevel? filterLevel,
    bool clearFilterLevel = false,
    int? maxRecords,
    bool? submitting,
    String? submitError,
    bool? submitSuccess,
  }) => ReportsState(
    searchQuery: searchQuery ?? this.searchQuery,
    filterLevel: clearFilterLevel ? null : (filterLevel ?? this.filterLevel),
    maxRecords: maxRecords ?? this.maxRecords,
    submitting: submitting ?? this.submitting,
    submitError: submitError,
    submitSuccess: submitSuccess ?? this.submitSuccess,
  );
}

@Riverpod(keepAlive: true)
class ReportsStore extends _$ReportsStore {
  @override
  ReportsState build() {
    // Dengarkan perubahan pada AppLogger agar store selalu sinkron.
    AppLogger.instance.addListener(_onLoggerChanged);
    ref.onDispose(() {
      AppLogger.instance.removeListener(_onLoggerChanged);
    });
    return const ReportsState();
  }

  void _onLoggerChanged() {
    if (!ref.mounted) return;
    state = state.copyWith();
  }

  /// Daftar log terbaru yang sudah difilter sesuai state.
  List<LogRecord> get records => ref.read(reportsUseCaseProvider).filter(
    ref.read(reportsUseCaseProvider).latest(state.maxRecords),
    level: state.filterLevel,
    query: state.searchQuery,
  );

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Atur filter level log. Null = semua level.
  void setFilterLevel(LogLevel? level) {
    state = state.copyWith(filterLevel: level, clearFilterLevel: level == null);
  }

  void setMaxRecords(int max) {
    state = state.copyWith(maxRecords: max);
  }

  /// Simpan laporan (snapshot log) ke backend/database.
  Future<void> submitReport({required String message}) async {
    if (records.isEmpty) {
      state = state.copyWith(submitError: 'Belum ada log untuk dikirim.');
      return;
    }
    state = state.copyWith(
      submitting: true,
      submitError: null,
      submitSuccess: false,
    );
    final error = await ref
        .read(reportsUseCaseProvider)
        .submit(message: message, appVersion: '1.0.0+1');
    if (!ref.mounted) return;
    state = state.copyWith(
      submitting: false,
      submitSuccess: error == null,
      submitError: error,
    );
  }

  void clearLogs() {
    ref.read(reportsUseCaseProvider).clear();
  }
}
