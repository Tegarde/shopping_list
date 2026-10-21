import 'package:flutter/material.dart';
import 'package:shopping_list/widgets/forms/auth_form.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key, required this.isLogin});

  final bool isLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLogin ? 'Entrar' : 'Criar conta')),
      body: AuthForm(isLogin: isLogin),
    );
  }
}
