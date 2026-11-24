import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../notification/notification_service.dart';

class LanguageCubit extends HydratedCubit<Locale> {
  LanguageCubit() : super(_systemLocale());

  static Locale _systemLocale() {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    return locale.languageCode == 'ar'
        ? const Locale('ar')
        : const Locale('en');
  }

  void setLanguage(Locale locale) {
    if (locale.languageCode == 'ar' || locale.languageCode == 'en') {
      emit(Locale(locale.languageCode));
      unawaited(
        NotificationService().setPreferredLanguage(locale.languageCode),
      );
    }
  }

  @override
  Locale? fromJson(Map<String, dynamic> json) {
    final languageCode = json['languageCode'];
    if (languageCode == 'ar' || languageCode == 'en') {
      return Locale(languageCode as String);
    }
    return null;
  }

  @override
  Map<String, dynamic>? toJson(Locale state) => {
    'languageCode': state.languageCode,
  };
}
