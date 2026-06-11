import 'package:flutter/material.dart';
import '../../domain/entities/swim_trial_type.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';
import '../../domain/usecases/process_lap_tap.dart';
import '../../domain/usecases/reorder_swimmers.dart';
import '../../data/contracts/result_exporter.dart';
import 'session_setup_screen.dart';
import 'athlete_squad_screen.dart';
import 'unified_timer_screen.dart';
import 'results_screen.dart';

class MainNavigationHub extends StatefulWidget {
  // Defining the required named domain usecase dependencies
  final ProcessLapTap processLapTap;
  final ReorderSwimmers reorderSwimmers;
  final ResultExporter csvExporter;
  final CalculateCSS calculateCSS;
  final FormatDuration formatDuration;

  const MainNavigationHub({
    super.key,
    required this.processLapTap,
    required this.reorderSwimmers,
    required this.csvExporter,
    required this.calculateCSS,
    required this.formatDuration,
  });

  @override
  State<MainNavigationHub> createState() => _MainNavigationHubState();
}

class _MainNavigationHubState extends State<MainNavigationHub> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CSS Group Timer'),
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          onTap: _onTabTapped,
          tabs: const [
            Tab(icon: Icon(Icons.pool), text: "Pool Setup"),
            Tab(icon: Icon(Icons.people), text: "Squad Roster"),
            Tab(icon: Icon(Icons.timer), text: "Long Swim"),
            Tab(icon: Icon(Icons.timer_10), text: "Short Swim"),
            Tab(icon: Icon(Icons.analytics), text: "Live Results"),
          ],
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _tabController.index = index;
          });
        },
        children: [
          const SessionSetupScreen(),
          const AthleteSquadScreen(), 
          UnifiedTimerScreen(
            trialType: SwimTrialType.long,
            processLapTap: widget.processLapTap,
            reorderSwimmers: widget.reorderSwimmers,
          ),
          UnifiedTimerScreen(
            trialType: SwimTrialType.short,
            processLapTap: widget.processLapTap,
            reorderSwimmers: widget.reorderSwimmers,
          ),
          ResultsScreen(
            exporter: widget.csvExporter,
            calculateCSS: widget.calculateCSS,
            formatter: widget.formatDuration,
          ),
        ],
      ),
    );
  }
}