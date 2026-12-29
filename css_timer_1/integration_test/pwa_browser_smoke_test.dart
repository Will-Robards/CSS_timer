import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:css_timer_1/infrastructure/data_providers/user_data.dart';
import 'package:css_timer_1/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('web app restores browser storage and renders the session', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();

    final savedSession = UserData(swimmerNames: []);
    savedSession.saveData(['PWA swimmer'], 1);
    savedSession.updatePoolLength(50);
    savedSession.distanceToSwimLong = 800;
    await savedSession.persistSession();

    final restoredSession = UserData(swimmerNames: []);
    await restoredSession.restoreSession();

    expect(restoredSession.swimmerNames, ['PWA swimmer']);
    expect(restoredSession.poolLength, 50);
    expect(restoredSession.distanceToSwimLong, 800);

    await tester.pumpWidget(MyApp(userData: restoredSession));
    await tester.pumpAndSettle();
    expect(find.text('800m'), findsWidgets);
  });
}
