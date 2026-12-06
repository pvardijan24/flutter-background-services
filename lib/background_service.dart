import 'package:flutter_background_service/flutter_background_service.dart';

import 'dart:async';

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      autoStartOnBoot: false,
      isForegroundMode: true,
      foregroundServiceTypes: [AndroidForegroundType.specialUse],
      initialNotificationTitle: 'Pozadinski servis',
      initialNotificationContent: 'Servis je aktivan',
    ),
    iosConfiguration: IosConfiguration(autoStart: false),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  int counter = 0;

  final timer = Timer.periodic(const Duration(seconds: 5), (timer) {
    counter++;

    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: 'Pozadinski servis',
        content: 'Broj izvršavanja: $counter',
      );
    }

    service.invoke('update', {
      'counter': counter,
      'lastExecution': DateTime.now().toIso8601String(),
    });
  });
  service.on('stopService').listen((event) {
    timer.cancel();
    service.stopSelf();
  });
}
