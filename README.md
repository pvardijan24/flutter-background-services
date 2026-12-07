
# Implementacija pozadinskih servisa u Flutteru

## 1. Uvod

Pozadinski servisi omogućuju izvršavanje određenih zadataka bez potrebe za stalnom interakcijom korisnika s aplikacijom. Koriste se u aplikacijama za reprodukciju glazbe, praćenje lokacije, sinkronizaciju podataka i primanje obavijesti.

U ovom tutorialu prikazat će se implementacija pozadinskih servisa u Flutteru na primjeru jednostavne Android aplikacije.

## 2. Cilj projekta

Cilj projekta je izraditi aplikaciju koja omogućuje:

- Pokretanje pozadinskog servisa
- Provjeru statusa servisa
- Zaustavljanje servisa
- Izvršavanje zadataka u pozadini
- Prikaz sistemskih notifikacija
- Upravljanje korisničkim dopuštenjima
- Primanje i obradu push notifikacija pomoću Firebasea

## 3. Korištene tehnologije

- Flutter 3.50.2
- Dart 3.14.2
- Visual Studio Code
- Android Studio
- Android emulator
- Git i GitHub


## 4. Priprema razvojnog okruženja

Prije početka izrade aplikacije potrebno je instalirati Flutter SDK, Visual Studio Code i Android Studio.

U Visual Studio Codeu potrebno je otvoriti karticu Extensions te instalirati ekstenzije Flutter i Dart.

### 4.1. Kreiranje Flutter projekta

Za kreiranje novog Flutter projekta potrebno je:

1. Otvoriti Visual Studio Code.
2. Pritisnuti kombinaciju tipki Ctrl + Shift + P.
3. Odabrati opciju Flutter: New Project.
4. Odabrati Application kao vrstu projekta.
5. Odabrati mapu u kojoj će se projekt nalaziti.
6. Unijeti naziv projekta background_service_demo.

Nakon kreiranja projekta Visual Studio Code automatski će otvoriti njegovu strukturu.

### 4.2. Postavljanje Android emulatora

Za testiranje aplikacije koristit će se Android emulator.

1. Otvoriti Android Studio.
2. Otvoriti Device Manager.
3. Odabrati opciju za kreiranje novog virtualnog uređaja.
4. Odabrati uređaj Pixel 7a.
5. Odabrati odgovarajuću verziju Android operacijskog sustava.
6. Završiti kreiranje virtualnog uređaja.
7. Pokrenuti emulator.

### 4.3. Pokretanje aplikacije

Nakon pokretanja emulatora potrebno je vratiti se u Visual Studio Code.

U donjem desnom kutu potrebno je odabrati pokrenuti Android emulator kao ciljni uređaj.

Aplikacija se pokreće odabirom opcije Run > Start Debugging ili pritiskom tipke F5.

Nakon završetka izgradnje projekta na emulatoru će se prikazati početna Flutter aplikacija.

## 5. Izrada korisničkog sučelja

Unutar datoteke `lib/main.dart` izrađeno je jednostavno korisničko sučelje za upravljanje pozadinskim servisom.

Na zaslonu se prikazuje status servisa, broj izvršavanja i vrijeme posljednjeg izvršavanja. Dodana su tri gumba za pokretanje, provjeru statusa i zaustavljanje servisa.

Gumbi su za sada onemogućeni jer pozadinski servis još nije implementiran.

[Programski kod aplikacije](lib/main.dart)


## 6. Konfiguracija pozadinskog servisa

Za implementaciju pozadinskog servisa koristi se paket `flutter_background_service` koji je potrebno dodati u datoteku `pubspec.yaml`.

### 6.1. Konfiguracija servisa

Unutar mape `lib` kreirana je datoteka `background_service.dart`.

```dart
import 'package:flutter_background_service/flutter_background_service.dart';

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      autoStartOnBoot: false,
      isForegroundMode: true,
      foregroundServiceTypes: [
        AndroidForegroundType.specialUse,
      ],
      initialNotificationTitle: 'Pozadinski servis',
      initialNotificationContent: 'Servis je aktivan',
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
    ),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  service.on('stopService').listen((event) {
    service.stopSelf();
  });
}
```

Funkcija `initializeService()` konfigurira servis, dok se `onStart()` izvršava prilikom njegovog pokretanja. Automatsko pokretanje je isključeno jer korisnik sam upravlja servisom.

### 6.2. Android konfiguracija

U datoteku `android/app/src/main/AndroidManifest.xml` potrebno je dodati dopuštenja:

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

Unutar oznake `manifest` potrebno je dodati:

```xml
xmlns:tools="http://schemas.android.com/tools"
```

Unutar oznake `application` potrebno je definirati servis:

```xml
<service
    android:name="id.flutter.flutter_background_service.BackgroundService"
    android:foregroundServiceType="specialUse"
    android:exported="false"
    tools:replace="android:exported">
    <property
        android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
        android:value="Educational background service demonstration" />
</service>
```

Za demonstracijski primjer koristi se vrsta servisa `specialUse`. Svojstvo `tools:replace` dodano je zbog konflikta sa zadanom konfiguracijom paketa.

### 6.3. Inicijalizacija servisa

U datoteci `main.dart` potrebno je dodati import:

```dart
import 'background_service.dart';
```

Zatim je potrebno izmijeniti funkciju `main`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeService();
  runApp(const MyApp());
}
```

Servis se na ovaj način konfigurira prije prikazivanja korisničkog sučelja. Nakon izmjena potrebno je ponovno pokrenuti aplikaciju.

## 7. Upravljanje pozadinskim servisom

Za dinamičko ažuriranje statusa servisa klasa `HomeScreen` promijenjena je iz `StatelessWidget` u `StatefulWidget`.

Dodane su tri funkcije za upravljanje servisom:

```dart
Future<void> startService() async {
  await service.startService();
  await checkStatus();
}

Future<void> checkStatus() async {
  final status = await (
    widget.statusChecker?.call() ?? service.isRunning()
  );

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
```

Funkcije su povezane s odgovarajućim gumbima pomoću svojstva `onPressed`.

Status servisa provjerava se i prilikom otvaranja zaslona pomoću metode `initState()`.


## 8. Implementacija pozadinskog brojača

U datoteci `background_service.dart` unutar funkcije `onStart()` dodan je brojač koji se povećava svakih pet sekundi.

```dart
int counter = 0;

final timer = Timer.periodic(
  const Duration(seconds: 5),
  (timer) {
    counter++;

    service.invoke('update', {
      'counter': counter,
      'lastExecution': DateTime.now().toIso8601String(),
    });
  },
);
```

Metoda `Timer.periodic()` omogućuje periodičko izvršavanje zadatka, dok `service.invoke()` šalje podatke korisničkom sučelju.

U datoteci `main.dart` dodano je primanje podataka pomoću metode `service.on('update').listen()`. Primljeni podaci prikazuju se na zaslonu pomoću metode `setState()`.

Prilikom zaustavljanja servisa potrebno je zaustaviti i brojač pomoću metode `timer.cancel()`.

Nakon pokretanja servisa u aplikaciji se prikazuje broj izvršavanja pozadinskog zadatka i vrijeme posljednjeg izvršavanja.

<img src="screenshots/active-service.png" width="300">

*Slika 1. Prikaz aplikacije tijekom rada pozadinskog servisa*

## 9. Sistemske notifikacije i korisnička dopuštenja

Za traženje dopuštenja za prikaz notifikacija dodan je paket `flutter_local_notifications`.

### 9.1. Gradle konfiguracija

U datoteci `android/app/build.gradle.kts` potrebno je postaviti:

```kotlin
compileSdk = 37
```

Unutar bloka `compileOptions` potrebno je dodati:

```kotlin
isCoreLibraryDesugaringEnabled = true
```

Također je potrebno dodati ovisnost:

```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
```

### 9.2. Korisničko dopuštenje

U datoteci `main.dart` dodana je funkcija za traženje dopuštenja:

```dart
Future<bool> requestNotificationPermission() async {
  final notifications = FlutterLocalNotificationsPlugin();

  final android = notifications
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  return await android?.requestNotificationsPermission() ?? false;
}
```

U ovoj aplikaciji servis se pokreće samo ako korisnik dopusti prikaz notifikacija.

### 9.3. Ažuriranje notifikacije

Unutar brojača u datoteci `background_service.dart` dodan je sljedeći kod:

```dart
if (service is AndroidServiceInstance) {
  service.setForegroundNotificationInfo(
    title: 'Pozadinski servis',
    content: 'Broj izvršavanja: $counter',
  );
}
```

Notifikacija se ažurira svakih pet sekundi i prikazuje trenutni broj izvršavanja.

Nakon izlaska iz aplikacije korisnik može pratiti rad pozadinskog servisa putem sistemske obavijesti. Sadržaj obavijesti ažurira se tijekom izvršavanja pozadinskog zadatka.

<img src="screenshots/service-notification.png" width="300">

*Slika 2. Sistemska obavijest aktivnog pozadinskog servisa*

## 10. Konfiguracija Firebasea

Za primanje push notifikacija koristi se Firebase Cloud Messaging (FCM).

### 10.1. Kreiranje Firebase projekta

U Firebase Console potrebno je kreirati novi projekt.

U Flutter projekt potrebno je dodati pakete:

- `firebase_core`
- `firebase_messaging`

### 10.2. Povezivanje aplikacije

Za povezivanje aplikacije potrebno je instalirati Firebase CLI i FlutterFire CLI.

Prilikom konfiguracije odabire se kreirani Firebase projekt i Android platforma.

Nakon uspješne konfiguracije automatski se generira datoteka `lib/firebase_options.dart`.

### 10.3. Inicijalizacija Firebasea

U datoteku `main.dart` potrebno je dodati importe:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
```

Unutar funkcije `main()` potrebno je inicijalizirati Firebase prije pokretanja aplikacije:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

## 11. Implementacija Firebase push notifikacija i obrade poruka u pozadini

Nakon povezivanja aplikacije s Firebaseom potrebno je implementirati primanje push notifikacija i obradu primljenih poruka.

### 11.1. Dodavanje potrebnog paketa

U datoteku `pubspec.yaml` dodaje se paket `shared_preferences`, koji omogućuje lokalno spremanje podataka. U ovom projektu koristi se za spremanje vremena primitka posljednje Firebase poruke.

### 11.2. Obrada Firebase poruka

Unutar mape `lib` kreira se datoteka `firebase_service.dart` u kojoj se implementiraju sljedeće funkcije:

- **`saveMessage()`** – sprema datum i vrijeme primitka poruke.
- **`firebaseBackgroundHandler()`** – obrađuje poruke primljene u pozadini.
- **`initializeFirebaseMessaging()`** – konfigurira obradu Firebase poruka.
- **`getLastMessage()`** – dohvaća spremljeno vrijeme posljednje poruke.

Za spremanje podataka koristi se `SharedPreferencesAsync`, koji omogućuje dohvaćanje aktualnih podataka spremljenih iz pozadinskog procesa.

### 11.3. Registracija uređaja

U datoteku `AndroidManifest.xml`, unutar elementa `application`, dodaje se sljedeća konfiguracija:

```xml
<meta-data
    android:name="firebase_messaging_installation_id_enabled"
    android:value="true" />
```

U datoteci `main.dart` implementira se funkcija `registerMessaging()`:

```dart
Future<void> registerMessaging() async {
  final messaging = FirebaseMessaging.instance;

  registrationSubscription = messaging.onRegistered.listen((installationId) {
    debugPrint('Firebase Installation ID: $installationId');
  });

  await messaging.register();
}
```

**Firebase Installation ID (FID)** omogućuje identifikaciju instalacije aplikacije i slanje testnih poruka određenom uređaju.

### 11.4. Prilagodba korisničkog sučelja

Korisničko sučelje proširuje se prikazom datuma i vremena posljednje primljene poruke te gumbom **Provjeri poruke**.

Pritiskom na gumb dohvaćaju se lokalno spremljeni podaci i prikazuju na zaslonu aplikacije.

### 11.5. Slanje testne push notifikacije

U Firebase Consoleu potrebno je unijeti naslov i sadržaj notifikacije te odabrati opciju Send test message.

<img src="screenshots/firebase-console.png" width="800">

*Slika 3. Kreiranje testne Firebase notifikacije*

Postupak slanja testne notifikacije:

1. Otvoriti **Firebase Console** i odabrati kreirani projekt.
2. Otvoriti odjeljak **Messaging**.
3. Odabrati **Firebase Notification messages**.
4. Unijeti naslov i sadržaj notifikacije.
5. Odabrati **Send test message**.
6. Unijeti Firebase Installation ID testnog uređaja.
7. Prebaciti aplikaciju u pozadinu.
8. Pritisnuti **Test**.

Nakon slanja poruke na uređaju se prikazuje sistemska obavijest. Otvaranjem aplikacije i pritiskom na gumb **Provjeri poruke** moguće je provjeriti spremljeno vrijeme primitka poruke.

Na ovaj način demonstrira se primanje Firebase push notifikacija i obrada poruka u pozadini. Dostava i pozadinska obrada ovise o stanju aplikacije, vrsti poruke i ograničenjima operacijskog sustava.

Nakon slanja testne poruke na Android emulatoru prikazuje se primljena Firebase push notifikacija. Na slici je vidljiva i sistemska obavijest aktivnog pozadinskog servisa.

<img src="screenshots/firebase-notification.png" width="300">

*Slika 4. Primljena Firebase push notifikacija i obavijest pozadinskog servisa*

## Literatura

- [Službena Flutter dokumentacija](https://docs.flutter.dev/)
- [Instalacija Fluttera](https://docs.flutter.dev/get-started/install)
- [Službena Android dokumentacija](https://developer.android.com/)
- [Dart dokumentacija](https://dart.dev/)
- [flutter_background_service](https://pub.dev/packages/flutter_background_service)
- [Android - Foreground service types](https://developer.android.com/develop/background-work/services/fgs/service-types)
- [Android - Notification permissions](https://developer.android.com/develop/ui/views/notifications/notification-permission)
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- [Android - Java API desugaring](https://developer.android.com/studio/write/java8-support) 
- [Firebase - Add Firebase to your Flutter app](https://firebase.google.com/docs/flutter/setup)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [firebase_core](https://pub.dev/packages/firebase_core)
- [firebase_messaging](https://pub.dev/packages/firebase_messaging)


