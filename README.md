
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



## Literatura

- [Službena Flutter dokumentacija](https://docs.flutter.dev/)
- [Instalacija Fluttera](https://docs.flutter.dev/get-started/install)
- [Službena Android dokumentacija](https://developer.android.com/)
- [Dart dokumentacija](https://dart.dev/)
- [flutter_background_service](https://pub.dev/packages/flutter_background_service)
