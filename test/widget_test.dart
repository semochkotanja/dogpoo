import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dogpoo/main.dart';
import 'package:dogpoo/game/game_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App loads main menu smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final gameState = GameState();
    await gameState.init();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: gameState,
        child: const MainApp(),
      ),
    );
    await tester.pump();

    expect(find.text('ХВОСТАТА'), findsOneWidget);
    expect(find.text('ПОГОНЯ'), findsOneWidget);
    expect(find.text('ГРАТИ'), findsOneWidget);
    expect(find.text('КАСТОМІЗУВАТИ'), findsOneWidget);
    expect(find.text('МАГАЗИН'), findsOneWidget);
  });
}
