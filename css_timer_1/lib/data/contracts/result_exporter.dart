import 'package:css_timer_1/domain/entities/swimmer_test_result.dart';

abstract interface class ResultExporter {
  Future<String?> exportToDefaultDownloads({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });

  Future<String?> exportToSelectedDirectory({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });

  Future<void> shareViaEmail({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });
}