import 'package:muslim_data_flutter/muslim_data_flutter.dart';
import 'package:material_ui/material_ui.dart';

Language azkarLanguageForLocale(Locale locale) =>
    locale.languageCode == 'ar' ? Language.ar : Language.en;
