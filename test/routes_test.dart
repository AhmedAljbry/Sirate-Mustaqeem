import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/routes/routes.dart';

void main() {
  testWidgets('unknown route names show a home recovery action', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: const SizedBox.shrink(),
        onGenerateRoute: RouteGenerator.generateRoute,
      ),
    );
    await tester.pumpAndSettle();
    navigatorKey.currentState!.pushNamed('/unknown-feature');
    await tester.pumpAndSettle();

    expect(find.text('Route not found'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Route not found'), findsNothing);
  });
}
