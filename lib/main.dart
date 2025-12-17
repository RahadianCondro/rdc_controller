import 'package:flutter/material.dart';
import 'package:flutter/services.dart';  // Tambah ini
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'models/controller_state.dart';
import 'ble/ble_manager.dart';

void main() {
  // Force landscape sebelum app mulai
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeRight,
    DeviceOrientation.landscapeLeft,
  ]).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ControllerState()),
        ChangeNotifierProvider(create: (_) => BleManager()),
      ],
      child: MaterialApp(
        title: 'Robot Controller',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.grey[100],
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            elevation: 4,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}