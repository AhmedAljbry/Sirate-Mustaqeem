import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirat_e_mustaqeem/routes/routes.dart';
import 'package:sirat_e_mustaqeem/src/features/services/screen/services_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('service center filters the available services', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(414, 896),
        builder: (context, child) => const MaterialApp(home: ServicesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Quran'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tasbih');
    await tester.pumpAndSettle();

    expect(find.text('Tasbih'), findsOneWidget);
    expect(find.text('Qibla'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('service center restores locally saved favorites', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'service_center_favorites_v1': ['Tasbih'],
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(414, 896),
        builder: (context, child) => const MaterialApp(home: ServicesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Favorites'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('live TV can be opened from the expanded service catalog', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(414, 896),
        builder: (context, child) => MaterialApp(
          home: const ServicesScreen(),
          routes: {
            RouteGenerator.liveTv: (_) =>
                const Scaffold(body: Text('Live TV destination')),
          },
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'live tv');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Live TV'));
    await tester.pumpAndSettle();

    expect(find.text('Live TV destination'), findsOneWidget);
  });
}
