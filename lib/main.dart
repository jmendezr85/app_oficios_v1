import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // 1. Importamos dotenv
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/features/auth/presentation/auth_gate.dart';

void main() async {
  // Asegura que los bindings de Flutter estén listos
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Cargamos el archivo de variables de entorno (.env)
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    // Si olvidas el archivo .env en el futuro, esto te avisará
    debugPrint(
        "Error: No se pudo cargar el archivo .env. Asegúrate de crearlo.");
  }

  // 3. Inicializamos Supabase usando las variables ocultas
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Oficios',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // La puerta de entrada que decide si vas a Login o al Home
      home: const AuthGate(),
    );
  }
}
