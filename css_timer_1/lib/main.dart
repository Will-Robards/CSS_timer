import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Transient Data Infrastructure Layer State Storage
import 'infrastructure/data_providers/user_data.dart';

// Domain Layer Entities and Use Cases
import 'domain/entities/swim_trial_type.dart';
import 'domain/usecases/calculate_css.dart';
import 'domain/usecases/format_duration.dart';
import 'domain/usecases/process_lap_tap.dart';
import 'domain/usecases/reorder_swimmers.dart';

// Data Infrastructure Layer Adapters
import 'data/repositories/advanced_csv_exporter.dart';

// Presentation Layer Container & Component Screens
import 'presentation/screens/main_navigation_hub.dart';
import 'presentation/screens/athlete_squad_screen.dart';
import 'presentation/screens/unified_timer_screen.dart';
import 'presentation/screens/results_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final userData = UserData(swimmerNames: []);
  await userData.restoreSession();
  runApp(MyApp(userData: userData));
}

class MyApp extends StatelessWidget {
  final UserData? userData;

  const MyApp({super.key, this.userData});

  @override
  Widget build(BuildContext context) {
    // Singletons initialized at the outermost boundary to fulfill the Dependency Inversion Principle
    const formatDuration = FormatDuration();
    const calculateCSS = CalculateCSS();
    const processLapTap = ProcessLapTap();
    const reorderSwimmers = ReorderSwimmers();
    final csvExporter = AdvancedCsvExporter(
      formatter: formatDuration,
      calculateCSS: calculateCSS,
    );

    return ChangeNotifierProvider(
      create: (context) => userData ?? UserData(swimmerNames: []),
      child: MaterialApp(
        title: 'Critical Swim Speed Timer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            primary: Colors.blue.shade700,
          ),
        ),

        // Define the explicit entry initialization point
        initialRoute: '/',

        // The Polymorphic Composition Routing Table
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder:
                    (routeContext) => MainNavigationHub(
                      processLapTap: processLapTap,
                      reorderSwimmers: reorderSwimmers,
                      csvExporter: csvExporter,
                      calculateCSS: calculateCSS,
                      formatDuration: formatDuration,
                    ),
              );

            case '/user_details':
              return MaterialPageRoute(
                builder: (context) => const AthleteSquadScreen(),
              );

            case '/unified_timer':
              final trialType = settings.arguments as SwimTrialType;
              return MaterialPageRoute(
                builder:
                    (context) => UnifiedTimerScreen(
                      trialType: trialType,
                      processLapTap: processLapTap,
                      reorderSwimmers: reorderSwimmers,
                    ),
              );

            case '/results':
              return MaterialPageRoute(
                builder:
                    (context) => ResultsScreen(
                      exporter: csvExporter,
                      calculateCSS: calculateCSS,
                      formatter: formatDuration,
                    ),
              );

            default:
              return MaterialPageRoute(
                builder:
                    (context) => const Scaffold(
                      body: Center(
                        child: Text('Routing Path Invariant Violation'),
                      ),
                    ),
              );
          }
        },
      ),
    );
  }
}
