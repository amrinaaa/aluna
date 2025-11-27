import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:papb_project/theme/colors.dart';
import 'package:papb_project/presentations/widgets/buttonApp.dart';
import 'package:papb_project/presentations/widgets/aluna.dart';
import 'package:papb_project/presentations/widgets/textField.dart';
import 'package:papb_project/presentations/widgets/arrowBack.dart';
import 'package:papb_project/utils/validatorAuth.dart';

import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/user_dao.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/remote/auth_remote.dart';
import 'package:papb_project/domain/models/user_models.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepository(AuthApi(), UserDao(AppDatabase()));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final AppUser? user = await _authRepository.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (user != null) {
        await _authRepository.userDao.insertOrUpdateUser(
          UsersCompanion.insert(
            id: user.id,
            email: user.email,
            username: user.displayName,
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Login berhasil!"),
            backgroundColor: AppColors.primary,
            duration: Duration(seconds: 2),
          ),
        );

        context.go('/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email/password salah, mohon periksa kembali"),
            backgroundColor: AppColors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } on Exception {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login gagal. Silakan coba lagi."),
          backgroundColor: AppColors.red,
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: BackButtonText(onPressed: () => context.go('/')),
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.primary,
      ),
      body: Stack(
        children: [
          const AlunaTitle(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _emailController,
                      labelText: "Email",
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _passwordController,
                      labelText: "Password",
                      obscureText: true,
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: "Login",
                      color: AppColors.primary,
                      textColor: AppColors.white,
                      isLoading: _isLoading,
                      onPressed: _handleLogin,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => context.push('/get_started/signup'),
                      child: Text(
                        "Belum punya akun? Daftar",
                        style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}