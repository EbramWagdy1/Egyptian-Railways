import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({
    required this.cacheHelper,
    this.onLocaleChanged,
  }) : super(const Locale('ar'));

  final CacheHelper cacheHelper;
  final VoidCallback? onLocaleChanged;

  static const String _localeKey = 'app_locale';

  void loadSavedLocale() {
    final savedCode = cacheHelper.getDataString(key: _localeKey);
    final resolved =
        savedCode == 'en' ? const Locale('en') : const Locale('ar');
    AppL10n.setLocale(resolved);
    if (!isClosed) {
      emit(resolved);
    }
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = locale.languageCode == 'en'
        ? const Locale('en')
        : const Locale('ar');
    if (normalized == state) return;
    await cacheHelper.saveData(key: _localeKey, value: normalized.languageCode);
    AppL10n.setLocale(normalized);
    onLocaleChanged?.call();
    if (!isClosed) {
      emit(normalized);
    }
  }
}
