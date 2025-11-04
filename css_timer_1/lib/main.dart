import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/user_data.dart';
import 'screens/pool_details.dart';
import 'screens/user_details.dart';
import 'screens/timer_long.dart';
import 'screens/results.dart'; // Add this import
import 'screens/timer_short.dart'; // Add this import

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => UserData(swimmerNames: []),
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        ),
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        children: const <Widget>[
          PoolDetails(title: 'CSS Timer - Pool Details'),
          UserDetails(),
          TimerScreen(),
          TimerShortScreen(),
          ResultsScreen(), // ResultsScreen is a child of PageView
        ],
      ),
    );
  }
}
