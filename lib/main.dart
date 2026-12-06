import 'package:material_ui/material_ui.dart';

import 'background_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
            const Text(
              'Status: Servis nije aktivan',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            const Text('Broj izvršavanja: 0'),
            const Text('Posljednje izvršavanje: —'),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: null,
              child: const Text('Pokreni servis'),
            ),
            ElevatedButton(
              onPressed: null,
              child: const Text('Provjeri status'),
            ),
            ElevatedButton(
              onPressed: null,
              child: const Text('Zaustavi servis'),
            ),
          ],
        ),
      ),
    );
  }
}
