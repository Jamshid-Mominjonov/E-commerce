import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _explore(BuildContext context) {
    final signedIn = context.read<AuthProvider>().isLoggedIn;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: signedIn ? 'main' : 'login'),
        builder: (_) => signedIn ? const MainScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.peach,
      body: Stack(
        children: [
          const Positioned(
            top: -40,
            right: -30,
            child: Blob(color: AppColors.orange, width: 150, height: 160),
          ),
          const Positioned(
            top: 120,
            left: -80,
            child: Blob(color: Color(0xFFFBD8C4), width: 200, height: 260),
          ),
          const Positioned(
            bottom: 90,
            left: -50,
            child: Blob(
              color: AppColors.yellow,
              width: 170,
              height: 150,
              angle: -0.5,
            ),
          ),
          const Positioned(
            bottom: -60,
            right: -40,
            child: Blob(color: Color(0xFFFBD8C4), width: 220, height: 220),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const Text(
                    'SHOPIN',
                    style: TextStyle(
                      fontSize: 40,
                      letterSpacing: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Amazing shopping',
                    style: TextStyle(fontSize: 22, color: AppColors.navy),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Experience a new way\nof shopping',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.navy),
                  ),
                  const Spacer(flex: 4),
                  FilledButton(
                    onPressed: () => _explore(context),
                    child: const Text('Explore'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
