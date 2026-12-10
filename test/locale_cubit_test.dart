import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/localization/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CacheHelper cacheHelper;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cacheHelper = CacheHelper();
    await cacheHelper.init();
  });

  test('defaults to device English locale when no saved preference exists', () async {
    final cubit = LocaleCubit(
      cacheHelper: cacheHelper,
      deviceLocalesProvider: () => const [Locale('en', 'US')],
    );

    cubit.loadSavedLocale();

    expect(cubit.state, const Locale('en'));
    expect(AppL10n.locale, const Locale('en'));
    expect(AppL10n.isArabic, isFalse);

    await cubit.close();
  });

  test('defaults to device Arabic locale when no saved preference exists', () async {
    final cubit = LocaleCubit(
      cacheHelper: cacheHelper,
      deviceLocalesProvider: () => const [Locale('ar', 'EG')],
    );

    cubit.loadSavedLocale();

    expect(cubit.state, const Locale('ar'));
    expect(AppL10n.locale, const Locale('ar'));
    expect(AppL10n.isArabic, isTrue);

    await cubit.close();
  });

  test('follows device locale changes until user manually selects a language', () async {
    var deviceLocales = const [Locale('en', 'US')];
    var callbackCalls = 0;

    final cubit = LocaleCubit(
      cacheHelper: cacheHelper,
      deviceLocalesProvider: () => deviceLocales,
      onLocaleChanged: () => callbackCalls++,
    );

    cubit.loadSavedLocale();
    expect(cubit.state, const Locale('en'));

    deviceLocales = const [Locale('ar', 'EG')];
    cubit.didChangeLocales(deviceLocales);
    expect(cubit.state, const Locale('ar'));
    expect(callbackCalls, 1);

    await cubit.setLocale(const Locale('en'));
    expect(cubit.state, const Locale('en'));
    expect(callbackCalls, 2);

    // System locale changes afterwards should NOT override user's saved choice.
    cubit.didChangeLocales(const [Locale('ar', 'EG')]);
    expect(cubit.state, const Locale('en'));
    expect(callbackCalls, 2);

    // Reloading respects user's saved choice over device locale.
    cubit.loadSavedLocale();
    expect(cubit.state, const Locale('en'));

    await cubit.close();
  });
}
