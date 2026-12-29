import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/core/widgets/language_reload.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => CurrentLanguage.code = 'en');

  group('ResponseCache keeps each language apart', () {
    const offline =
        Result<Object?>.error(ApiException(ApiErrorKind.network, 'offline'));
    late ResponseCache cache;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      CurrentLanguage.code = 'en';
      cache = ResponseCache();
    });

    Future<List<String?>> cacheFirst(
        FutureOr<Result<Object?>> Function() network) async {
      final values = await cache
          .cacheFirst<String>(
            key: 'k',
            maxAge: const Duration(hours: 1),
            fetch: () async => network(),
            parse: (json) => json as String,
          )
          .toList();
      await pumpEventQueue(); // let the save finish
      return [for (final v in values) v.valueOrNull];
    }

    test('cacheFirst', () async {
      await cacheFirst(() => const Result.ok('hello'));
      CurrentLanguage.code = 'fr';
      expect(await cacheFirst(() => offline), [null]);
      expect(await cacheFirst(() => const Result.ok('bonjour')), ['bonjour']);
      CurrentLanguage.code = 'en';
      expect(await cacheFirst(() => offline), ['hello']);
    });

    test('readThrough', () async {
      Future<String?> read(Result<String> network) async {
        final result = await cache.readThrough<String>(
          key: 'k',
          fetch: () async => network,
          encode: (v) => v,
          decode: (v) => v,
        );
        await pumpEventQueue();
        return result.valueOrNull;
      }

      const failed =
          Result<String>.error(ApiException(ApiErrorKind.network, 'offline'));
      await read(const Result.ok('hello'));
      CurrentLanguage.code = 'fr';
      expect(await read(failed), isNull);
      CurrentLanguage.code = 'en';
      expect(await read(failed), 'hello');
    });

    test('an answer that comes after a change is saved for its own language',
        () async {
      await cacheFirst(() {
        CurrentLanguage.code = 'fr'; // while the request is on its way
        return const Result.ok('hello');
      });
      expect(await cacheFirst(() => offline), [null]);
      CurrentLanguage.code = 'en';
      expect(await cacheFirst(() => offline), ['hello']);
    });
  });

  testWidgets('reloads a visible page at once, a covered one when shown again',
      (tester) async {
    final locale = ValueNotifier(const Locale('en'));
    final navigator = GlobalKey<NavigatorState>();
    var reloads = 0;
    await tester.pumpWidget(ValueListenableBuilder(
      valueListenable: locale,
      builder: (_, value, __) => MaterialApp(
        navigatorKey: navigator,
        locale: value,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LanguageReload(
            onChanged: () => reloads++, child: const Text('page')),
      ),
    ));
    expect(reloads, 0);

    locale.value = const Locale('ms');
    await tester.pumpAndSettle();
    expect(reloads, 1);

    unawaited(navigator.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('settings')))));
    await tester.pumpAndSettle();
    locale.value = const Locale('fr');
    await tester.pumpAndSettle();
    expect(reloads, 1);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(reloads, 2);
  });
}
