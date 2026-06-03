import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servio')),
      body: const Center(child: Text('Giris ekrani tasarim sonrasi eklenecek')),
    );
  }
}
