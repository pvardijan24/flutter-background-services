import 'package:material_ui/material_ui.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_service.dart';

import 'firebase_options.dart';

import 'dart:async';

import 'background_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeFirebaseMessaging();
  await initializeService();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Future<bool> Function()? statusChecker;

  const HomeScreen({super.key, this.statusChecker});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = FlutterBackgroundService();
  bool isRunning = false;
  int counter = 0;
  String lastExecution = '—';
  StreamSubscription? updateSubscription;
  StreamSubscription<String>? registrationSubscription;
  String lastMessage = '—';

  @override
  void initState() {
    super.initState();
    checkStatus();

    if (widget.statusChecker == null) {
      checkLastMessage();
      registerMessaging();
      updateSubscription = service.on('update').listen((event) {
        if (event == null || !mounted) return;

        final time = DateTime.parse(event['lastExecution']);

        setState(() {
          counter = event['counter'];
          lastExecution = time.toString().substring(11, 19);
        });
      });
    }
  }

  @override
  void dispose() {
    updateSubscription?.cancel();
    registrationSubscription?.cancel();
    super.dispose();
  }

  Future<bool> requestNotificationPermission() async {
    final notifications = FlutterLocalNotificationsPlugin();

    final android = notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<void> checkLastMessage() async {
    final message = await getLastMessage();

    if (!mounted) return;

    setState(() {
      lastMessage = message;
    });
  }

  Future<void> registerMessaging() async {
    final messaging = FirebaseMessaging.instance;

    registrationSubscription = messaging.onRegistered.listen((installationId) {
      debugPrint('Firebase Installation ID: $installationId');
    });

    await messaging.register();
  }

  Future<void> startService() async {
    final permissionGranted = await requestNotificationPermission();

    if (!mounted) return;

    if (!permissionGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Potrebno je dopustiti prikaz obavijesti.'),
        ),
      );
      return;
    }

    await service.startService();
    await checkStatus();
  }

  Future<void> checkStatus() async {
    final status = await (widget.statusChecker?.call() ?? service.isRunning());

    if (!mounted) return;

    setState(() {
      isRunning = status;
    });
  }

  Future<void> stopService() async {
    service.invoke('stopService');
    await Future.delayed(const Duration(seconds: 1));
    await checkStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pozadinski servisi'),
        backgroundColor: Colors.blue.shade100,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isRunning
                  ? 'Status: Servis je aktivan'
                  : 'Status: Servis nije aktivan',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            Text('Broj izvršavanja: $counter'),
            Text('Posljednje izvršavanje: $lastExecution'),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: isRunning ? null : startService,
              child: const Text('Pokreni servis'),
            ),
            ElevatedButton(
              onPressed: checkStatus,
              child: const Text('Provjeri status'),
            ),
            ElevatedButton(
              onPressed: isRunning ? stopService : null,
              child: const Text('Zaustavi servis'),
            ),
            const SizedBox(height: 30),
            const Text(
              'Firebase push notifikacije',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text('Posljednja poruka: $lastMessage'),
            ElevatedButton(
              onPressed: checkLastMessage,
              child: const Text('Provjeri poruke'),
            ),
          ],
        ),
      ),
    );
  }
}
