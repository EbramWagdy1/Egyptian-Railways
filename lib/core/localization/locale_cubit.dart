import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocaleCubit extends Cubit<Locale> with WidgetsBindingObserver {
  LocaleCubit({
    required this.cacheHelper,
    this.onLocaleChanged,
    List<Locale> Function()? deviceLocalesProvider,
  }) : _deviceLocalesProvider = deviceLocalesProvider,
       super(resolveDeviceLocale(deviceLocalesProvider?.call())) {
    WidgetsBinding.instance.addObserver(this);
  }

  final CacheHelper cacheHelper;
  final VoidCallback? onLocaleChanged;
  final List<Locale> Function()? _deviceLocalesProvider;

  static const String _localeKey = 'app_locale';

  static Locale resolveDeviceLocale([List<Locale>? deviceLocales]) {
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final locales =
        deviceLocales ??
        (dispatcher.locales.isNotEmpty
            ? dispatcher.locales
            : <Locale>[dispatcher.locale]);
    final matched = basicLocaleListResolution(
      locales,
      AppLocalizations.supportedLocales,
    );
    return matched.languageCode == 'en'
        ? const Locale('en')
        : const Locale('ar');
  }

  void loadSavedLocale() {
    final savedCode = cacheHelper.getDataString(key: _localeKey);
    final Locale resolved;
    if (savedCode == 'en') {
      resolved = const Locale('en');
    } else if (savedCode == 'ar') {
      resolved = const Locale('ar');
    } else {
      resolved = resolveDeviceLocale(_deviceLocalesProvider?.call());
    }
    AppL10n.setLocale(resolved);
    if (!isClosed) {
      emit(resolved);
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final savedCode = cacheHelper.getDataString(key: _localeKey);
    if (savedCode == 'en' || savedCode == 'ar') return;
    final resolved = resolveDeviceLocale(
      locales ?? _deviceLocalesProvider?.call(),
    );
    if (resolved == state) return;
    AppL10n.setLocale(resolved);
    onLocaleChanged?.call();
    if (!isClosed) {
      emit(resolved);
    }
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = locale.languageCode == 'en'
        ? const Locale('en')
        : const Locale('ar');
    await cacheHelper.saveData(key: _localeKey, value: normalized.languageCode);
    if (normalized == state) return;
    AppL10n.setLocale(normalized);
    onLocaleChanged?.call();
    if (!isClosed) {
      emit(normalized);
    }
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}
