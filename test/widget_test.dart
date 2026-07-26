import 'package:flutter_test/flutter_test.dart';

import 'package:mi_app/main.dart';
import 'package:mi_app/features/home/widgets/home_background.dart';
import 'package:mi_app/features/home/widgets/home_menu.dart';
import 'package:mi_app/features/home/widgets/home_title.dart';

void main() {
  testWidgets('SandboxScreen renders the home background layers', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Sandbox'), findsOneWidget);
    expect(find.byType(SkyLayer), findsOneWidget);
    expect(find.byType(CelestialBody), findsOneWidget);
    expect(find.byType(FogLayer), findsOneWidget);
    expect(find.byType(RuinsSkylineLayer), findsOneWidget);
    expect(find.byType(WastelandLayer), findsOneWidget);
    expect(find.byType(DeadTreesLayer), findsOneWidget);
    expect(find.byType(GraveyardGroundLayer), findsOneWidget);
    expect(find.byType(HomeTitle), findsOneWidget);
    expect(find.text('JUEGO TRADUCTOR'), findsOneWidget);
    expect(find.byType(HomeMenu), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('tapping SETTINGS navigates to SettingsScreen', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();

    expect(find.text('No settings yet'), findsOneWidget);
  });
}
