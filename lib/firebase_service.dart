import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

Future<void> saveMessage() async {
  final preferences = SharedPreferencesAsync();

  await preferences.setString('lastMessage', DateTime.now().toIso8601String());
}

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await saveMessage();
}

Future<void> initializeFirebaseMessaging() async {
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

  FirebaseMessaging.onMessage.listen((message) async {
    await saveMessage();
  });
}

Future<String> getLastMessage() async {
  final preferences = SharedPreferencesAsync();
  final value = await preferences.getString('lastMessage');

  if (value == null) return '—';

  return DateTime.parse(value).toString().substring(0, 19);
}
