import 'package:kltheguide/l10n/l10n.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:kltheguide/maps_page.dart';

/// A phone that counts who is following its location.
class _Phone extends GeolocatorPlatform {
  LocationPermission permission = LocationPermission.whileInUse;
  int prompts = 0;
  int started = 0;
  int following = 0;
  late StreamController<Position> _positions;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    prompts++;
    return permission;
  }

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) {
    _positions = StreamController(
      onListen: () {
        started++;
        following++;
      },
      onCancel: () => following--,
    );
    return _positions.stream;
  }

  void find() => _positions.add(Position(
      latitude: 3.15,
      longitude: 101.7,
      timestamp: DateTime(2026),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0));
}

void main() {
  late _Phone phone;
  late ValueNotifier<bool> showing;

  setUp(() {
    GeolocatorPlatform.instance = phone = _Phone();
    showing = ValueNotifier(true);
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Map tiles look for a cache folder.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) => Completer<Object?>().future);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        // As ShellPage does for its tabs.
        body: ValueListenableBuilder(
          valueListenable: showing,
          builder: (_, on, child) => TickerMode(enabled: on, child: child!),
          child: const MapsPage(),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
  }

  void appState(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  testWidgets('follows the location only while Maps is showing',
      (tester) async {
    await pump(tester);
    expect(phone.following, 1);
    phone.find();
    await tester.pump();

    showing.value = false;
    await tester.pump();
    expect(phone.following, 0);
    // The app coming back doesn't restart it under another tab.
    appState(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();
    expect(phone.following, 0);

    showing.value = true;
    await tester.pump();
    expect(phone.following, 1);
    expect(phone.started, 2);

    appState(tester, [AppLifecycleState.inactive]);
    expect(phone.following, 1); // Only a dialog or the notification shade.
    appState(tester, [AppLifecycleState.hidden]);
    expect(phone.following, 0);
    appState(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(phone.following, 1);
    expect(phone.started, 3);

    await tester.pumpWidget(const SizedBox());
    expect(phone.following, 0);
    expect(phone.prompts, 0);
  });

  testWidgets('left before the first position: stopped, then resumed',
      (tester) async {
    await pump(tester);
    showing.value = false;
    await tester.pump();
    expect(phone.following, 0);
    showing.value = true;
    await tester.pump();
    expect(phone.following, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('refused: coming back neither asks again nor starts',
      (tester) async {
    phone.permission = LocationPermission.denied;
    await pump(tester);
    showing.value = false;
    await tester.pump();
    showing.value = true;
    await tester.pump();
    expect(phone.prompts, 1);
    expect(phone.started, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
