import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/home/presentation/home_screen.dart';
import 'package:app_oficios/features/services/presentation/my_requests_screen.dart';
import 'package:app_oficios/features/auth/presentation/profile_screen.dart';
import 'package:app_oficios/features/services/presentation/available_jobs_screen.dart';
import 'package:app_oficios/features/auth/data/auth_repository.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator(color: Colors.black))),
      error: (err, stack) =>
          const Scaffold(body: Center(child: Text("Error de conexión"))),
      data: (profile) {
        final userType = profile?.userType ?? 'client';

        // 1. Definimos las pantallas dinámicas
        final List<Widget> screens = [
          const HomeScreen(),
          if (userType == 'pro') const AvailableJobsScreen(),
          const MyRequestsScreen(),
          const ProfileScreen(),
        ];

        // 🔥 LA CORRECCIÓN: Si el modo cambia y el índice queda huérfano, lo reajustamos
        if (_selectedIndex >= screens.length) {
          _selectedIndex = screens.length - 1;
        }

        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                )
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: Colors.black,
              unselectedItemColor: Colors.grey[400],
              selectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Inicio',
                ),
                if (userType == 'pro')
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.work_outline),
                    activeIcon: Icon(Icons.work),
                    label: 'Trabajos',
                  ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.assignment_outlined),
                  activeIcon: const Icon(Icons.assignment),
                  label: userType == 'pro' ? 'Mis Labores' : 'Mis Pedidos',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
