import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/util/bloc/database/database_bloc.dart';

Future<void> checkDatabaseAvailability(BuildContext context) async {
  BlocProvider.of<DatabaseBloc>(context).add(InitDatabase(context));
}
