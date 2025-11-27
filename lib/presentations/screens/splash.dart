import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/user_dao.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/remote/auth_remote.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  void _checkAuthStatus() async {
    try {
      final db = AppDatabase();
      _authRepository = AuthRepository(AuthApi(), UserDao(db));

      await Future.delayed(const Duration(milliseconds: 1000));

      final localUser = await _authRepository.getLoggedInUser();

      if (mounted) {
        if (localUser != null) {
          context.go('/home');
        } else {

          context.go('/get_started');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error inisialisasi aplikasi: $e')),
        );

        context.go('/get_started');
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Memuat Aplikasi...', style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}