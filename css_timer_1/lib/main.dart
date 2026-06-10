import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Transient Data Infrastructure Layer State Storage
import 'models/user_data.dart';

// Domain Layer Entities and Use Cases
import 'domain/entities/swim_trial_type.dart';
import 'domain/usecases/calculate_css.dart';
import 'domain/usecases/format_duration.dart';
import 'domain/usecases/process_lap_tap.dart';
import 'domain/usecases/reorder_swimmers.dart';

// Data Infrastructure Layer Adapters
import 'data/repositories/advanced_csv_exporter.dart';

// Presentation Layer Dumb Views
import 'presentation/screens/session_setup_screen.dart';
import 'presentation/screens/athlete_squad_screen.dart';
import 'presentation/screens/unified_timer_screen.dart';
import 'presentation/screens/results_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Singletons initialized at the outermost boundary to fulfill the Dependency Inversion Principle
    const formatDuration = FormatDuration();
    const calculateCSS = CalculateCSS();
    const processLapTap = ProcessLapTap();
    const reorderSwimmers = ReorderSwimmers();
    const csvExporter = AdvancedCsvExporter(
      formatter: formatDuration,
      calculateCSS: calculateCSS,
    );

    return ChangeNotifierProvider(
      create: (context) => UserData(swimmerNames: []),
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
        
        // Define the explicit linear entry initialization point
        initialRoute: '/',
        
        // The Polymorphic Composition Routing Table
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (context) => const SessionSetupScreen(),
              );
              
            case '/user_details':
              return MaterialPageRoute(
                builder: (context) => const AthleteSquadScreen(),
              );
              
            case '/unified_timer':
              // Securely extract the execution protocol parameter passed from the squad view dialog
              final trialType = settings.arguments as SwimTrialType;
              return MaterialPageRoute(
                builder: (context) => UnifiedTimerScreen(
                  trialType: trialType,
                  processLapTap: processLapTap,
                  reorderSwimmers: reorderSwimmers,
                ),
              );
              
            case '/results':
              return MaterialPageRoute(
                builder: (context) => const ResultsScreen(
                  exporter: csvExporter,
                  calculateCSS: calculateCSS,
                  formatter: formatDuration,
                ),
              );
              
            default:
              return MaterialPageRoute(
                builder: (context) => const Scaffold(
                  body: Center(child: Text('Routing Path Invariant Violation')),
                ),
              );
          }
        },
      ),
    );
  }
}
