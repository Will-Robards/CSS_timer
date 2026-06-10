import '../entities/session_config.dart';
import '../entities/swimmer_test_result.dart';

abstract interface class SwimSessionRepository {
  Future<void> saveSessionConfig(SessionConfig config);
  Future<SessionConfig?> loadSessionConfig();
  
  Future<void> saveSwimmerNames(List<String> names);
  Future<List<String>> loadSwimmerNames();
  
  Future<void> clearAllSessionData();
}
