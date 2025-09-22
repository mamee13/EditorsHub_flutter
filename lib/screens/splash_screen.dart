import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../config/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    print("🔄 Checking authentication...");

    try {
      // Wait for auth provider to initialize
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Wait for initialization to complete (max 5 seconds)
      int attempts = 0;
      while (!authProvider.isInitialized && attempts < 50) {
        await Future.delayed(const Duration(milliseconds: 100));
        attempts++;
      }

      print("👤 Auth status: ${authProvider.isAuthenticated}");
      print("🔑 Token exists: ${authProvider.token != null}");
      print("🔄 Auth initialized: ${authProvider.isInitialized}");

      // Show splash for at least 1 more second
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        if (authProvider.isAuthenticated) {
          print("✅ Navigating to dashboard");
          Future.microtask(() {
            if (mounted && context.mounted) {
              Navigator.of(context).pushReplacementNamed(Routes.dashboard);
            }
          });
        } else {
          print("❌ Navigating to login");
          Future.microtask(() {
            if (mounted && context.mounted) {
              Navigator.of(context).pushReplacementNamed(Routes.login);
            }
          });
        }
      }
    } catch (e) {
      print("❌ Error during auth check: $e");
      // Force navigation to login on any error
      if (mounted) {
        print("🔄 Force navigating to login due to error");
        Future.microtask(() {
          if (mounted && context.mounted) {
            Navigator.of(context).pushReplacementNamed(Routes.login);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.edit_document,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              Text(
                'EditorsHub',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Connecting editors with clients',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}