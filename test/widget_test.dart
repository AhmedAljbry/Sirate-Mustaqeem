import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_e_mustaqeem/src/core/util/bloc/database/database_bloc.dart';
import 'package:sirat_e_mustaqeem/src/features/splash/widget/splash_scaffold.dart';

void main() {
  testWidgets('splash scaffold displays the branded artwork', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(414, 896),
        builder: (context, child) => BlocProvider(
          create: (_) => DatabaseBloc(),
          child: const MaterialApp(home: SplashScaffold()),
        ),
      ),
    );

    expect(find.byType(SvgPicture), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
