import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../routes/routes.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/constants.dart';

class SplashScaffold extends StatelessWidget {
  const SplashScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<DatabaseBloc, DatabaseState>(
      listener: (context, state) async {
        await Future.delayed(Duration(milliseconds: 750));
        if (state is DatabaseLoaded) {
          final locationPermission = await Permission.location.status;
          final notificationPermission = await Permission.notification.status;
          final preferences = await SharedPreferences.getInstance();

          final locationPromptDismissed =
              preferences.getBool('location_permission_prompt_dismissed') ??
              false;
          final notificationPromptDismissed =
              preferences.getBool('notification_permission_prompt_dismissed') ??
              false;

          if (!locationPermission.isGranted && !locationPromptDismissed) {
            Navigator.of(
              context,
            ).pushReplacementNamed(RouteGenerator.locationPermission);
          } else if (!notificationPermission.isGranted &&
              !notificationPromptDismissed) {
            Navigator.of(
              context,
            ).pushReplacementNamed(RouteGenerator.notificationPermission);
          } else {
            Navigator.of(
              context,
            ).pushReplacementNamed(RouteGenerator.tabScreen);
          }
        } else if (state is DatabaseFailed) {
          Navigator.of(
            context,
          ).pushReplacementNamed(RouteGenerator.databaseError);
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        // extendBodyBehindAppBar: true,
        // extendBody: true,
        // appBar: AppBar(
        //   // backgroundColor: Colors.black,
        //   backgroundColor: Colors.transparent,
        //   elevation: 0,
        //   toolbarHeight: 0,
        //   systemOverlayStyle: Theme.of(context).appBarTheme.systemOverlayStyle,
        // ),
        body: Center(
          child: ClipRRect(
            borderRadius: kAppIconBorderRadius,
            child: SvgPicture.asset(
              'assets/images/core/svg/splash.svg',
              height: double.infinity,
              fit: BoxFit.fill,
            ),
          ),
        ),
      ),
    );
  }
}
