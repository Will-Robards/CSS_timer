import '../../domain/entities/swimmer_test_result.dart';

abstract interface class ResultExporter {
  Future<String> export({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  });
}
