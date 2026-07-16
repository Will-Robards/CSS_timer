import 'infrastructure/data_providers/user_data.dart';

class DataProcessor {
  // Function to calculate the average time
  static double calculateAverageTime(List<int> times) {
    if (times.isEmpty) return 0.0;
    int total = times.reduce((a, b) => a + b);
    return total / times.length;
  }

  // Function to find the fastest time
  static int findFastestTime(List<int> times) {
    if (times.isEmpty) return 0;
    return times.reduce((a, b) => a < b ? a : b);
  }

  // Function to find the slowest time
  static int findSlowestTime(List<int> times) {
    if (times.isEmpty) return 0;
    return times.reduce((a, b) => a > b ? a : b);
  }

  // Function to process user data and return a summary
  static Map<String, dynamic> processUserData(UserData userData) {
    List<int> times = userData.millisecondsList;
    return {
      'averageTime': calculateAverageTime(times),
      'fastestTime': findFastestTime(times),
      'slowestTime': findSlowestTime(times),
    };
  }
}
