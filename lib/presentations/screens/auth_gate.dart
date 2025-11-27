import 'package:flutter/material.dart';

class AuthGate {
  Future<void> signIn({
    required String email,
    required String password,
    required BuildContext context,
    required VoidCallback onSuccess,
  }) async {
    try {
      if (email == "test@example.com" && password == "123456") {
        onSuccess();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email atau password salah"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login gagal, periksa kembali data Anda"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void goToHome(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/home');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Login berhasil!"),
        backgroundColor: Colors.green,
      ),
    );
  }
}
