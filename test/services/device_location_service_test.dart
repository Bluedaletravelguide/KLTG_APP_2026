import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
// Comes with geolocator.
// ignore: depend_on_referenced_packages
import 'package:geolocator_android/geolocator_android.dart';
import 'package:kltheguide/data/services/device_location_service.dart';

/// The real Android plugin code over a fake phone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter.baseflow.com/geolocator_android');
  final calls = <MethodCall>[];

  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));

  test('stop cancels the phone\'s own location request', () async {
    GeolocatorPlatform.instance = GeolocatorAndroid();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) {
      calls.add(call);
      return call.method == 'getCurrentPosition'
          ? Completer<Object?>().future // The phone never finds a position.
          : Future.value();
    });
    final service = DeviceLocationService()..stop(); // Nothing to stop: fine.
    final reading = service.current();
    await pumpEventQueue();
    expect(calls.map((c) => c.method), ['getCurrentPosition']);

    service.stop();
    expect(await reading, isNull);
    expect(calls.map((c) => c.method),
        ['getCurrentPosition', 'cancelGetCurrentPosition']);
    expect((calls[1].arguments as Map)['requestId'],
        (calls[0].arguments as Map)['requestId']);
    service.stop();
    expect(calls, hasLength(2));
  });
}
