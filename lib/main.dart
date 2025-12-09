import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/doctor.dart';
import 'screens/doctor_form_screen.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapter
  Hive.registerAdapter(DoctorAdapter());

  // Open the box
  await Hive.openBox<Doctor>('doctors');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Médicos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const DoctorFormScreen(),
    );
  }
}
