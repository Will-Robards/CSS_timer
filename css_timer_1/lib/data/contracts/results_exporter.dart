import '../../domain/entities/swimmer_test_result.dart';

abstract interface class ResultExporter {
  /// Converts results to CSV and saves to the platform's default public Downloads directory.
  Future<String> exportToDefaultDownloads({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });

  /// Opens a native directory picker, allowing the user to select a folder, then saves the CSV.
  /// Returns the path string if saved, or null if the user cancelled.
  Future<String?> exportToSelectedDirectory({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });

  /// Invokes the native platform OS share sheet to email or transfer the CSV file directly.
  Future<void> shareViaEmail({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });
}
