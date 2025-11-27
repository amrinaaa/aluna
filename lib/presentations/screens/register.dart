import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../theme/colors.dart';
import '../widgets/buttonApp.dart';
import '../../utils/validatorAuth.dart';
import '../widgets/aluna.dart';
import '../widgets/textField.dart';
import '../widgets/arrowBack.dart';

import '../../data/local/app_database.dart';
import '../../data/local/user_dao.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/remote/auth_remote.dart';
import '../../domain/models/user_models.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  // 🔹 Inisialisasi repository
  final userDao = UserDao(AppDatabase());
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepository(AuthApi(), userDao);
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final AppUser? user = await _authRepository.register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _username.text.trim(),
      );

      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registrasi berhasil!")),
        );
        context.go('/get_started/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal registrasi. Coba lagi.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: BackButtonText(
          onPressed: () => context.go('/'),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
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
                    const SizedBox(height: 80),
                    CustomTextField(
                      controller: _username,
                      labelText: "Username",
                      validator: Validators.validateUsername,
                    ),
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
                      text: "Daftar",
                      color: AppColors.primary,
                      textColor: Colors.white,
                      isLoading: _isLoading,
                      onPressed: _registerUser,
                    ),
                    const SizedBox(height: 16),
                    const _LoginRedirectText(),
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

class _LoginRedirectText extends StatelessWidget {
  const _LoginRedirectText();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        context.go('/get_started/login');
      },
      child: Text(
        "Sudah punya akun? Login",
        style: GoogleFonts.poppins(
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
