import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/features/auth/presentation/login_screen.dart';
import 'package:app_oficios/features/home/presentation/main_screen.dart'; // <--- El único jefe ahora

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Mientras carga la conexión con Supabase
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primaryYellow),
            ),
          );
        }

        final session = snapshot.data?.session;

        // 1. Si NO hay sesión, mostramos el Login
        if (session == null) {
          return const LoginScreen();
        }

        // 2. Si SÍ hay sesión, vamos al MainScreen unificado.
        // Ya no necesitamos el FutureBuilder ni preguntar el 'user_type' aquí,
        // porque el MainScreen ya tiene las 4 pestañas para todos.
        return const MainScreen();
      },
    );
  }
}
